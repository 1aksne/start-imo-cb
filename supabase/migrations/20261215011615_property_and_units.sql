-- Domain 2: property (buildings and rentable units)

-- ---------------------------------------------------------------------------
-- Enums
-- ---------------------------------------------------------------------------

create type public.unit_type as enum (
  'apartment',
  'house',
  'commercial',
  'parking',
  'storage',
  'other'
);

-- ---------------------------------------------------------------------------
-- Properties: a building or a site owned by the organization
-- ---------------------------------------------------------------------------

create table public.properties (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations (id) on delete cascade,
  name text not null check (length(trim(name)) > 0),
  address_line1 text not null check (length(trim(address_line1)) > 0),
  address_line2 text,
  postal_code text not null check (postal_code ~ '^[0-9A-Za-z -]{2,10}$'),
  city text not null check (length(trim(city)) > 0),
  country char(2) not null default 'FR' check (country ~ '^[A-Z]{2}$'),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- Lets child tables reference (id, organization_id) to stay in the same organization
  unique (id, organization_id)
);

comment on table public.properties is 'Building or site owned by an organization.';
comment on column public.properties.country is 'ISO 3166-1 alpha-2 country code.';

create index properties_organization_id_idx on public.properties (organization_id);

create trigger properties_set_updated_at
  before update on public.properties
  for each row execute function public.set_updated_at();

alter table public.properties enable row level security;

-- ---------------------------------------------------------------------------
-- Units: a rentable unit inside a property (apartment, parking, ...)
-- ---------------------------------------------------------------------------

create table public.units (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null,
  property_id uuid not null,
  label text not null check (length(trim(label)) > 0),
  type public.unit_type not null,
  floor smallint,
  surface_m2 numeric(7, 2) check (surface_m2 > 0),
  rooms smallint check (rooms >= 0),
  description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- A unit always belongs to the same organization as its property
  foreign key (property_id, organization_id)
    references public.properties (id, organization_id) on delete cascade,
  unique (property_id, label),
  unique (id, organization_id)
);

comment on table public.units is 'Rentable unit (apartment, parking, shop...) inside a property.';
comment on column public.units.label is 'Human label, unique within the property (e.g. "Apt 3B").';
comment on column public.units.surface_m2 is 'Living area in square meters.';

create index units_organization_id_idx on public.units (organization_id);

create trigger units_set_updated_at
  before update on public.units
  for each row execute function public.set_updated_at();

alter table public.units enable row level security;
