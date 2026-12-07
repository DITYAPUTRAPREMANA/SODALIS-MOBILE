import { jsonResponse } from '../_shared/cors.ts';
import { createServiceClient } from '../_shared/supabase.ts';
import { timingSafeEqual } from '../_shared/xendit.ts';

Deno.serve(async (req: Request) => {
  if (req.method !== 'POST') {
    return jsonResponse({ error: 'Method not allowed' }, 405);
  }

  try {
    const expectedToken = Deno.env.get('XENDIT_CALLBACK_TOKEN') ?? '';
    const receivedToken = req.headers.get('x-callback-token') ?? '';

    if (!expectedToken || !receivedToken || !timingSafeEqual(receivedToken, expectedToken)) {
      return jsonResponse({ error: 'Invalid callback token' }, 401);
    }

    const payload = await req.json().catch(() => null);
    if (!payload || typeof payload !== 'object') {
      return jsonResponse({ error: 'Invalid JSON payload' }, 400);
    }

    const body = payload as Record<string, unknown>;
    const dataNode = (body.data && typeof body.data === 'object'
      ? body.data
      : body) as Record<string, unknown>;

    const eventType = String(
      body.event ??
        (dataNode.reference_id ? 'payout.callback' : 'invoice.callback'),
    );
    const eventStatus = String(dataNode.status ?? body.status ?? '').toUpperCase();
    const rawId = String(
      dataNode.payout_id ?? dataNode.id ?? body.id ?? crypto.randomUUID(),
    );
    const eventId = `${eventType}:${rawId}:${eventStatus || 'UNKNOWN'}`;

    const service = createServiceClient();

    const { data: existingEvent } = await service
      .from('webhook_events')
      .select('id')
      .eq('id', eventId)
      .maybeSingle();

    if (existingEvent) {
      return jsonResponse({ status: 'OK', duplicate: true });
    }

    await service.from('webhook_events').insert({
      id: eventId,
      event_type: eventType,
      payload: body,
    });

    const referenceId = typeof dataNode.reference_id === 'string' ? dataNode.reference_id : '';
    const isPayoutEvent = eventType.startsWith('payout') ||
      eventType.startsWith('v3_payout') ||
      referenceId.startsWith('DISB-') ||
      referenceId.startsWith('WD-');

    if (isPayoutEvent) {
      const xenditPayoutId = String(dataNode.payout_id ?? dataNode.id ?? '');
      const failureCode = typeof dataNode.failure_code === 'string'
        ? dataNode.failure_code
        : null;

      if (referenceId.startsWith('DISB-')) {
        const { data: disb } = await service
          .from('disbursements')
          .select('*')
          .eq('idempotency_key', referenceId)
          .maybeSingle();

        if (disb) {
          if (eventStatus === 'SUCCEEDED') {
            await service.rpc('activate_loan_on_disbursement', {
              p_loan_id: disb.loan_id,
              p_xendit_id: xenditPayoutId,
            });
          } else if (eventStatus === 'FAILED' || eventStatus === 'REVERSED' || eventStatus === 'CANCELLED') {
            await service
              .from('disbursements')
              .update({
                xendit_id: xenditPayoutId || disb.xendit_id,
                status: 'FAILED',
                failure_code: failureCode ?? eventStatus,
                updated_at: new Date().toISOString(),
              })
              .eq('id', disb.id);
          }
        }
        return jsonResponse({ status: 'OK', handled: 'disbursement' });
      }

      if (referenceId.startsWith('WD-')) {
        const { data: payout } = await service
          .from('payouts')
          .select('id')
          .eq('idempotency_key', referenceId)
          .maybeSingle();

        if (payout) {
          if (eventStatus === 'SUCCEEDED') {
            await service.rpc('finalize_payout_webhook', {
              p_payout_id: payout.id,
              p_xendit_id: xenditPayoutId,
              p_status: 'SUCCEEDED',
              p_failure_code: null,
            });
          } else if (eventStatus === 'FAILED' || eventStatus === 'REVERSED' || eventStatus === 'CANCELLED') {
            await service.rpc('finalize_payout_webhook', {
              p_payout_id: payout.id,
              p_xendit_id: xenditPayoutId,
              p_status: 'FAILED',
              p_failure_code: failureCode ?? eventStatus,
            });
          }
        }
        return jsonResponse({ status: 'OK', handled: 'payout' });
      }

      return jsonResponse({ status: 'OK', handled: 'ignored_payout' });
    }

    const externalId = typeof body.external_id === 'string' ? body.external_id : '';
    const xenditInvoiceId = typeof body.id === 'string' ? body.id : '';

    let paymentQuery = service.from('payments').select('*');
    if (externalId) {
      paymentQuery = paymentQuery.eq('external_id', externalId);
    } else if (xenditInvoiceId) {
      paymentQuery = paymentQuery.eq('xendit_id', xenditInvoiceId);
    } else {
      return jsonResponse({ status: 'OK', handled: 'unmatched' });
    }

    const { data: payment } = await paymentQuery.maybeSingle();
    if (!payment) {
      return jsonResponse({ status: 'OK', handled: 'payment_not_found' });
    }

    if (eventStatus === 'PAID' || eventStatus === 'SETTLED') {
      const channelUsed = String(
        body.payment_channel ?? body.bank_code ?? body.payment_method ?? payment.channel ?? 'XENDIT',
      );
      const feePercentRaw = Number(Deno.env.get('PLATFORM_FEE_PERCENT') ?? '2');
      const platformFeeRate = Number.isFinite(feePercentRaw) && feePercentRaw >= 0 && feePercentRaw <= 100
        ? feePercentRaw / 100
        : 0.02;

      const { error: settleErr } = await service.rpc(
        'process_installment_payment_settlement',
        {
          p_installment_id: payment.installment_id,
          p_payment_id: payment.id,
          p_payment_method: channelUsed,
          p_transaction_id: externalId || xenditInvoiceId,
          p_paid_at: typeof body.paid_at === 'string' ? body.paid_at : new Date().toISOString(),
          p_platform_fee_rate: platformFeeRate,
        },
      );
      if (settleErr) {
        return jsonResponse({ error: settleErr.message }, 500);
      }
      return jsonResponse({ status: 'OK', handled: 'invoice_paid' });
    }

    if (eventStatus === 'EXPIRED' || eventStatus === 'FAILED') {
      await service
        .from('payments')
        .update({
          status: eventStatus,
          updated_at: new Date().toISOString(),
        })
        .eq('id', payment.id)
        .eq('status', 'PENDING');
      return jsonResponse({ status: 'OK', handled: `invoice_${eventStatus.toLowerCase()}` });
    }

    return jsonResponse({ status: 'OK', handled: 'noop' });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Webhook error';
    return jsonResponse({ error: message }, 500);
  }
});
