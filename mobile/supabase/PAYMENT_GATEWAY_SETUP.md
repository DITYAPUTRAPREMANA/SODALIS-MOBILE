# Setup Payment Gateway Xendit + Supabase

## 1. Jalankan Skema SQL di Supabase
Jalankan isi file `supabase/payment_gateway_schema.sql` melalui **Supabase Dashboard -> SQL Editor** setelah `supabase/schema.sql` dan `supabase/investor_schema.sql` sudah terpasang.

## 2. Set Secrets Edge Functions di Supabase
Login dan link project via Supabase CLI, lalu set secret berikut:

```bash
supabase secrets set \
  XENDIT_SECRET_KEY="xnd_development_..." \
  XENDIT_CALLBACK_TOKEN="your_xendit_callback_verification_token" \
  PLATFORM_FEE_PERCENT="2" \
  CRON_SECRET="random_secret_for_overdue_cron"
```

> `PLATFORM_FEE_PERCENT` default `2` (2% dipotong dari total pembayaran cicilan). Ubah nilainya sesuai kebijakan bisnis.

## 3. Deploy Edge Functions
```bash
supabase functions deploy create-payment
supabase functions deploy create-disbursement
supabase functions deploy create-payout
supabase functions deploy xendit-webhook --no-verify-jwt
supabase functions deploy mark-overdue --no-verify-jwt
```

## 4. Konfigurasi Webhook di Dashboard Xendit
Masuk ke **Xendit Dashboard -> Settings -> Developers -> Callbacks** (aktifkan mode **Test/Sandbox** lebih dulu):
1. **Invoices Paid & Expired**: `https://<PROJECT_REF>.supabase.co/functions/v1/xendit-webhook`
2. **Payouts / Disbursements (`payout.succeeded` / `payout.failed`)**: `https://<PROJECT_REF>.supabase.co/functions/v1/xendit-webhook`
3. Salin **Webhook Verification Token** dari Dashboard Xendit dan simpan sebagai `XENDIT_CALLBACK_TOKEN` di Supabase secrets.

## 5. Cron Harian Keterlambatan (Denda 10%)
Jadwalkan pemanggilan `POST https://<PROJECT_REF>.supabase.co/functions/v1/mark-overdue` sekali sehari dengan header `x-cron-secret: <CRON_SECRET>` (atau jadwalkan `SELECT mark_overdue_installments();` via `pg_cron`).
