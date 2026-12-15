# START IMMO CB — Rental Property Management Platform

Responsive, multi-tenant web application to manage rental properties
(furnished and unfurnished leases), tenants, rent schedules, payments,
private documents, maintenance requests and messaging for
**SCI START IMMO CB** (five residential units in Retiers, France), designed
to evolve into a SaaS product.

---

## Tech Stack

- **Framework:** Next.js (App Router), React, TypeScript
- **Styling:** Tailwind CSS
- **Database, Auth & Storage:** Supabase (PostgreSQL, Row-Level Security,
  multi-tenant isolation via `organization_id`), EU region
- **Transactional emails:** Brevo
- **Testing:** Vitest (unit tests, business calculations) + Playwright
  (end-to-end user flows, desktop and mobile)
- **CI:** GitHub Actions on every pull request and on `main`
- **Code quality:** ESLint, Prettier, Husky, lint-staged, commitlint

## Repository Structure

```text
start-imo-cb/
├── .github/              # CI workflow, pull request and issue templates
├── .husky/               # Git hooks (pre-commit, commit-msg)
├── app/                  # Next.js App Router (pages, layouts, route handlers)
├── docs/                 # Project documentation (services, environments, decisions)
├── e2e/                  # Playwright end-to-end tests
├── lib/                  # Shared utilities (unit tests live next to the code)
├── proxy.ts              # Session refresh + redirect of signed-out visitors
├── supabase/             # Supabase local config, migrations, seed data and DB tests
├── .env.example          # Environment variables template (names only, no secrets)
├── CONTRIBUTING.md       # Branching strategy and commit conventions
└── package.json
```

New folders (`components/`, `services/`, …) are added
by the tickets that need them.

---

## Prerequisites

- **Node.js `>= 22`** (24 LTS recommended, see `.nvmrc`)
- **npm `>= 10`**
- **Docker** (Docker Desktop with WSL integration on Windows) for the local
  Supabase stack

## Getting Started

```bash
git clone git@github.com:1aksne/start-imo-cb.git
cd start-imo-cb
npm install                    # also installs the Git hooks
npx playwright install chromium  # browser for end-to-end tests
npm run db:start               # local Supabase (Docker)
cp .env.example .env.local     # then fill in the values from `npm run db:status`
npm run dev                    # http://localhost:3000
```

## Environment Variables

Defined in `.env.example`. Real values go in `.env.local`, which is git-ignored.

| Variable                               | Scope       | Description                                          |
| :------------------------------------- | :---------- | :--------------------------------------------------- |
| `NEXT_PUBLIC_APP_URL`                  | Public      | Base URL of the application                          |
| `NEXT_PUBLIC_SUPABASE_URL`             | Public      | Supabase project URL                                 |
| `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` | Public      | Supabase publishable key (access enforced by RLS)    |
| `SUPABASE_SECRET_KEY`                  | Server-only | Privileged key, bypasses RLS — never sent to browser |
| `BREVO_API_KEY`                        | Server-only | Brevo transactional email API key                    |
| `EMAIL_FROM`                           | Server-only | Verified sender address                              |

See [docs/services.md](docs/services.md) for environments (local, staging,
prod), providers and account ownership, and
[docs/data-model.md](docs/data-model.md) for the database schema diagram, and
[docs/permissions.md](docs/permissions.md) for roles and data access rules, and
[docs/auth.md](docs/auth.md) for authentication and session policy.

> **Security rule:** never store secrets, private keys or real tenant data in
> the repository or in demo environments.

## Available Commands

| Command                | Description                                |
| :--------------------- | :----------------------------------------- |
| `npm run dev`          | Start the development server               |
| `npm run build`        | Build the production application           |
| `npm run start`        | Run the production build                   |
| `npm run lint`         | Run ESLint                                 |
| `npm run typecheck`    | Generate Next.js route types and run `tsc` |
| `npm run test`         | Run unit tests (Vitest)                    |
| `npm run test:watch`   | Run unit tests in watch mode               |
| `npm run test:e2e`     | Run end-to-end tests (Playwright)          |
| `npm run test:db`      | Run database tests (pgTAP, RLS isolation)  |
| `npm run db:start`     | Start the local Supabase stack (Docker)    |
| `npm run db:status`    | Show local Supabase URLs and keys          |
| `npm run db:reset`     | Recreate local DB from migrations + seed   |
| `npm run db:types`     | Regenerate TypeScript types from the DB    |
| `npm run db:stop`      | Stop the local Supabase stack              |
| `npm run format`       | Format all files with Prettier             |
| `npm run format:check` | Check formatting without writing           |

## Continuous Integration

`.github/workflows/ci.yml` runs on every pull request and on `main`:

1. **Quality checks** — format, lint, typecheck, unit tests, build
2. **Database tests** — applies migrations + seed, lints the schema, runs
   pgTAP tests (RLS isolation)
3. **E2E tests** — Playwright against the production build (desktop + mobile)

All jobs are required to merge into `main`.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). In short: `main` is protected, every
change goes through a branch and a pull request, and commit messages follow
Conventional Commits (enforced by commitlint).
