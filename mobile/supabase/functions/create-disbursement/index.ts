import { corsHeaders, jsonResponse } from '../_shared/cors.ts';
import { createServiceClient, getAuthenticatedUser } from '../_shared/supabase.ts';
import { createXenditPayout, getXenditPayout, mapBankCodeToXenditChannel } from '../_shared/xendit.ts';

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  if (req.method !== 'POST') {
    return jsonResponse({ error: 'Method not allowed' }, 405);
  }

  try {
    const user = await getAuthenticatedUser(req);
    if (!user) {
      return jsonResponse({ error: 'Sesi login tidak valid.' }, 401);
    }

    const body = await req.json().catch(() => ({}));
    const loanId = typeof body?.loan_id === 'string' ? body.loan_id.trim() : '';
    if (!loanId) {
      return jsonResponse({ error: 'loan_id wajib diisi.' }, 400);
    }

    const service = createServiceClient();

    const { data: loan, error: loanErr } = await service
      .from('loans')
      .select('id, loan_code, borrower_id, amount, funded_amount, status, borrower_profiles(id, user_id, full_name, bank_name, bank_account)')
      .eq('id', loanId)
      .maybeSingle();

    if (loanErr || !loan) {
      return jsonResponse({ error: 'Data pinjaman tidak ditemukan.' }, 404);
    }

    const bp = Array.isArray(loan.borrower_profiles)
      ? loan.borrower_profiles[0]
      : loan.borrower_profiles;
    if (!bp) {
      return jsonResponse({ error: 'Profil borrower tidak ditemukan.' }, 404);
    }

    const isBorrower = bp.user_id === user.id;
    let isFunder = false;
    if (!isBorrower) {
      const { data: investor } = await service
        .from('investor_profiles')
        .select('id')
        .eq('user_id', user.id)
        .maybeSingle();
      if (investor) {
        const { data: inv } = await service
          .from('investments')
          .select('id')
          .eq('loan_id', loanId)
          .eq('investor_id', investor.id)
          .limit(1)
          .maybeSingle();
        isFunder = Boolean(inv);
      }
    }

    if (!isBorrower && !isFunder) {
      return jsonResponse({ error: 'Tidak memiliki izin memicu pencairan pinjaman ini.' }, 403);
    }

    if (Number(loan.funded_amount ?? 0) < Number(loan.amount ?? 0)) {
      return jsonResponse({ error: 'Pendanaan pinjaman belum terpenuhi 100%.' }, 400);
    }

    const { data: existing } = await service
      .from('disbursements')
      .select('*')
      .eq('loan_id', loanId)
      .maybeSingle();

    if (existing && existing.status === 'SUCCEEDED') {
      return jsonResponse({ disbursement: existing });
    }

    if (existing && existing.status === 'ACCEPTED') {
      if (typeof existing.xendit_id === 'string' && existing.xendit_id) {
        try {
          const livePayout = await getXenditPayout(existing.xendit_id);
          const liveStatus = String(livePayout.status ?? '').toUpperCase();
          if (liveStatus === 'SUCCEEDED') {
            await service.rpc('activate_loan_on_disbursement', {
              p_loan_id: loanId,
              p_xendit_id: existing.xendit_id,
            });
          } else if (liveStatus === 'FAILED' || liveStatus === 'REVERSED' || liveStatus === 'CANCELLED') {
            await service
              .from('disbursements')
              .update({
                status: 'FAILED',
                failure_code: typeof livePayout.failure_code === 'string' ? livePayout.failure_code : liveStatus,
                updated_at: new Date().toISOString(),
              })
              .eq('id', existing.id);
          }
          const { data: synced } = await service
            .from('disbursements')
            .select('*')
            .eq('id', existing.id)
            .single();
          return jsonResponse({ disbursement: synced ?? existing });
        } catch {
          return jsonResponse({ disbursement: existing });
        }
      }
      return jsonResponse({ disbursement: existing });
    }

    const bankName = typeof bp.bank_name === 'string' ? bp.bank_name.trim() : '';
    const bankAccount = typeof bp.bank_account === 'string' ? bp.bank_account.trim() : '';
    const accountName = typeof bp.full_name === 'string' ? bp.full_name.trim() : 'Borrower Sodalis';

    if (!bankName || !bankAccount) {
      return jsonResponse({
        error: 'Rekening bank borrower belum dilengkapi. Borrower perlu mengisi bank dan nomor rekening di profil.',
      }, 400);
    }

    const channelCode = mapBankCodeToXenditChannel(bankName);
    const idempotencyKey = `DISB-${loanId}`;

    let disbursementRow = existing;
    if (!disbursementRow) {
      const { data: inserted, error: insertErr } = await service
        .from('disbursements')
        .insert({
          loan_id: loanId,
          borrower_id: bp.id,
          idempotency_key: idempotencyKey,
          amount: loan.amount,
          bank_code: channelCode,
          account_number: bankAccount,
          account_name: accountName,
          status: 'REQUESTED',
        })
        .select('*')
        .single();

      if (insertErr) {
        return jsonResponse({ error: insertErr.message }, 500);
      }
      disbursementRow = inserted;
    } else if (disbursementRow.status === 'FAILED') {
      const retryKey = `DISB-${loanId}-${Date.now()}`;
      const { data: resetRow, error: resetErr } = await service
        .from('disbursements')
        .update({
          idempotency_key: retryKey,
          bank_code: channelCode,
          account_number: bankAccount,
          account_name: accountName,
          status: 'REQUESTED',
          failure_code: null,
          updated_at: new Date().toISOString(),
        })
        .eq('id', disbursementRow.id)
        .select('*')
        .single();
      if (resetErr) {
        return jsonResponse({ error: resetErr.message }, 500);
      }
      disbursementRow = resetRow;
    }

    const finalKey = String(disbursementRow.idempotency_key);

    try {
      const xenditPayout = await createXenditPayout(finalKey, {
        reference_id: finalKey,
        channel_code: channelCode,
        account_holder_name: accountName,
        account_number: bankAccount,
        amount: Number(loan.amount),
        description: `Pencairan Pinjaman ${loan.loan_code}`,
      });

      const xenditId = typeof xenditPayout.id === 'string' ? xenditPayout.id : null;
      const xenditStatus = String(xenditPayout.status ?? 'ACCEPTED').toUpperCase();

      if (xenditStatus === 'SUCCEEDED') {
        await service.rpc('activate_loan_on_disbursement', {
          p_loan_id: loanId,
          p_xendit_id: xenditId ?? '',
        });
      } else {
        await service
          .from('disbursements')
          .update({
            xendit_id: xenditId,
            status: 'ACCEPTED',
            updated_at: new Date().toISOString(),
          })
          .eq('id', disbursementRow.id);
      }

      const { data: refreshed } = await service
        .from('disbursements')
        .select('*')
        .eq('id', disbursementRow.id)
        .single();

      return jsonResponse({ disbursement: refreshed ?? disbursementRow });
    } catch (xenditError) {
      const reason = xenditError instanceof Error ? xenditError.message : 'XENDIT_ERROR';
      await service
        .from('disbursements')
        .update({
          status: 'FAILED',
          failure_code: reason,
          updated_at: new Date().toISOString(),
        })
        .eq('id', disbursementRow.id);

      return jsonResponse({ error: `Pencairan Xendit gagal: ${reason}` }, 502);
    }
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Terjadi kesalahan sistem.';
    return jsonResponse({ error: message }, 500);
  }
});
