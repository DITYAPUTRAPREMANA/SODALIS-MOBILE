# Sodalis Mobile App: Authentication & KYC

## 1. Overview

Supabase Auth handles email OTP authentication. Every account has one shared
row in `public.users`; borrower-only academic and banking details are stored
in `public.borrower_profiles`. Both borrower and investor routes use
`users.is_verified` as the verification gate.

Loans continue to reference `borrower_profiles.id`; this auth design does not
change the loan relationship.

## 2. Database Schema

The app's shared account row uses:

| Column | Type | Description |
| --- | --- | --- |
| `id` | UUID (PK/FK) | Must equal `auth.users.id` |
| `email` | Text | Account email |
| `role` | Text | `borrower` or `investor` |
| `full_name` | Text | Account name |
| `is_verified` | Boolean | Defaults to `false`; admin-controlled |
| `phone` | Text | Optional phone collected at registration |
| `kyc_document_path` | Text | Private Storage object path, not a public URL |

Borrower rows use `borrower_profiles.user_id` as a unique, non-null FK to
`users.id`. The app writes `full_name`, `email`, `nim`, `gpa`, and
`bank_account`; uncollected/scoring fields should remain null until supplied by
the user or scoring service. The table also has a legacy `is_verified` column;
the app does not use it for authorization. `users.is_verified` is authoritative.

The existing screenshot schema does not include `users.phone`,
`users.kyc_document_path`, or `borrower_profiles.bank_account`. Apply this
one-time migration in Supabase SQL Editor before using the updated app:

```sql
alter table public.users
  add column if not exists phone text,
  add column if not exists kyc_document_path text;

alter table public.borrower_profiles
  add column if not exists bank_account text,
  alter column is_verified set default false;

alter table public.borrower_profiles
  alter column phone drop default,
  alter column phone drop not null,
  alter column university drop default,
  alter column university drop not null,
  alter column major drop default,
  alter column major drop not null,
  alter column semester drop default,
  alter column semester drop not null,
  alter column sks drop default,
  alter column sks drop not null,
  alter column attendance_rate drop default,
  alter column attendance_rate drop not null,
  alter column ai_trust_score drop default,
  alter column ai_trust_score drop not null,
  alter column score_tier drop default,
  alter column score_tier drop not null,
  alter column credit_limit drop default,
  alter column credit_limit drop not null,
  alter column used_limit drop default,
  alter column used_limit drop not null;
```

Existing data is not changed by dropping defaults or making those uncollected
columns nullable. Review existing sample values separately before relying on
them.

The relationship expected by the app/database is:

```sql
alter table public.borrower_profiles
  add constraint borrower_profiles_user_id_fkey
  foreign key (user_id) references public.users(id) on delete cascade;

create unique index if not exists borrower_profiles_user_id_uidx
  on public.borrower_profiles(user_id);
```

Run the relationship statements only if the FK and unique index do not already
exist. The `user_id` column should be `NOT NULL` after every real borrower row
has been linked to a `users` account.

## 3. Row-Level Security

Enable RLS and allow authenticated users to read their own rows and create
their own account/profile. Do not add user update policies for verification or
role fields; those should be changed by a trusted admin/backend.

```sql
alter table public.users enable row level security;
alter table public.borrower_profiles enable row level security;

create policy "Users can read their own account"
on public.users
for select to authenticated
using ((select auth.uid()) = id);

create policy "Users can create their own account"
on public.users
for insert to authenticated
with check (
  (select auth.uid()) = id
  and role in ('borrower', 'investor')
  and is_verified = false
);

create policy "Users can read their own borrower profile"
on public.borrower_profiles
for select to authenticated
using ((select auth.uid()) = user_id);

create policy "Users can create their own borrower profile"
on public.borrower_profiles
for insert to authenticated
with check (
  (select auth.uid()) = user_id
  and is_verified = false
);
```

Remove any old public policies that use `true` for borrower-profile reads,
inserts, or updates. Check existing policies before applying duplicate policy
names. Never allow users to update `users.is_verified`, `borrower_profiles.is_verified`,
or their account role.

## 4. Private KYC Storage

Create a **private** bucket named `kyc-documents`. The app uploads files under
`<auth-user-uuid>/<timestamp>_<filename>` and saves that path in
`users.kyc_document_path`.

Authenticated-user Storage policies should restrict insert, select, and delete
to the user's own folder:

```sql
create policy "Users can upload their own KYC documents"
on storage.objects
for insert to authenticated
with check (
  bucket_id = 'kyc-documents'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

create policy "Users can read their own KYC documents"
on storage.objects
for select to authenticated
using (
  bucket_id = 'kyc-documents'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

create policy "Users can remove their own KYC documents"
on storage.objects
for delete to authenticated
using (
  bucket_id = 'kyc-documents'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);
```

Apply each Storage policy only once. Never expose KYC files publicly or put a
Supabase `service_role`/secret key in the mobile app.

## 5. OTP and Profile Flow

1. Registration requests an email OTP and stores role/name metadata in the Auth
   user.
2. The user enters the six-digit numeric code; the app verifies it with
   `OtpType.email`.
3. After verification, the app uploads the KYC document and creates the shared
   `users` row with `is_verified = false`.
4. Borrower registration additionally creates a linked `borrower_profiles`
   row. Investor registration needs only the shared account row.
5. Login and routing load role and verification from `public.users`. Borrower
   NIM is loaded from `borrower_profiles`. An unverified account remains on
   its role-specific waiting screen.
6. Password recovery verifies a recovery OTP before changing the password.

The OTP SDK calls are:

```dart
await supabase.auth.signInWithOtp(email: email.trim());

await supabase.auth.verifyOTP(
  email: email.trim(),
  token: code.trim(),
  type: OtpType.email,
);
```

There are no magic-link redirects or deep-link callbacks in this flow.

## 6. Supabase Configuration

Pass the Supabase project URL, publishable/anon key, and optional bucket name
when running the app:

```sh
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_OR_ANON_KEY \
  --dart-define=SUPABASE_KYC_BUCKET=kyc-documents
```

Configure Supabase Auth email templates to display `{{ .Token }}` as the
six-digit code, configure custom SMTP, and set the OTP length to six.
