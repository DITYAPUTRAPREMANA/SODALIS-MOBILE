# Sodalis Micro-Finance — Admin Terminal

Web administration portal and REST API backend for the Sodalis student microfinance platform.

## Architecture & Tech Stack

- **Frontend (`admin/src/`)**: React 18, TypeScript, Vite 6, React Router v6, Recharts, Lucide React
- **Backend (`admin/backend/`)**: Node.js (`v18+`), Express.js, `@supabase/supabase-js` (Service Role), `jsonwebtoken`, `multer`, `exceljs`, `pdfkit`, `midtrans-client`

## Features & Routes

| Route | Page | Purpose |
|---|---|---|
| `/login` | `AdminLogin` | Credential-based admin login storing JWT session token in `sessionStorage` |
| `/` | `Dashboard` | KPI cards (`Total Disbursed Capital`, `Pending Action Queue`, `Active Capital Liquidity`), disbursement/repayment velocity chart, and recent registrations |
| `/users` | `UserRegistrations` | Search and filter registered borrowers/investors, approve or reject KYC verification |
| `/loans` | `LoanApplications` | Search and filter loan applications, inspect application details modal, update underwriting status (`under_review`, `approved`, `rejected`) |
| `/audit-logs` | `AuditLogs` | Browse compliance & system event logs filtered by actor, resource, or severity (`info`, `warning`, `critical`) |

All routes except `/login` are guarded by `ProtectedRoute` and `AuthContext`.

## Directory Structure

```text
admin/
├── index.html
├── package.json
├── vite.config.ts
├── README-INTEGRASI.md
├── src/
│   ├── App.tsx                 # Route definitions & AuthProvider wrapper
│   ├── main.tsx                # React entrypoint
│   ├── styles.css              # Dashboard layout & component styles
│   ├── components/             # AdminLayout, Sidebar, PageHeader, DataTable, Pagination, StatusBadge, Feedback, ProtectedRoute, Brand
│   ├── context/AuthContext.tsx # Admin session hydration (/auth/me), signIn, signOut
│   ├── pages/                  # AdminLogin, Dashboard, UserRegistrations, LoanApplications, AuditLogs
│   ├── services/               # api.ts (fetch wrapper), endpoints.ts, adminService.ts
│   └── types/index.ts          # TypeScript contracts for dashboard, users, loans, audit logs
└── backend/                    # Express.js REST API (see backend/README.md)
```

## Local Setup & Run

### 1. Backend API

See [`backend/README.md`](./backend/README.md) for full details. In short:

```bash
cd backend
npm install
cp .env.example .env
# Fill in ADMIN_PASSWORD, JWT_SECRET, SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, and MIDTRANS_* values
npm run dev
```

By default, the Express server runs on `http://localhost:8000` with API routes mounted under `/api/v1`.

### 2. Frontend Dashboard

Create an `.env` file in `admin/` pointing to your running backend API:

```env
VITE_API_BASE_URL=http://localhost:8000/api/v1
```

Then install dependencies and start the Vite development server:

```bash
npm install
npm run dev
```

Or run everything from the repository root using the root `Makefile`:

```bash
make admin-install
make admin-backend-dev
make admin-frontend-dev
```

## Build & Preview

```bash
npm run build    # Runs TypeScript check (tsc -b) + Vite production build
npm run preview  # Serves the built dist/ bundle locally
```

From the repository root:

```bash
make admin-frontend-build
make admin-backend-test
```

## Frontend–Backend Integration Contract

Defined in [`src/services/endpoints.ts`](./src/services/endpoints.ts) relative to `VITE_API_BASE_URL` (e.g. `http://localhost:8000/api/v1`):

| Method | Path | Purpose |
|---|---|---|
| `POST` | `/auth/login` | Admin login with identifier & password; returns JWT access token |
| `GET` | `/auth/me` | Validate Bearer token and load current admin session |
| `GET` | `/dashboard/summary` | KPI cards, disbursement velocity series, and recent registrations |
| `GET` | `/users` | Paginated user registration list with search & verification filter |
| `GET` | `/users/:id` | Detailed user profile joined with role profile |
| `PATCH` | `/users/:id/kyc-decision` | Approve or reject user KYC |
| `GET` | `/loans` | Paginated loan applications list with search & status filter |
| `GET` | `/loans/:id` | Detailed loan record |
| `PATCH` | `/loans/:id/decision` | Update underwriting decision |
| `GET` | `/audit-logs` | Paginated system & compliance audit log list |

Full API contracts, Postman collections, and backend export/webhook endpoints are documented in [`backend/README.md`](./backend/README.md) and [`backend/docs/API_Contract_Sodalis.txt`](./backend/docs/API_Contract_Sodalis.txt).
