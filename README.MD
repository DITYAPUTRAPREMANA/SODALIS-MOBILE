# SODALIS Mobile

SODALIS is a Flutter mobile application for a student-loan platform. It has
separate borrower and investor experiences, uses Supabase for authentication and
application data, and can request an AI credit assessment from a FastAPI model.

## Main features

- Email OTP authentication, password recovery, and role-based navigation.
- Borrower registration and KYC document upload to Supabase Storage.
- Loan application form with AI scoring through the model's `POST /predict`
  endpoint.
- Borrower loan status, installment schedule, and payment screens.
- Investor loan marketplace, funding, portfolio, and return history.
- Supabase RPC `fund_loan` records investor funding and updates the loan in one
  database transaction.

> The AI service returns an eligibility status, credit score, and explanation.
> It does not create installment schedules or process payments.

## Project structure

```text
lib/
  core/                   Shared configuration, theme, services, and widgets
  features/
    ai_scoring/           FastAPI request/response models and client
    auth/                 Authentication screens and service
    borrower/             Borrower screens, models, and Supabase service
    investor/             Investor screens, models, and widgets
    kyc/                  Registration and KYC document upload
  routes/                 GoRouter configuration
supabase/                 SQL schema and investor RPC/policies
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

To supply runtime configuration with Make, keep the full `ARGS` value quoted.
Replace the example values with your own project credentials and current
FastAPI/ngrok origin:

```sh
make run ARGS="--dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_OR_ANON_KEY --dart-define=AI_SCORING_BASE_URL=https://YOUR_SCORING_HOST"
```

Or run Flutter directly:

```sh
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_OR_ANON_KEY \
  --dart-define=AI_SCORING_BASE_URL=https://YOUR_SCORING_HOST
```

`AI_SCORING_BASE_URL` must be an HTTP(S) origin only: do not append `/predict`,
another path, query parameters, or a trailing endpoint. The app adds `/predict`
when it sends a scoring request. If the scoring server is not running or its
URL is unavailable, AI scoring and loan application submission will fail, but
the app can still start.

The app currently has default Supabase configuration in
`lib/core/supabase_config.dart`. Runtime `--dart-define` values can override
those defaults. Do not put service-role keys, payment-provider secrets, or
other private credentials in the Flutter app or this README. Treat the
publishable/anon key as public and secure database access with Supabase RLS.

## Supabase setup

1. Configure Supabase Auth for the email OTP flow used by the app.
2. Review and apply `supabase/schema.sql` to create the borrower, loan, and
   installment tables.
3. Review and apply `supabase/investor_schema.sql` for investor profiles,
   investments, returns, and the `fund_loan` RPC.
4. Create the Storage bucket configured as `SUPABASE_KYC_BUCKET` (defaults to
   `kyc-documents`) and configure suitable upload/read policies.
5. If using the payment or disbursement features, deploy and configure the
   corresponding Supabase Edge Functions used by the app.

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
