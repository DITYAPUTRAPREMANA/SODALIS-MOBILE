const XENDIT_BASE_URL = 'https://api.xendit.co';

const BANK_TO_XENDIT_CHANNEL: Record<string, string> = {
  BCA: 'ID_BCA',
  MANDIRI: 'ID_MANDIRI',
  BNI: 'ID_BNI',
  BRI: 'ID_BRI',
  BSI: 'ID_BSI',
  CIMB: 'ID_CIMB',
  PERMATA: 'ID_PERMATA',
  DANAMON: 'ID_DANAMON',
  BTN: 'ID_BTN',
  MAYBANK: 'ID_MAYBANK',
  PANIN: 'ID_PANIN',
  OCBC: 'ID_OCBC',
  BTPN: 'ID_BTPN',
  BPD_BALI: 'ID_BALI',
  SEABANK: 'ID_SEABANK',
  JAGO: 'ID_JAGO',
};

const INVOICE_CHANNEL_METHODS: Record<string, string[]> = {
  BCA: ['BCA'],
  BNI: ['BNI'],
  BRI: ['BRI'],
  MANDIRI: ['MANDIRI'],
  PERMATA: ['PERMATA'],
  BSI: ['BSI'],
  CIMB: ['CIMB'],
  QRIS: ['QRIS'],
  OVO: ['OVO'],
  DANA: ['DANA'],
  SHOPEEPAY: ['SHOPEEPAY'],
  LINKAJA: ['LINKAJA'],
  ASTRAPAY: ['ASTRAPAY'],
  ALL: ['BCA', 'BNI', 'BRI', 'MANDIRI', 'PERMATA', 'QRIS', 'OVO', 'DANA', 'SHOPEEPAY', 'LINKAJA'],
};

export function xenditAuthHeader(): string {
  const secretKey = Deno.env.get('XENDIT_SECRET_KEY') ?? '';
  if (!secretKey) {
    throw new Error('XENDIT_SECRET_KEY is not configured');
  }
  return `Basic ${btoa(`${secretKey}:`)}`;
}

export function mapBankCodeToXenditChannel(bankCode: string): string {
  const normalized = bankCode.trim().toUpperCase();
  if (normalized.startsWith('ID_')) return normalized;
  return BANK_TO_XENDIT_CHANNEL[normalized] ?? `ID_${normalized}`;
}

export function mapPaymentChannelToMethods(channel: string): string[] {
  const normalized = channel.trim().toUpperCase();
  return INVOICE_CHANNEL_METHODS[normalized] ?? [normalized];
}

export async function createXenditInvoice(payload: {
  external_id: string;
  amount: number;
  payer_email?: string;
  description: string;
  invoice_duration: number;
  payment_methods: string[];
}): Promise<Record<string, unknown>> {
  const response = await fetch(`${XENDIT_BASE_URL}/v2/invoices`, {
    method: 'POST',
    headers: {
      Authorization: xenditAuthHeader(),
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      ...payload,
      currency: 'IDR',
    }),
  });

  const data = await response.json().catch(() => ({}));
  if (!response.ok) {
    const message = typeof data?.message === 'string'
      ? data.message
      : `Xendit invoice failed (${response.status})`;
    throw new Error(message);
  }
  return data as Record<string, unknown>;
}

export async function createXenditPayout(
  idempotencyKey: string,
  payload: {
    reference_id: string;
    channel_code: string;
    account_holder_name: string;
    account_number: string;
    amount: number;
    description: string;
  },
): Promise<Record<string, unknown>> {
  const response = await fetch(`${XENDIT_BASE_URL}/v2/payouts`, {
    method: 'POST',
    headers: {
      Authorization: xenditAuthHeader(),
      'Content-Type': 'application/json',
      'Idempotency-key': idempotencyKey,
    },
    body: JSON.stringify({
      reference_id: payload.reference_id,
      channel_code: payload.channel_code,
      channel_properties: {
        account_holder_name: payload.account_holder_name,
        account_number: payload.account_number,
      },
      amount: payload.amount,
      currency: 'IDR',
      description: payload.description,
    }),
  });

  const data = await response.json().catch(() => ({}));
  if (!response.ok) {
    const message = typeof data?.message === 'string'
      ? data.message
      : `Xendit payout failed (${response.status})`;
    throw new Error(message);
  }
  return data as Record<string, unknown>;
}

export async function getXenditPayout(xenditId: string): Promise<Record<string, unknown>> {
  const response = await fetch(`${XENDIT_BASE_URL}/v2/payouts/${encodeURIComponent(xenditId)}`, {
    method: 'GET',
    headers: {
      Authorization: xenditAuthHeader(),
      'Content-Type': 'application/json',
    },
  });

  const data = await response.json().catch(() => ({}));
  if (!response.ok) {
    const message = typeof data?.message === 'string'
      ? data.message
      : `Xendit get payout failed (${response.status})`;
    throw new Error(message);
  }
  return data as Record<string, unknown>;
}

export function timingSafeEqual(a: string, b: string): boolean {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) {
    diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  }
  return diff === 0;
}
