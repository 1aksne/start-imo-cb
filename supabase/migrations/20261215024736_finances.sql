-- Domain 4: finances (rent charges, payments, allocations, expenses)
-- All amounts are integer cents (EUR).

-- ---------------------------------------------------------------------------
-- Enums
-- ---------------------------------------------------------------------------

create type public.payment_method as enum (
  'bank_transfer',
  'direct_debit',
  'check',
  'cash',
  'card',
  'other'
);

-- Where a payment record comes from: typed by an admin or imported from a bank feed
create type public.payment_source as enum (
  'manual',
  'bank_import'
);

create type public.expense_category as enum (
  'works',
  'maintenance',
  'insurance',
  'property_tax',
  'condo_fees',
  'utilities',
  'management_fees',
  'loan_interest',
  'other'
);

-- ---------------------------------------------------------------------------
-- Rent charges: what a lease owes for a period (one per lease and period)
-- ---------------------------------------------------------------------------

create table public.rent_charges (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null,
  lease_id uuid not null,
  period_start date not null,
  period_end date not null,
  due_date date not null,
  rent_cents integer not null check (rent_cents >= 0),
  charges_cents integer not null default 0 check (charges_cents >= 0),
  total_cents integer generated always as (rent_cents + charges_cents) stored,
  -- Set when the charge is cancelled (e.g. created by mistake); kept for history
  cancelled_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (lease_id, organization_id)
    references public.leases (id, organization_id) on delete restrict,
  check (period_end >= period_start),
  unique (lease_id, period_start),
  unique (id, organization_id)
);

comment on table public.rent_charges is 'Amount owed by a lease for a period (rent call). Amounts in cents.';
comment on column public.rent_charges.total_cents is 'rent_cents + charges_cents, computed by the database.';

create index rent_charges_organization_id_idx on public.rent_charges (organization_id);
create index rent_charges_due_date_idx on public.rent_charges (due_date);

create trigger rent_charges_set_updated_at
  before update on public.rent_charges
  for each row execute function public.set_updated_at();

alter table public.rent_charges enable row level security;

-- ---------------------------------------------------------------------------
-- Payments: money received for a lease. Ready for a future bank feed import.
-- ---------------------------------------------------------------------------

create table public.payments (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null,
  lease_id uuid not null,
  amount_cents integer not null check (amount_cents > 0),
  paid_on date not null,
  method public.payment_method not null,
  source public.payment_source not null default 'manual',
  -- Bank transaction id when imported; prevents importing the same transaction twice
  external_id text,
  reference text,
  notes text,
  recorded_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (lease_id, organization_id)
    references public.leases (id, organization_id) on delete restrict,
  check (source <> 'bank_import' or external_id is not null),
  unique (organization_id, external_id),
  unique (id, organization_id)
);

comment on table public.payments is 'Money received for a lease. Amounts in cents.';
comment on column public.payments.external_id is 'Bank transaction id for imported payments (unique per organization).';

create index payments_lease_id_idx on public.payments (lease_id);
create index payments_paid_on_idx on public.payments (paid_on);
create index payments_recorded_by_idx on public.payments (recorded_by);

create trigger payments_set_updated_at
  before update on public.payments
  for each row execute function public.set_updated_at();

alter table public.payments enable row level security;

-- ---------------------------------------------------------------------------
-- Payment allocations: which part of a payment settles which rent charge
-- ---------------------------------------------------------------------------

create table public.payment_allocations (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null,
  payment_id uuid not null,
  rent_charge_id uuid not null,
  amount_cents integer not null check (amount_cents > 0),
  created_at timestamptz not null default now(),
  foreign key (payment_id, organization_id)
    references public.payments (id, organization_id) on delete cascade,
  foreign key (rent_charge_id, organization_id)
    references public.rent_charges (id, organization_id) on delete restrict,
  unique (payment_id, rent_charge_id)
);

comment on table public.payment_allocations is 'Part of a payment applied to a rent charge. Amounts in cents.';

create index payment_allocations_rent_charge_id_idx on public.payment_allocations (rent_charge_id);

alter table public.payment_allocations enable row level security;

-- Keeps allocations consistent: same lease, no over-allocation of a payment
-- or a charge. Rows are locked so concurrent inserts cannot both pass.
create function public.check_payment_allocation()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_payment public.payments%rowtype;
  v_charge public.rent_charges%rowtype;
  v_payment_total bigint;
  v_charge_total bigint;
begin
  select * into v_payment from public.payments where id = new.payment_id for update;
  select * into v_charge from public.rent_charges where id = new.rent_charge_id for update;

  if v_payment.lease_id <> v_charge.lease_id then
    raise exception 'Payment and rent charge belong to different leases';
  end if;

  if v_charge.cancelled_at is not null then
    raise exception 'Cannot allocate a payment to a cancelled rent charge';
  end if;

  select coalesce(sum(amount_cents), 0) + new.amount_cents into v_payment_total
  from public.payment_allocations
  where payment_id = new.payment_id and id <> new.id;

  if v_payment_total > v_payment.amount_cents then
    raise exception 'Allocations (% cents) exceed payment amount (% cents)',
      v_payment_total, v_payment.amount_cents;
  end if;

  select coalesce(sum(amount_cents), 0) + new.amount_cents into v_charge_total
  from public.payment_allocations
  where rent_charge_id = new.rent_charge_id and id <> new.id;

  if v_charge_total > v_charge.total_cents then
    raise exception 'Allocations (% cents) exceed rent charge total (% cents)',
      v_charge_total, v_charge.total_cents;
  end if;

  return new;
end;
$$;

create trigger payment_allocations_check
  before insert or update on public.payment_allocations
  for each row execute function public.check_payment_allocation();

-- A payment amount cannot go below what is already allocated
create function public.check_payment_amount()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_allocated bigint;
begin
  select coalesce(sum(amount_cents), 0) into v_allocated
  from public.payment_allocations
  where payment_id = new.id;

  if new.amount_cents < v_allocated then
    raise exception 'Payment amount (% cents) is lower than allocated amount (% cents)',
      new.amount_cents, v_allocated;
  end if;

  return new;
end;
$$;

create trigger payments_check_amount
  before update of amount_cents on public.payments
  for each row execute function public.check_payment_amount();

-- A rent charge total cannot go below what is already paid on it
create function public.check_rent_charge_amount()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_allocated bigint;
begin
  select coalesce(sum(amount_cents), 0) into v_allocated
  from public.payment_allocations
  where rent_charge_id = new.id;

  if new.rent_cents + new.charges_cents < v_allocated then
    raise exception 'Rent charge total (% cents) is lower than paid amount (% cents)',
      new.rent_cents + new.charges_cents, v_allocated;
  end if;

  return new;
end;
$$;

create trigger rent_charges_check_amount
  before update of rent_cents, charges_cents on public.rent_charges
  for each row execute function public.check_rent_charge_amount();

-- ---------------------------------------------------------------------------
-- Rent charge balances: paid amount and status of each charge (read-only view)
-- security_invoker: the caller's RLS applies, not the view owner's.
-- ---------------------------------------------------------------------------

create view public.rent_charge_balances
with (security_invoker = true)
as
select
  rc.id as rent_charge_id,
  rc.organization_id,
  rc.lease_id,
  rc.due_date,
  rc.total_cents,
  coalesce(sum(pa.amount_cents), 0)::integer as paid_cents,
  (rc.total_cents - coalesce(sum(pa.amount_cents), 0))::integer as balance_cents,
  case
    when rc.cancelled_at is not null then 'cancelled'
    when coalesce(sum(pa.amount_cents), 0) >= rc.total_cents then 'paid'
    when coalesce(sum(pa.amount_cents), 0) > 0 then 'partially_paid'
    else 'unpaid'
  end as status
from public.rent_charges rc
left join public.payment_allocations pa on pa.rent_charge_id = rc.id
group by rc.id;

comment on view public.rent_charge_balances is
  'Paid amount, remaining balance and status (unpaid, partially_paid, paid, cancelled) per rent charge.';

-- ---------------------------------------------------------------------------
-- Expenses: money spent by the organization (optionally on a property / unit)
-- ---------------------------------------------------------------------------

-- Lets expenses check that a unit belongs to the given property
alter table public.units add constraint units_id_property_id_key unique (id, property_id);

create table public.expenses (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations (id) on delete cascade,
  property_id uuid,
  unit_id uuid,
  category public.expense_category not null,
  label text not null check (length(trim(label)) > 0),
  amount_cents integer not null check (amount_cents > 0),
  spent_on date not null,
  supplier text,
  -- Recoverable from tenants as service charges ("charges récupérables")
  is_recoverable boolean not null default false,
  notes text,
  recorded_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (property_id, organization_id)
    references public.properties (id, organization_id) on delete restrict,
  foreign key (unit_id, organization_id)
    references public.units (id, organization_id) on delete restrict,
  foreign key (unit_id, property_id)
    references public.units (id, property_id) on delete restrict,
  -- A unit-level expense must also name its property
  check (unit_id is null or property_id is not null)
);

comment on table public.expenses is 'Money spent by the organization, optionally on a property or unit. Amounts in cents.';
comment on column public.expenses.is_recoverable is 'True if the expense can be recovered from tenants as service charges.';

create index expenses_organization_id_idx on public.expenses (organization_id);
create index expenses_property_id_idx on public.expenses (property_id);
create index expenses_unit_id_idx on public.expenses (unit_id);
create index expenses_spent_on_idx on public.expenses (spent_on);
create index expenses_recorded_by_idx on public.expenses (recorded_by);

create trigger expenses_set_updated_at
  before update on public.expenses
  for each row execute function public.set_updated_at();

alter table public.expenses enable row level security;
