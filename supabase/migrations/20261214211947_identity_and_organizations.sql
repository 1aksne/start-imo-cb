-- =====================================================================
-- Domain 1 — Identity & organizations
--
-- organizations : a client of the platform (e.g. SCI START IMMO CB)
-- profiles      : application data for each authenticated user (1:1 with auth.users)
-- memberships   : which user belongs to which organization, with which role
--
-- RLS is enabled on every table with NO policy: everything is denied through
-- the API until the "Roles, permissions & RLS" ticket adds explicit policies.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Shared helper: keep updated_at in sync on every UPDATE
-- ---------------------------------------------------------------------
create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ---------------------------------------------------------------------
-- Roles inside an organization
--   admin  : property manager (la gérante), full access to the organization
--   tenant : tenant, access limited to their own lease, documents, messages
-- ---------------------------------------------------------------------
create type public.member_role as enum ('admin', 'tenant');

-- ---------------------------------------------------------------------
-- organizations
-- ---------------------------------------------------------------------
create table public.organizations (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (length(trim(name)) > 0),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

comment on table public.organizations is
  'A client of the platform (multi-tenant root). Every business row references one.';

create trigger organizations_set_updated_at
  before update on public.organizations
  for each row execute function public.set_updated_at();

alter table public.organizations enable row level security;

-- ---------------------------------------------------------------------
-- profiles (1:1 with auth.users)
-- No organization_id here: one user may belong to several organizations
-- (through memberships).
-- ---------------------------------------------------------------------
create table public.profiles (
  id          uuid primary key references auth.users (id) on delete cascade,
  full_name   text,
  phone       text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

comment on table public.profiles is
  'Application profile of an authenticated user (same id as auth.users).';

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

alter table public.profiles enable row level security;

-- Create the profile automatically when a user signs up / is invited.
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, new.raw_user_meta_data ->> 'full_name');
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------
-- memberships
-- ---------------------------------------------------------------------
create table public.memberships (
  id               uuid primary key default gen_random_uuid(),
  organization_id  uuid not null references public.organizations (id) on delete cascade,
  user_id          uuid not null references public.profiles (id) on delete cascade,
  role             public.member_role not null,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  unique (organization_id, user_id)
);

comment on table public.memberships is
  'Links a user to an organization with a role. One membership per user per organization.';

create index memberships_user_id_idx on public.memberships (user_id);

create trigger memberships_set_updated_at
  before update on public.memberships
  for each row execute function public.set_updated_at();

alter table public.memberships enable row level security;
