# Data model

Source of truth: SQL migrations in [`supabase/migrations/`](../supabase/migrations/).
This diagram shows tables, keys and relations; see the migrations for every column and constraint.

## Conventions

- **Multi-tenant**: every business table has `organization_id`. Child tables reference their
  parent with a composite foreign key `(parent_id, organization_id)`, so a row can never point
  to data of another organization.
- **Money**: integer cents (`*_cents`), EUR. Use `formatEuros()` from `lib/format.ts` to display.
- **Dates**: `date` for business dates (lease start, due date, payment date), `timestamptz` for
  events (`created_at`, `updated_at`, `read_at`...).
- **History**: rows referenced by leases, charges or payments cannot be deleted
  (`on delete restrict`); a rent charge is cancelled with `cancelled_at`, not deleted.
- **Security**: Row Level Security is enabled on every table. Access policies are added in the
  RLS ticket; until then, nothing is readable through the API.

## Diagram

```mermaid
erDiagram
    %% Identity
    AUTH_USERS ||--|| PROFILES : "has"
    ORGANIZATIONS ||--o{ MEMBERSHIPS : "has"
    PROFILES ||--o{ MEMBERSHIPS : "belongs to"

    %% Property
    ORGANIZATIONS ||--o{ PROPERTIES : "owns"
    PROPERTIES ||--o{ UNITS : "contains"

    %% Leasing
    ORGANIZATIONS ||--o{ TENANT_PROFILES : "knows"
    PROFILES |o--o{ TENANT_PROFILES : "account of"
    UNITS ||--o{ LEASES : "rented by"
    LEASES ||--|{ LEASE_TENANTS : "signed by"
    TENANT_PROFILES ||--o{ LEASE_TENANTS : "signs"

    %% Finances
    LEASES ||--o{ RENT_CHARGES : "owes"
    LEASES ||--o{ PAYMENTS : "receives"
    PAYMENTS ||--o{ PAYMENT_ALLOCATIONS : "split into"
    RENT_CHARGES ||--o{ PAYMENT_ALLOCATIONS : "settled by"
    ORGANIZATIONS ||--o{ EXPENSES : "spends"
    PROPERTIES |o--o{ EXPENSES : "about"
    UNITS |o--o{ EXPENSES : "about"

    %% Exchanges
    ORGANIZATIONS ||--o{ CONVERSATIONS : "has"
    LEASES |o--o{ CONVERSATIONS : "about"
    CONVERSATIONS ||--o{ CONVERSATION_PARTICIPANTS : "has"
    MEMBERSHIPS ||--o{ CONVERSATION_PARTICIPANTS : "takes part"
    CONVERSATIONS ||--o{ MESSAGES : "contains"
    PROFILES |o--o{ MESSAGES : "sends"
    UNITS ||--o{ MAINTENANCE_REQUESTS : "concerns"
    LEASES |o--o{ MAINTENANCE_REQUESTS : "about"
    CONVERSATIONS |o--o{ MAINTENANCE_REQUESTS : "discussed in"
    ORGANIZATIONS ||--o{ DOCUMENTS : "stores"
    LEASES |o--o{ DOCUMENTS : "about"
    MAINTENANCE_REQUESTS |o--o{ DOCUMENTS : "attached to"
    MEMBERSHIPS ||--o{ NOTIFICATIONS : "receives"
    ORGANIZATIONS ||--o{ AUDIT_LOGS : "records"

    ORGANIZATIONS {
        uuid id PK
        text name
    }
    PROFILES {
        uuid id PK "= auth.users.id"
        text full_name
        text phone
    }
    MEMBERSHIPS {
        uuid id PK
        uuid organization_id FK
        uuid user_id FK
        member_role role "admin | tenant"
    }
    PROPERTIES {
        uuid id PK
        uuid organization_id FK
        text name
        text address_line1
        text postal_code
        text city
    }
    UNITS {
        uuid id PK
        uuid organization_id FK
        uuid property_id FK
        text label "unique per property"
        unit_type type
        numeric surface_m2
    }
    TENANT_PROFILES {
        uuid id PK
        uuid organization_id FK
        uuid user_id FK "null until invited"
        text first_name
        text last_name
        text email
    }
    LEASES {
        uuid id PK
        uuid organization_id FK
        uuid unit_id FK
        lease_type type
        lease_status status "draft | active | ended"
        date start_date
        date end_date
        int rent_cents
        int charges_cents
        int deposit_cents
        smallint payment_day
    }
    LEASE_TENANTS {
        uuid lease_id PK
        uuid tenant_profile_id PK
        bool is_primary "one per lease"
    }
    RENT_CHARGES {
        uuid id PK
        uuid organization_id FK
        uuid lease_id FK
        date period_start
        date period_end
        date due_date
        int total_cents "rent + charges"
        timestamptz cancelled_at
    }
    PAYMENTS {
        uuid id PK
        uuid organization_id FK
        uuid lease_id FK
        int amount_cents
        date paid_on
        payment_method method
        payment_source source "manual | bank_import"
        text external_id "bank transaction id"
    }
    PAYMENT_ALLOCATIONS {
        uuid id PK
        uuid payment_id FK
        uuid rent_charge_id FK
        int amount_cents
    }
    EXPENSES {
        uuid id PK
        uuid organization_id FK
        uuid property_id FK
        uuid unit_id FK
        expense_category category
        int amount_cents
        date spent_on
        bool is_recoverable
    }
    CONVERSATIONS {
        uuid id PK
        uuid organization_id FK
        uuid lease_id FK
        text subject
        timestamptz last_message_at
    }
    CONVERSATION_PARTICIPANTS {
        uuid conversation_id PK
        uuid user_id PK
        timestamptz last_read_at
    }
    MESSAGES {
        uuid id PK
        uuid conversation_id FK
        uuid sender_id FK
        text body
    }
    MAINTENANCE_REQUESTS {
        uuid id PK
        uuid organization_id FK
        uuid unit_id FK
        uuid lease_id FK
        uuid conversation_id FK
        text title
        maintenance_status status
        maintenance_priority priority
    }
    DOCUMENTS {
        uuid id PK
        uuid organization_id FK
        document_type type
        text storage_path "Storage object"
        bool visible_to_tenant
    }
    NOTIFICATIONS {
        uuid id PK
        uuid organization_id FK
        uuid user_id FK
        text type "e.g. message.received"
        timestamptz read_at
    }
    AUDIT_LOGS {
        bigint id PK
        uuid organization_id FK
        uuid actor_id
        text action
        text entity_type
        uuid entity_id
        jsonb changes
    }
```

## Derived data

| View                   | Purpose                                                                                      |
| ---------------------- | -------------------------------------------------------------------------------------------- |
| `rent_charge_balances` | Paid amount, balance and status (`unpaid`, `partially_paid`, `paid`, `cancelled`) per charge |

## Rules enforced by the database

| Rule                                                                           | Mechanism                               |
| ------------------------------------------------------------------------------ | --------------------------------------- |
| A profile is created for every new auth user                                   | trigger `on_auth_user_created`          |
| Two non-draft leases of the same unit cannot overlap                           | exclusion constraint                    |
| Allocations stay within the payment amount and the charge total, on one lease  | trigger `check_payment_allocation`      |
| A payment or charge amount cannot drop below what is already allocated         | triggers on `payments`, `rent_charges`  |
| A bank transaction cannot be imported twice                                    | unique `(organization_id, external_id)` |
| Conversation participants and notification recipients are organization members | foreign key to `memberships`            |
| Audit log rows cannot be updated, deleted or truncated                         | trigger `prevent_audit_log_change`      |
