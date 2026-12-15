# Supabase

This directory holds the local configuration for your Supabase project, along with the migrations, functions, and seed data you add over time. Commit it to version control, but leave out local CLI state such as `.temp/` and any file with secrets, like `functions/.env`.

Run `supabase --help` to see what the CLI can do, or read the [local development guide](https://supabase.com/docs/guides/local-development).

[Supabase](https://supabase.com) is an open source Postgres development platform.

## Demo data (`seed.sql`)

`npm run db:reset` re-creates the local database from the migrations, then loads
[`seed.sql`](seed.sql): a fictitious SCI with 1 building, 5 units, 6 tenants,
shared / furnished / ended / draft leases, rent charges for October–December 2026
with full, partial and missing payments, expenses, a conversation and maintenance
requests.

Demo accounts (local only, password `demo-password`):

| E-mail              | Role   | Scenario                                     |
| ------------------- | ------ | -------------------------------------------- |
| `gerante@demo.test` | admin  | SCI manager                                  |
| `camille@demo.test` | tenant | Shared lease on A1, December partially paid  |
| `alex@demo.test`    | tenant | Furnished A2 + parking P1, December not paid |
| `sam@demo.test`     | tenant | Studio B1, arrears on November and December  |

All data is fictitious (`.test` e-mails, fiction-range phone numbers). Never add
real names, identity documents, leases or bank details to the seed. The seed is
never run against staging or production.
