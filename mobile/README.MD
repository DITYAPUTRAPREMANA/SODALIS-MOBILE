# SODALIS Mobile

SODALIS is a Flutter mobile application for a student-loan platform. It has
separate borrower and investor experiences, uses Supabase for authentication and
application data, and can request an AI credit assessment from a FastAPI model.

## Main features

- Email OTP authentication, password recovery, and role-based navigation.
- Borrower and investor profiles with bank selection (`BankDropdown`) and account management.
- Borrower and investor KYC registration and document upload to Supabase Storage (`kyc-documents`) with retry handling.
- Loan application form with AI credit scoring through the model's `POST /predict` endpoint.
- Borrower loan status, disbursement tracking, installment schedules, and Xendit checkout flows (VA, QRIS, e-wallet) with 10% overdue fee handling.
- Investor loan marketplace, atomic funding via Supabase RPC `fund_loan`, portfolio tracking, ledger history, and manual withdrawal requests.

> The AI service returns an eligibility status, credit score, and explanation.
> It does not create installment schedules or process payments.

## Project structure

```text
lib/
  core/                   Shared configuration, theme, widgets, bank utils, and Xendit gateway client
  features/
    ai_scoring/           FastAPI request/response models and client
    auth/                 Authentication screens and service
    borrower/             Borrower screens, profile, models, and Supabase service
    investor/             Investor marketplace, portfolio, ledger/withdrawals, profile, and service
    kyc/                  Registration and KYC document upload with retry
  routes/                 GoRouter configuration with auth & verification guards
supabase/                 SQL schemas, RLS policies, RPCs, and Deno Edge Functions
  functions/              create-payment, create-disbursement, create-payout, xendit-webhook, mark-overdue
assets/images/            App image assets
Makefile                  Common Flutter development commands
```

## Requirements

- Flutter SDK with Dart `3.9.2` or newer (as required by `pubspec.yaml`).
- Xcode and an iOS Simulator for iOS development, or Android Studio/emulator
  for Android development.
- A Supabase project for authentication and app data.
- The FastAPI scoring service and its reachable base URL to submit applications
  that use AI scoring.

Check your local setup:

```sh
flutter doctor
```

## Install and run

From the project root:

```sh
flutter pub get
```

Run on the currently selected device:

```sh
flutter run
```

The project also provides Makefile shortcuts:

```sh
make help
make doctor
make pub-get
make run
```

Copy the example environment file once, then replace its placeholders with
your project values:

```sh
cp mobile/.env.example mobile/.env
```

From the repository root, run the app without repeating configuration flags:

```sh
make run
```

The mobile Makefile loads `mobile/.env` for `run` and build targets. When
running Flutter directly from `mobile/`, use:

```sh
flutter run --dart-define-from-file=.env
```

The local `.env` file is ignored by Git; do not commit it. Update
`AI_SCORING_BASE_URL` whenever your ngrok URL changes.

`AI_SCORING_BASE_URL` must be an HTTP(S) origin only: do not append `/predict`,
another path, query parameters, or a trailing endpoint. The app adds `/predict`
when it sends a scoring request. If the scoring server is not running or its
URL is unavailable, AI scoring and loan application submission will fail, but
the app can still start.

Flutter compiles these values into the app. Do not put service-role keys,
payment-provider secrets, or other private credentials in the Flutter app or
this README. Treat the publishable/anon key as public and secure database
access with Supabase RLS.

## Supabase setup

1. Configure Supabase Auth for the email OTP flow used by the app.
2. Review and apply `supabase/schema.sql` to create the borrower, loan, and
   installment tables.
3. Review and apply `supabase/investor_schema.sql` for investor profiles,
   investments, returns, and the `fund_loan` RPC.
4. Review and apply `supabase/payment_gateway_schema.sql` for `payments`,
   `disbursements`, `payouts`, `ledger_entries`, `webhook_events`, the
   `investor_balances` view, late-fee (`10%`) rules, and strict RLS/column grants.
5. Create the Storage bucket configured as `SUPABASE_KYC_BUCKET` (defaults to
   `kyc-documents`) and configure suitable upload/read policies.
6. Deploy and configure the Supabase Edge Functions in `supabase/functions/`
   (`create-payment`, `create-disbursement`, `create-payout`, `xendit-webhook`,
   `mark-overdue`) following `supabase/PAYMENT_GATEWAY_SETUP.md`.

**Security note:** the checked-in SQL includes development/demo data and
permissive policies (including policies with `USING (true)`). Do not apply those
policies unchanged to a production project. Review the policies, restrict rows
to the authenticated owner/authorized role, and remove demo data before
production use.

## Android release signing

The Android app has a minimum SDK of API 28 (Android 9) and targets API 34.
Android backups are disabled in the app manifest. Release builds use a release
keystore; they no longer fall back to Flutter's debug signing key.

Generate a release keystore locally. `keytool` will prompt for passwords and
certificate details:

```sh
keytool -genkey -v \
  -keystore android/app/sodalis-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias sodalis
```

Create `android/key.properties` locally with the values for that keystore:

```properties
storePassword=YOUR_KEYSTORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=sodalis
storeFile=app/sodalis-release.jks
```

`android/key.properties` and keystore files are excluded by `.gitignore`.
Keep secure backups of the keystore and passwords: losing the signing key can
prevent publishing app updates under the same application identity. Do not
commit or share these files.

Once configured, build a release APK with:

```sh
flutter build apk --release
```

Or build and copy it to the ignored security-audit folder:

```sh
make build-apk-release-audit
```

## Useful commands

```sh
make analyze                 # Flutter static analysis
make format                  # Format Dart files
make format-check            # Check Dart formatting
make test                    # Run Flutter tests
make build-apk               # Build Android APK
make build-apk-release-audit # Build release APK and copy it to audit folder
make build-appbundle         # Build Android App Bundle
make build-ios               # Build iOS app
make clean                   # Remove generated build files
```

There is currently no `test/` directory in the repository, so `make test` needs
Flutter tests to be added before it can run successfully.

Pass extra Flutter arguments through `ARGS`, for example:

```sh
make analyze ARGS="--no-pub"
make test ARGS="--coverage"
```
