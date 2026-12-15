# Roles and permissions

Access is enforced **by the database** (Row Level Security policies in
[`supabase/migrations/*_rls_policies.sql`](../supabase/migrations/)), not by the UI.
Hiding a button is never a security measure.

## Roles

Roles are per organization (`memberships.role`):

| Role     | Who                  | Scope                                                   |
| -------- | -------------------- | ------------------------------------------------------- |
| `admin`  | The SCI manager      | All data of her organization                            |
| `tenant` | A tenant with access | Only what concerns his own leases (current and past)    |
| _anon_   | Not signed in        | Nothing                                                 |
| service  | Server secret key    | Bypasses RLS — trusted server code only (invites, jobs) |

A future platform admin role (several SCIs) is out of scope for V1.

## Access matrix

R = read, W = create / update / delete. "His" = linked to a non-draft lease the
tenant is on (current or ended).

| Data                        | Admin (own organization) | Tenant                                                  |
| --------------------------- | ------------------------ | ------------------------------------------------------- |
| Organization                | R, update                | R                                                       |
| Profiles                    | R (members)              | R (himself, admins, conversation partners), update self |
| Memberships                 | R, W (except her own)    | R (his own)                                             |
| Properties, units           | R, W                     | R (his)                                                 |
| Tenant profiles             | R, W                     | R (himself and co-tenants)                              |
| Leases, lease tenants       | R, W (drafts included)   | R (his, drafts excluded)                                |
| Rent charges, payments      | R, W                     | R (his)                                                 |
| Rent charge balances (view) | R                        | R (his)                                                 |
| Expenses                    | R, W                     | —                                                       |
| Conversations               | R, W                     | R (participant), open one (about his lease or general)  |
| Messages                    | R, post (participant)    | R, post (participant)                                   |
| Maintenance requests        | R, W                     | R (his), report on a current lease (status `open`)      |
| Documents                   | R, W                     | R (his, only if `visible_to_tenant`)                    |
| Notifications               | R, mark read (her own)   | R, mark read (his own)                                  |
| Audit log                   | R                        | —                                                       |

Notes:

- An admin signed in with her password only (`aal1`) sees nothing but her own
  profile and memberships until she enters her 2FA code (see [auth.md](auth.md)).

- New conversations automatically include their creator and every admin.
- Messages cannot be edited or deleted; the audit log cannot be changed at all.
- `notes` columns of tenant profiles, leases, properties and payments are
  visible to the tenants concerned: never write confidential remarks there.

## Server side

Server code (Server Actions, Route Handlers) must use the **signed-in user's
session** so these policies apply. The secret key (`SUPABASE_SECRET_KEY`) is
reserved for tasks that have no user (invitations, bank imports, scheduled
jobs) and must check permissions itself.

## Tests

`npm run test:db` runs [`supabase/tests/database/rls.test.sql`](../supabase/tests/database/rls.test.sql):
two organizations, admins, tenants and an anonymous visitor, checking what each
one can read and do. The **Database tests** CI job runs it on every pull request.
