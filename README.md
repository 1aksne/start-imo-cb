# START IMMO CB — Rental Property Management Platform

A responsive, multi-tenant web application designed to manage rental properties
(furnished and unfurnished leases), tenants, rent schedules, manual payment
allocations, private documents, technical maintenance requests, and integrated
messaging for **SCI START IMMO CB** (initially managing five residential units
in Retiers, France), engineered with a scalable architecture for future SaaS commercialization.

---

## Architecture & Tech Stack

- **Full-Stack Framework:** Next.js (App Router), React, TypeScript (UI + Server
Actions & API Routes)
- **Database & Auth:** PostgreSQL via Supabase (Row-Level Security & multi-tenant
isolation via `organization_id`)
- **File Storage:** Private S3-compatible object storage (Supabase Storage) with
signed, time-limited URLs
- **Transactional Emails:** Dedicated transactional email provider (invitations,
document notifications, message alerts)
- **Testing:** Vitest (unit & business calculation tests) + Playwright (
end-to-end user flows)
- **Code Quality & Git Hooks:** ESLint v9, Prettier, Husky, and `lint-staged`

### Repository Structure

```text
start-imo-cb/
├── .github/                  # Pull request and issue templates, CI/CD workflows
├── .husky/                   # Pre-commit Git hooks (lint-staged)
├── frontend/                 # Full-Stack Next.js application
│   ├── app/                  # App Router pages, layouts, and API routes
│   ├── actions/              # Server Actions ('use server') for business mutations
│   ├── components/           # Reusable UI components
│   ├── lib/                  # Supabase clients (server/browser), mailer, utilities
│   ├── services/             # Pure business logic (rent schedules, payment allocations)
│   ├── types/                # TypeScript definitions
│   ├── validators/           # Shared Zod validation schemas
│   └── .env.example          # Environment variables template (no secrets)
├── supabase/                 # Database SQL migrations and anonymized seed data
├── CONTRIBUTING.md           # Branching strategy and Conventional Commits guidelines
└── package.json              # Root workspace scripts and lint-staged config
```

---

## Prerequisites

Ensure the following tools are installed on your local machine before getting started:

- **Node.js `>= 20.x` (LTS recommended)**
- **npm `>= 10.x`**
- **Supabase CLI (optional for local database development and migrations)**

---

## Local Installation

1. **Clone the repository:**

```bash
git clone git@github.com:1aksne/start-imo-cb.git
cd start-imo-cb
```

2. **Install root tooling dependencies (Husky & lint-staged):**

```bash
npm install
```

3. **Install frontend application dependencies:**

```bash
cd frontend
npm install
```

4. **Configure environment variables:**
Copy the example environment file and fill in your local credentials (never
commit `.env` or `.env.local` files):

```bash
cp .env.example .env.local
```

5. **Start the development server:**

```bash
npm run dev
```

The application will be available at `http://localhost:3000`.

## Environment Variables

Create a `frontend/.env.local` file based on `frontend/.env.example`.

| Variable | Scope | Description |
| :--- | :--- | :--- |
| `NEXT_PUBLIC_SUPABASE_URL` | Public | Your Supabase project URL |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Public | Supabase anonymous/public API key (protected by RLS) |
| `SUPABASE_SERVICE_ROLE_KEY` | Server-only | Privileged key for server-side admin tasks (never expose to client) |
| `NEXT_PUBLIC_APP_URL` | Public | Base URL of the application (e.g., `http://localhost:3000`) |
| `EMAIL_API_KEY` | Server-only | API key for the transactional email provider |
| `EMAIL_FROM_ADDRESS` | Server-only | Verified sender email address for system notifications |

> **Security Rule:** Never store secrets, private keys, or real tenant data in the repository or public demo environments.

---

## Available Commands

### Frontend (`cd frontend`)

| Command | Description |
| :--- | :--- |
| `npm run dev` | Starts the Next.js development server on port `3000` |
| `npm run build` | Compiles and builds the production application |
| `npm run start` | Runs the compiled production server |
| `npm run lint` | Runs ESLint across all TypeScript and React files |
| `npm run format` | Formats all project files using Prettier |
| `npx prettier --check .` | Verifies code formatting without modifying files |

### Root (`start-imo-cb/`)

- Commits automatically trigger **Husky** and **`lint-staged`**, running ESLint (`--fix`) and Prettier (`--write`) on staged files inside `frontend/`.

---

## Database Migrations & Seeding

All schema changes are versioned through SQL migrations in `supabase/migrations/` and enforce multi-tenant data isolation (`organization_id`) alongside PostgreSQL Row-Level Security (RLS) policies.

```bash
# Link to your remote Supabase project
npx supabase link --project-ref <your-project-ref>

# Apply pending database migrations locally or remotely
npx supabase db push

# Create a new migration file
npx supabase migration new <migration_name>

# Reset local database and load anonymized demo seed data
npx supabase db reset
```

> [!NOTE]
> Seed scripts use strictly anonymized, fictional data (units, leases, payments) for development and demo purposes.

---

## Testing

The project uses Vitest for unit testing business logic (rent charge calculations, partial payment allocations, receipt vs. quittance eligibility) and Playwright for end-to-end testing of critical owner and tenant journeys.

```bash
cd frontend

# Run unit tests (Vitest)
npm run test

# Run unit tests in watch mode
npm run test:watch

# Run end-to-end tests (Playwright)
npm run test:e2e
```

> [!NOTE]
> Test scripts will be activated as the test suites are configured during Phase 1 & Phase 2.

---

## Contrbuting & Git Wrkflows

Please review CONTRIBUTING.md before submitting changes.

- `main` is protected; all changes must go through a dedicated branch (`feature/*`, `fix/*`, `chore/*`, `docs/*`) and a **Pull Request**.
- All commit messages must follow the Conventional Commits specification (e.g., `feat(leases): add furnished lease creation form`).
