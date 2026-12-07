import { corsHeaders, jsonResponse } from '../_shared/cors.ts';
import { createServiceClient, getAuthenticatedUser } from '../_shared/supabase.ts';
import { createXenditPayout, mapBankCodeToXenditChannel } from '../_shared/xendit.ts';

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
    const rawAmount = Number(body?.amount ?? 0);
    const amount = Math.floor(rawAmount);
    if (!Number.isFinite(amount) || amount <= 0) {
      return jsonResponse({ error: 'Nominal penarikan harus lebih dari Rp 0.' }, 400);
    }

    const clientKey = typeof body?.idempotency_key === 'string' && body.idempotency_key.trim()
      ? body.idempotency_key.trim()
      : crypto.randomUUID();
    const idempotencyKey = clientKey.startsWith('WD-') ? clientKey : `WD-${clientKey}`;

    const service = createServiceClient();

    const { data: investor, error: invErr } = await service
      .from('investor_profiles')
      .select('id, full_name, bank_name, bank_account, is_verified')
      .eq('user_id', user.id)
      .maybeSingle();

    if (invErr || !investor) {
      return jsonResponse({ error: 'Profil investor tidak ditemukan.' }, 404);
    }
    if (!investor.is_verified) {
      return jsonResponse({ error: 'Akun investor belum terverifikasi.' }, 403);
    }

    const bankName = typeof investor.bank_name === 'string' ? investor.bank_name.trim() : '';
    const bankAccount = typeof investor.bank_account === 'string' ? investor.bank_account.trim() : '';
    const accountName = typeof investor.full_name === 'string' ? investor.full_name.trim() : 'Investor Sodalis';

    if (!bankName || !bankAccount) {
      return jsonResponse({
        error: 'Rekening bank belum diatur. Lengkapi bank dan nomor rekening di halaman Investor Profile terlebih dahulu.',
      }, 400);
    }

    const channelCode = mapBankCodeToXenditChannel(bankName);

    const { data: payoutRow, error: debitErr } = await service.rpc(
      'request_investor_payout_debit',
      {
        p_investor_id: investor.id,
        p_amount: amount,
        p_idempotency_key: idempotencyKey,
        p_bank_code: channelCode,
        p_account_number: bankAccount,
        p_account_name: accountName,
      },
    );

    if (debitErr || !payoutRow) {
      return jsonResponse({ error: debitErr?.message ?? 'Saldo tidak mencukupi.' }, 400);
    }

    if (payoutRow.status === 'ACCEPTED' || payoutRow.status === 'SUCCEEDED') {
      return jsonResponse({ payout: payoutRow });
    }

    try {
      const xenditPayout = await createXenditPayout(idempotencyKey, {
        reference_id: idempotencyKey,
        channel_code: channelCode,
        account_holder_name: accountName,
        account_number: bankAccount,
        amount,
        description: `Penarikan Dana Investor ${accountName}`,
      });

      const xenditId = typeof xenditPayout.id === 'string' ? xenditPayout.id : '';
      const xenditStatus = String(xenditPayout.status ?? 'ACCEPTED').toUpperCase();

      if (xenditStatus === 'SUCCEEDED' || xenditStatus === 'FAILED') {
        const { data: finalized } = await service.rpc('finalize_payout_webhook', {
          p_payout_id: payoutRow.id,
          p_xendit_id: xenditId,
          p_status: xenditStatus,
          p_failure_code: typeof xenditPayout.failure_code === 'string' ? xenditPayout.failure_code : null,
        });
        return jsonResponse({ payout: finalized ?? payoutRow });
      }

      const { data: updatedPayout } = await service
        .from('payouts')
        .update({
          xendit_id: xenditId || null,
          status: 'ACCEPTED',
          updated_at: new Date().toISOString(),
        })
        .eq('id', payoutRow.id)
        .select('*')
        .single();

      return jsonResponse({ payout: updatedPayout ?? payoutRow });
    } catch (xenditError) {
      const reason = xenditError instanceof Error ? xenditError.message : 'XENDIT_PAYOUT_FAILED';
      await service.rpc('finalize_payout_webhook', {
        p_payout_id: payoutRow.id,
        p_xendit_id: '',
        p_status: 'FAILED',
        p_failure_code: reason,
      });
      return jsonResponse({ error: `Penarikan ke Xendit gagal dan saldo telah dikembalikan: ${reason}` }, 502);
    }
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Terjadi kesalahan sistem.';
    return jsonResponse({ error: message }, 500);
  }
});
