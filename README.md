# SODALIS Platform

## Overview

**SODALIS** is a student-focused microfinance platform that connects student borrowers seeking education financing with investors who fund verified loan applications.

This repository is a monorepo containing two main applications backed by Supabase and external AI scoring:

1. **Mobile App ([`mobile/`](./mobile/))** — Flutter application for **Borrowers** and **Investors**, using Supabase Auth, PostgreSQL (with Row Level Security and RPCs), Supabase Storage, Deno Edge Functions (Xendit payment gateway integration), and an external AI credit-scoring service.
2. **Admin Underwriting Terminal ([`admin/`](./admin/))** — React + TypeScript + Vite web dashboard paired with an Express.js REST API backend ([`admin/backend/`](./admin/backend/)) for KYC review, loan underwriting, audit compliance logging, and report exports.

---

## Core Roles & Workflows

| Role | Client | Key Capabilities |
|---|---|---|
| **Borrower** | Flutter App (`mobile/`) | Register with email OTP + KYC upload (`kyc-documents`), apply for loans with AI credit scoring (`POST /predict`), manage disbursement bank details, track loan status, and pay installments via Xendit channels (VA, QRIS, e-wallet). |
| **Investor** | Flutter App (`mobile/`) | Register with email OTP + KYC upload, browse AI-scored open loan listings, fund loans atomically via Supabase RPC (`fund_loan`), monitor active portfolio & repayment returns, view ledger balance, and request manual payouts. |
| **Administrator** | Web Dashboard (`admin/`) | Sign in via Express JWT auth, monitor KPIs and capital velocity charts, approve/reject user KYC submissions, review and decide on loan applications, inspect SHA-256 audit logs, and export `.xlsx` / `.pdf` reports. |

---

## Repository Structure

```text
SODALIS-MOBILE/
├── Makefile                    # Root task runner for mobile/ and admin/
├── README.md                   # Platform overview and setup guide (this file)
├── mobile/                     # Flutter app (Borrowers & Investors)
│   ├── lib/
│   │   ├── core/               # Config, themes, widgets, bank utils, gateway client
│   │   ├── features/
│   │   │   ├── ai_scoring/     # AI scoring request/response models and HTTP client
│   │   │   ├── auth/           # Email OTP login, password reset, verification gates
│   │   │   ├── borrower/       # Dashboard, loan application, installments, payments, profile
│   │   │   ├── investor/       # Marketplace, funding sheet, portfolio, ledger/payouts, profile
│   │   │   └── kyc/            # Borrower & investor onboarding and KYC document upload
│   │   └── routes/             # GoRouter navigation with auth, role, and verification guards
│   ├── supabase/               # SQL schemas, RLS policies, RPCs, and Edge Functions
│   │   ├── schema.sql
│   │   ├── investor_schema.sql
│   │   ├── payment_gateway_schema.sql
│   │   ├── PAYMENT_GATEWAY_SETUP.md
│   │   └── functions/          # create-payment, create-disbursement, create-payout, xendit-webhook, mark-overdue
│   ├── android/                # Android build & release signing setup
│   ├── .env.example            # Mobile environment variable template
│   ├── Makefile                # Flutter-specific build/run commands
│   └── README.MD               # Detailed mobile app & release documentation
└── admin/                      # React + Vite Admin Dashboard + Express Backend
    ├── src/                    # React UI (pages, components, AuthContext, API client)
    ├── vite.config.ts          # Vite configuration
    ├── package.json            # Frontend dependencies and scripts
    ├── README.md               # Admin frontend documentation
    ├── README-INTEGRASI.md     # Quick local integration notes
    └── backend/                # Express.js Admin API
        ├── src/                # Routes, middleware, Midtrans/report/audit services
        ├── docs/               # API_Contract_Sodalis.txt
        ├── postman/            # Postman collection and local environment
        ├── scripts/            # Integration & optimization test scripts
        ├── .env.example        # Admin backend environment variable template
        └── README.md           # Detailed backend API specification & schema contract
```

---

## Prerequisites

- **Mobile (`mobile/`)**
  - Flutter SDK with Dart `^3.9.2` (as specified in `mobile/pubspec.yaml`)
  - Android Studio / Android Emulator or Xcode / iOS Simulator
  - Reachable AI Scoring API origin (HTTP/HTTPS URL serving `POST /predict`) if testing loan applications with live scoring
- **Admin (`admin/` & `admin/backend/`)**
  - Node.js `v18+` and `npm`
- **Backend Services**
  - A configured **Supabase** project (Auth, Postgres, Storage bucket `kyc-documents`, and Edge Functions)
  - Payment sandbox/live credentials configured **only on backend services** (Supabase Edge Function secrets or `admin/backend/.env`, never in mobile or frontend client code)

---

## Quick Start

### 1. Mobile App (`mobile/`)

1. Copy the mobile environment template and fill in your values:

   ```sh
   cp mobile/.env.example mobile/.env
   ```

   Variables in `mobile/.env`:
   - `SUPABASE_URL` — Your Supabase project URL (`https://<project-ref>.supabase.co`)
   - `SUPABASE_ANON_KEY` — Your Supabase publishable/anon key (safe for public clients with RLS)
   - `AI_SCORING_BASE_URL` — Origin-only HTTP(S) URL of the AI scoring server (e.g., ngrok URL without `/predict`)

2. Install dependencies and run from the repository root:

   ```sh
   make pub-get
   make run
   ```

   You can also check diagnostics or run static analysis:

   ```sh
   make doctor
   make analyze
   ```

   For full mobile instructions, Android release signing, and Supabase Edge Function notes, see [`mobile/README.MD`](./mobile/README.MD).

### 2. Admin Dashboard & Backend (`admin/`)

1. Install dependencies for both frontend and backend from the repository root:

   ```sh
   make admin-install
   ```

2. Configure backend environment variables:

   ```sh
   cp admin/backend/.env.example admin/backend/.env
   ```

   Set `PORT` (default `8000`), `FRONTEND_URL` (default `http://localhost:5173`), `ADMIN_USERNAME`, `ADMIN_EMAIL`, `ADMIN_PASSWORD`, `JWT_SECRET`, `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`, and payment keys (`MIDTRANS_*`) inside `admin/backend/.env`.

3. Configure frontend environment variables by creating `admin/.env`:

   ```env
   VITE_API_BASE_URL=http://localhost:8000/api/v1
   ```

4. Start the backend and frontend in separate terminals:

   ```sh
   make admin-backend-dev
   make admin-frontend-dev
   ```

   See [`admin/README.md`](./admin/README.md) and [`admin/backend/README.md`](./admin/backend/README.md) for endpoint contracts, Postman setup, and backend test scripts.

---

## Database & Edge Functions (Supabase)

SQL definitions and Supabase Edge Functions live inside [`mobile/supabase/`](./mobile/supabase/):

1. [`mobile/supabase/schema.sql`](./mobile/supabase/schema.sql) — `borrower_profiles`, `loans`, and `loan_installments`.
2. [`mobile/supabase/investor_schema.sql`](./mobile/supabase/investor_schema.sql) — `investor_profiles`, `investments`, `investor_returns`, and transactional `fund_loan` / `ensure_investor_profile` RPCs.
3. [`mobile/supabase/payment_gateway_schema.sql`](./mobile/supabase/payment_gateway_schema.sql) — `payments`, `disbursements`, `payouts`, `ledger_entries`, `webhook_events`, `investor_balances` view, late-fee (`10%`) helpers, and settlement/payout RPCs.
4. [`mobile/supabase/functions/`](./mobile/supabase/functions/) — Edge Functions for `create-payment`, `create-disbursement`, `create-payout`, `xendit-webhook`, and `mark-overdue`. See [`mobile/supabase/PAYMENT_GATEWAY_SETUP.md`](./mobile/supabase/PAYMENT_GATEWAY_SETUP.md) for deployment and webhook steps.

---

## Root Makefile Commands

Run `make help` from the repository root to view all targets:

| Target | Scope | Description |
|---|---|---|
| `make mobile-help` | Mobile | Show all targets defined in `mobile/Makefile` |
| `make doctor` | Mobile | Run `flutter doctor` |
| `make pub-get` | Mobile | Run `flutter pub get` |
| `make run` | Mobile | Run the Flutter app using `mobile/.env` (`--dart-define-from-file`) |
| `make analyze` | Mobile | Run `flutter analyze` |
| `make format` / `format-check` | Mobile | Format or verify Dart formatting in `mobile/lib` |
| `make test` | Mobile | Run Flutter tests (pass extra flags via `ARGS="..."`) |
| `make build-apk` / `build-appbundle` / `build-ios` | Mobile | Build release artifacts |
| `make clean` / `restart` | Mobile | Clean generated artifacts or clean + `pub get` |
| `make admin-install` | Admin | Run `npm ci` in both `admin/` and `admin/backend/` |
| `make admin-backend-dev` | Admin | Start Express API dev server with file watching |
| `make admin-frontend-dev` | Admin | Start React Vite dev server (`http://localhost:5173`) |
| `make admin-frontend-build` | Admin | Type-check (`tsc -b`) and build production admin bundle |
| `make admin-backend-test` | Admin | Run backend API integration tests |

---

## Security Notes

- Never commit `.env` files, Android keystores (`*.jks`), `key.properties`, service-role keys, JWT secrets, or payment provider secrets.
- `mobile/` only uses the Supabase publishable/anon key on the client; database access must be enforced through Supabase RLS policies and column grants before production deployment.
- `admin/backend/` uses `SUPABASE_SERVICE_ROLE_KEY` exclusively on the Express server and protects admin routes with Bearer JWT authentication.
