-- Domain 3: leasing (tenants, leases and the tenants on each lease)

-- Needed to prevent overlapping leases on the same unit (exclusion constraint)
create extension if not exists btree_gist with schema extensions;

-- ---------------------------------------------------------------------------
-- Enums
-- ---------------------------------------------------------------------------

create type public.lease_type as enum (
  'unfurnished',
  'furnished',
  'commercial',
  'parking',
  'other'
);

create type public.lease_status as enum (
  'draft',
  'active',
  'ended'
);

-- ---------------------------------------------------------------------------
-- Tenant profiles: a tenant known by the organization, with or without an account
-- ---------------------------------------------------------------------------

create table public.tenant_profiles (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations (id) on delete cascade,
  -- Filled once the tenant has accepted an invitation and has an account
  user_id uuid references public.profiles (id) on delete set null,
  first_name text not null check (length(trim(first_name)) > 0),
  last_name text not null check (length(trim(last_name)) > 0),
  email text check (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  phone text,
  birth_date date,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (organization_id, user_id),
  unique (id, organization_id)
);

comment on table public.tenant_profiles is 'Tenant of an organization; linked to a user account once invited.';
comment on column public.tenant_profiles.user_id is 'Account of the tenant, null until the invitation is accepted.';

create index tenant_profiles_user_id_idx on public.tenant_profiles (user_id);

create trigger tenant_profiles_set_updated_at
  before update on public.tenant_profiles
  for each row execute function public.set_updated_at();

alter table public.tenant_profiles enable row level security;

-- ---------------------------------------------------------------------------
-- Leases: rental contract of a unit. Amounts are integer cents.
-- ---------------------------------------------------------------------------

create table public.leases (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null,
  unit_id uuid not null,
  type public.lease_type not null,
  status public.lease_status not null default 'draft',
  start_date date not null,
  end_date date,
  rent_cents integer not null check (rent_cents >= 0),
  charges_cents integer not null default 0 check (charges_cents >= 0),
  deposit_cents integer not null default 0 check (deposit_cents >= 0),
  -- Day of the month the rent is due (capped at 28 to exist every month)
  payment_day smallint not null default 1 check (payment_day between 1 and 28),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- A unit with leases cannot be deleted (history must be kept)
  foreign key (unit_id, organization_id)
    references public.units (id, organization_id) on delete restrict,
  check (end_date is null or end_date >= start_date),
  check (status <> 'ended' or end_date is not null),
  -- Two non-draft leases of the same unit cannot overlap in time
  constraint leases_no_overlap exclude using gist (
    unit_id with =,
    daterange(start_date, end_date, '[]') with &&
  ) where (status <> 'draft'),
  unique (id, organization_id)
);

comment on table public.leases is 'Rental contract of a unit. Amounts in integer cents (EUR).';
comment on column public.leases.rent_cents is 'Monthly rent excluding charges, in cents.';
comment on column public.leases.charges_cents is 'Monthly charges provision, in cents.';
comment on column public.leases.deposit_cents is 'Security deposit, in cents.';
comment on column public.leases.end_date is 'Null for an open-ended lease; required once ended.';

create index leases_organization_id_idx on public.leases (organization_id);
create index leases_unit_id_idx on public.leases (unit_id);

create trigger leases_set_updated_at
  before update on public.leases
  for each row execute function public.set_updated_at();

alter table public.leases enable row level security;

-- ---------------------------------------------------------------------------
-- Lease tenants: the tenants signing a lease (several per lease allowed)
-- ---------------------------------------------------------------------------

create table public.lease_tenants (
  lease_id uuid not null,
  tenant_profile_id uuid not null,
  organization_id uuid not null,
  -- Main contact for the lease (receipts, notifications)
  is_primary boolean not null default false,
  created_at timestamptz not null default now(),
  primary key (lease_id, tenant_profile_id),
  foreign key (lease_id, organization_id)
    references public.leases (id, organization_id) on delete cascade,
  -- A tenant on a lease cannot be deleted (history must be kept)
  foreign key (tenant_profile_id, organization_id)
    references public.tenant_profiles (id, organization_id) on delete restrict
);

comment on table public.lease_tenants is 'Tenants on a lease; at most one primary contact per lease.';

create unique index lease_tenants_one_primary_idx
  on public.lease_tenants (lease_id) where is_primary;
create index lease_tenants_tenant_profile_id_idx on public.lease_tenants (tenant_profile_id);

alter table public.lease_tenants enable row level security;
