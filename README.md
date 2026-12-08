# SODALIS Platform

## About SODALIS

SODALIS is a student-focused microfinance platform that connects borrowers
seeking education-related loans with investors who can fund eligible
applications. Borrowers can submit applications and track their status, while
investors can explore loan opportunities and monitor their portfolios. An
AI-scoring service supports application assessment, and administrators use the
admin dashboard to review users and loan applications.

## Repository components

This repository contains the SODALIS mobile app and its admin dashboard:

- [`mobile/`](./mobile/): Flutter app for borrowers and investors. See
  [`mobile/README.MD`](./mobile/README.MD) for mobile setup and release details.
- [`admin/`](./admin/): React/Vite admin dashboard and Express API backend.
  See [`admin/README.md`](./admin/README.md) and
  [`admin/backend/README.md`](./admin/backend/README.md).

## Requirements

- Flutter SDK and Dart version required by `mobile/pubspec.yaml`.
- Node.js and npm for the admin frontend and backend.
- Supabase projects/configuration required by each app. The mobile app uses its
  publishable/anon key with RLS; keep service-role and payment-provider secrets
  on the backend only.

## Mobile app

Before the first run, copy `mobile/.env.example` to `mobile/.env` and set the
mobile app's Supabase publishable/anon key and AI scoring URL. The local
`.env` file is ignored by Git.

```sh
make mobile-help
make pub-get
make run
make analyze
make test
```

Run the mobile-specific instructions from [`mobile/README.MD`](./mobile/README.MD).

## Admin dashboard and API

Install dependencies:

```sh
make admin-install
```

Configure local environment files before starting the services. Copy
`admin/backend/.env.example` to `admin/backend/.env` and set the required
credentials and service keys there. Do not commit `.env` files.

Run the frontend and backend in separate terminals:

```sh
make admin-frontend-dev
make admin-backend-dev
```

The frontend expects `VITE_API_BASE_URL` to point to the backend API, for
example `http://127.0.0.1:8000/api/v1`.

## Root Makefile

The root `Makefile` dispatches the existing Flutter shortcuts to `mobile/` and
provides separate admin install, development, and build targets. Run `make help`
to see all available targets.
