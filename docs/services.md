# Services & Environments

This document lists every external service the application depends on, which
environment uses what, and who owns each account. **It never contains secrets**:
credentials live in a password manager and in each environment's settings.

## Environments

| Environment | Purpose                         | Database / Auth / Storage               | Data                     |
| :---------- | :------------------------------ | :-------------------------------------- | :----------------------- |
| `local`     | Day-to-day development          | Supabase CLI (Docker)                   | Fictional seed data only |
| `staging`   | Demos, client acceptance (beta) | Supabase cloud — `start-imo-cb-staging` | Fictional seed data only |
| `prod`      | Live application                | Supabase cloud — `start-imo-cb-prod`    | Real data, after go-live |

Rules:

- Real tenant data **only** in `prod`, and only after validation (spec §7).
- `staging` and `prod` never share keys, users or storage buckets.
- Schema changes reach `staging` and `prod` only through versioned migrations
  (`supabase/migrations/`), never by editing tables in the dashboard.

## Services

| Service              | Provider         | Region     | Used by       |
| :------------------- | :--------------- | :--------- | :------------ |
| PostgreSQL + Auth    | Supabase         | EU (Paris) | staging, prod |
| Private file storage | Supabase Storage | EU (Paris) | staging, prod |
| Transactional emails | Brevo (planned)  | EU         | staging, prod |
| Domain name          | _to be decided_  | —          | prod          |
| Hosting              | _CD ticket_      | —          | staging, prod |

## Account Ownership

Technical accounts (Supabase) are created under the developer's account, in an
organization dedicated to this project, and **transferred to SCI START IMMO CB
at delivery**.

Accounts tied to the SCI's legal identity — data processing agreement (GDPR),
sender identity, billing, DNS — are **created by the SCI directly**, with the
developer invited as a user: the Brevo account and the domain name.

| Account               | Current owner | To transfer at delivery |
| :-------------------- | :------------ | :---------------------- |
| Supabase organization | Developer     | Yes                     |
| Brevo account         | SCI           | — (owned by the SCI)    |
| Domain name           | SCI           | — (owned by the SCI)    |
| GitHub repository     | Developer     | To be decided           |

## Provisioning Checklist

- [x] Supabase organization `START IMMO CB` created
- [x] Supabase project `start-imo-cb-staging` created (region: Paris)
- [x] Supabase project `start-imo-cb-prod` created (region: Paris)
- [x] Database passwords stored in the password manager
- [x] Local stack runs (`npm run db:start`)

Brevo is set up later, with the Phase 4 "Transactional emails" ticket, once the
SCI has chosen its domain and sender address. Until then, Supabase sends auth
emails itself (locally they are caught by the test inbox).

## Local Development

Requires Docker (Docker Desktop with WSL integration on Windows).

```bash
npm run db:start    # start the local Supabase stack
npm run db:status   # print local URL and keys (copy them into .env.local)
npm run db:reset    # recreate the local database from migrations + seed
npm run db:stop     # stop the stack
```

Local Studio (database UI): http://localhost:54323
Local email inbox (catches all auth emails): http://localhost:54324
