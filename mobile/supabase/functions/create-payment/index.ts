import { corsHeaders, jsonResponse } from '../_shared/cors.ts';
import { createServiceClient, getAuthenticatedUser } from '../_shared/supabase.ts';
import { createXenditInvoice, mapPaymentChannelToMethods } from '../_shared/xendit.ts';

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
    const installmentId = typeof body?.installment_id === 'string' ? body.installment_id.trim() : '';
    const requestedChannel = typeof body?.channel === 'string' && body.channel.trim()
      ? body.channel.trim().toUpperCase()
      : 'BNI';

    if (!installmentId) {
      return jsonResponse({ error: 'installment_id wajib diisi.' }, 400);
    }

    const service = createServiceClient();

    const { data: borrower, error: borrowerErr } = await service
      .from('borrower_profiles')
      .select('id, full_name, email')
      .eq('user_id', user.id)
      .maybeSingle();

    if (borrowerErr || !borrower) {
      return jsonResponse({ error: 'Profil borrower tidak ditemukan.' }, 404);
    }

    const { data: instCheck, error: instCheckErr } = await service
      .from('loan_installments')
      .select('id, loan_id, installment_number, total_installments, status, loans!inner(borrower_id, loan_code, purpose, status)')
      .eq('id', installmentId)
      .maybeSingle();

    if (instCheckErr || !instCheck) {
      return jsonResponse({ error: 'Tagihan cicilan tidak ditemukan.' }, 404);
    }

    const loanInfo = Array.isArray(instCheck.loans) ? instCheck.loans[0] : instCheck.loans;
    if (!loanInfo || loanInfo.borrower_id !== borrower.id) {
      return jsonResponse({ error: 'Anda tidak memiliki akses ke cicilan ini.' }, 403);
    }
    if (loanInfo.status !== 'active') {
      return jsonResponse({ error: 'Pinjaman belum berstatus aktif / cair.' }, 400);
    }
    if (instCheck.status === 'paid') {
      return jsonResponse({ error: 'Cicilan ini sudah lunas.' }, 400);
    }

    const { data: updatedInst, error: lateErr } = await service.rpc(
      'ensure_installment_late_fee',
      { p_installment_id: installmentId },
    );
    if (lateErr || !updatedInst) {
      return jsonResponse({ error: lateErr?.message ?? 'Gagal memvalidasi nominal cicilan.' }, 500);
    }

    const totalAmount = Number(updatedInst.amount ?? 0);
    const lateFeeAmount = Number(updatedInst.late_fee_amount ?? 0);
    const baseAmount = Math.max(totalAmount - lateFeeAmount, 0);

    const { data: existingPending } = await service
      .from('payments')
      .select('*')
      .eq('installment_id', installmentId)
      .eq('channel', requestedChannel)
      .eq('status', 'PENDING')
      .eq('amount', totalAmount)
      .gt('expires_at', new Date(Date.now() + 60_000).toISOString())
      .order('created_at', { ascending: false })
      .limit(1)
      .maybeSingle();

    if (existingPending) {
      return jsonResponse({
        payment: existingPending,
        installment: updatedInst,
      });
    }

    await service
      .from('payments')
      .update({ status: 'EXPIRED', updated_at: new Date().toISOString() })
      .eq('installment_id', installmentId)
      .eq('status', 'PENDING');

    const externalId = `SODALIS-INST-${installmentId}-${Date.now()}`;
    const paymentMethods = mapPaymentChannelToMethods(requestedChannel);
    const description = `Cicilan ${updatedInst.installment_number}/${updatedInst.total_installments} • ${loanInfo.loan_code} • ${loanInfo.purpose}`;

    const invoice = await createXenditInvoice({
      external_id: externalId,
      amount: totalAmount,
      payer_email: typeof borrower.email === 'string' && borrower.email ? borrower.email : user.email,
      description,
      invoice_duration: 86400,
      payment_methods: paymentMethods,
    });

    const banks = Array.isArray(invoice.available_banks)
      ? (invoice.available_banks as Array<Record<string, unknown>>)
      : [];
    const matchedBank = banks.find(
      (b) => String(b.bank_code ?? '').toUpperCase() === requestedChannel,
    ) ?? banks[0];

    const qrCodes = Array.isArray(invoice.available_qr_codes)
      ? (invoice.available_qr_codes as Array<Record<string, unknown>>)
      : [];
    const matchedQr = qrCodes[0];

    const vaNumber = matchedBank?.bank_account_number
      ? String(matchedBank.bank_account_number)
      : null;
    const qrString = matchedQr?.qr_string ? String(matchedQr.qr_string) : null;
    const invoiceUrl = invoice.invoice_url ? String(invoice.invoice_url) : null;
    const xenditId = invoice.id ? String(invoice.id) : null;
    const expiresAt = invoice.expiry_date
      ? String(invoice.expiry_date)
      : new Date(Date.now() + 86400_000).toISOString();

    const paymentMethodType = requestedChannel === 'QRIS'
      ? 'QRIS'
      : ['OVO', 'DANA', 'SHOPEEPAY', 'LINKAJA', 'ASTRAPAY'].includes(requestedChannel)
      ? 'EWALLET'
      : 'BANK_TRANSFER';

    const { data: savedPayment, error: insertErr } = await service
      .from('payments')
      .insert({
        installment_id: installmentId,
        loan_id: instCheck.loan_id,
        borrower_id: borrower.id,
        xendit_id: xenditId,
        external_id: externalId,
        channel: requestedChannel,
        payment_method: paymentMethodType,
        va_number: vaNumber,
        qr_string: qrString,
        invoice_url: invoiceUrl,
        principal_and_interest_amount: baseAmount,
        late_fee_amount: lateFeeAmount,
        amount: totalAmount,
        status: 'PENDING',
        expires_at: expiresAt,
        raw_response: invoice,
      })
      .select('*')
      .single();

    if (insertErr) {
      return jsonResponse({ error: insertErr.message }, 500);
    }

    await service
      .from('loan_installments')
      .update({
        va_number: vaNumber ?? updatedInst.va_number,
        transaction_id: externalId,
        payment_method: requestedChannel,
        updated_at: new Date().toISOString(),
      })
      .eq('id', installmentId);

    return jsonResponse({
      payment: savedPayment,
      installment: updatedInst,
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Terjadi kesalahan sistem.';
    return jsonResponse({ error: message }, 500);
  }
});
