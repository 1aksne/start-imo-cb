-- Domain 5: exchanges (messaging, maintenance requests, documents,
-- notifications, audit log)

-- ---------------------------------------------------------------------------
-- Enums
-- ---------------------------------------------------------------------------

create type public.maintenance_status as enum (
  'open',
  'in_progress',
  'resolved',
  'cancelled'
);

create type public.maintenance_priority as enum (
  'low',
  'normal',
  'urgent'
);

create type public.document_type as enum (
  'lease',
  'rent_receipt',
  'rent_notice',
  'inventory',
  'insurance',
  'identity',
  'invoice',
  'other'
);

-- ---------------------------------------------------------------------------
-- Conversations: a message thread between members of an organization
-- ---------------------------------------------------------------------------

create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations (id) on delete cascade,
  subject text not null check (length(trim(subject)) > 0),
  -- Optional context: the lease the conversation is about
  lease_id uuid,
  created_by uuid references public.profiles (id) on delete set null,
  -- Updated by a trigger on messages, to sort conversations
  last_message_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (lease_id, organization_id)
    references public.leases (id, organization_id) on delete set null (lease_id),
  unique (id, organization_id)
);

comment on table public.conversations is 'Message thread between members of an organization.';

create index conversations_organization_id_idx
  on public.conversations (organization_id, last_message_at desc);
create index conversations_lease_id_idx on public.conversations (lease_id);
create index conversations_created_by_idx on public.conversations (created_by);

create trigger conversations_set_updated_at
  before update on public.conversations
  for each row execute function public.set_updated_at();

alter table public.conversations enable row level security;

-- ---------------------------------------------------------------------------
-- Conversation participants: only members of the organization can take part
-- ---------------------------------------------------------------------------

create table public.conversation_participants (
  conversation_id uuid not null,
  user_id uuid not null,
  organization_id uuid not null,
  -- Messages after this date are unread for the participant
  last_read_at timestamptz,
  joined_at timestamptz not null default now(),
  primary key (conversation_id, user_id),
  foreign key (conversation_id, organization_id)
    references public.conversations (id, organization_id) on delete cascade,
  -- The participant must be a member of the organization
  foreign key (organization_id, user_id)
    references public.memberships (organization_id, user_id) on delete cascade
);

comment on table public.conversation_participants is 'Members taking part in a conversation.';

create index conversation_participants_user_id_idx
  on public.conversation_participants (organization_id, user_id);

alter table public.conversation_participants enable row level security;

-- ---------------------------------------------------------------------------
-- Messages
-- ---------------------------------------------------------------------------

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null,
  conversation_id uuid not null,
  sender_id uuid references public.profiles (id) on delete set null,
  body text not null check (length(trim(body)) > 0 and length(body) <= 10000),
  created_at timestamptz not null default now(),
  edited_at timestamptz,
  foreign key (conversation_id, organization_id)
    references public.conversations (id, organization_id) on delete cascade
);

comment on table public.messages is 'Message posted in a conversation.';
comment on column public.messages.sender_id is 'Author; null if the account was deleted.';

create index messages_conversation_id_idx on public.messages (conversation_id, created_at);
create index messages_sender_id_idx on public.messages (sender_id);

alter table public.messages enable row level security;

-- Keeps conversations.last_message_at up to date.
-- security definer: senders will not have the right to update conversations.
create function public.touch_conversation_last_message()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.conversations
  set last_message_at = new.created_at
  where id = new.conversation_id
    and (last_message_at is null or last_message_at < new.created_at);
  return new;
end;
$$;

create trigger messages_touch_conversation
  after insert on public.messages
  for each row execute function public.touch_conversation_last_message();

-- ---------------------------------------------------------------------------
-- Maintenance requests: an issue reported on a unit (leak, broken heater...)
-- ---------------------------------------------------------------------------

create table public.maintenance_requests (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null,
  unit_id uuid not null,
  lease_id uuid,
  reported_by uuid references public.profiles (id) on delete set null,
  title text not null check (length(trim(title)) > 0),
  description text,
  status public.maintenance_status not null default 'open',
  priority public.maintenance_priority not null default 'normal',
  -- Optional discussion thread about the request
  conversation_id uuid,
  resolved_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (unit_id, organization_id)
    references public.units (id, organization_id) on delete restrict,
  foreign key (lease_id, organization_id)
    references public.leases (id, organization_id) on delete set null (lease_id),
  foreign key (conversation_id, organization_id)
    references public.conversations (id, organization_id) on delete set null (conversation_id),
  check (status <> 'resolved' or resolved_at is not null),
  unique (id, organization_id)
);

comment on table public.maintenance_requests is 'Issue reported on a unit, followed until resolved.';

create index maintenance_requests_organization_id_idx
  on public.maintenance_requests (organization_id, status);
create index maintenance_requests_unit_id_idx on public.maintenance_requests (unit_id);
create index maintenance_requests_lease_id_idx on public.maintenance_requests (lease_id);
create index maintenance_requests_conversation_id_idx on public.maintenance_requests (conversation_id);
create index maintenance_requests_reported_by_idx on public.maintenance_requests (reported_by);

create trigger maintenance_requests_set_updated_at
  before update on public.maintenance_requests
  for each row execute function public.set_updated_at();

alter table public.maintenance_requests enable row level security;

-- ---------------------------------------------------------------------------
-- Documents: metadata of files stored in Supabase Storage
-- ---------------------------------------------------------------------------

create table public.documents (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations (id) on delete cascade,
  type public.document_type not null,
  title text not null check (length(trim(title)) > 0),
  -- Object path in the Storage bucket
  storage_path text not null unique check (length(trim(storage_path)) > 0),
  file_name text not null check (length(trim(file_name)) > 0),
  mime_type text not null,
  size_bytes bigint not null check (size_bytes > 0),
  -- Optional links to what the document is about
  property_id uuid,
  unit_id uuid,
  lease_id uuid,
  tenant_profile_id uuid,
  maintenance_request_id uuid,
  -- Whether the tenants of the linked lease can see it
  visible_to_tenant boolean not null default false,
  uploaded_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (property_id, organization_id)
    references public.properties (id, organization_id) on delete restrict,
  foreign key (unit_id, organization_id)
    references public.units (id, organization_id) on delete restrict,
  foreign key (lease_id, organization_id)
    references public.leases (id, organization_id) on delete restrict,
  foreign key (tenant_profile_id, organization_id)
    references public.tenant_profiles (id, organization_id) on delete restrict,
  foreign key (maintenance_request_id, organization_id)
    references public.maintenance_requests (id, organization_id) on delete cascade
);

comment on table public.documents is 'File stored in Supabase Storage, optionally linked to a property, unit, lease, tenant or request.';
comment on column public.documents.storage_path is 'Object path inside the Storage bucket.';

create index documents_organization_id_idx on public.documents (organization_id, type);
create index documents_property_id_idx on public.documents (property_id);
create index documents_unit_id_idx on public.documents (unit_id);
create index documents_lease_id_idx on public.documents (lease_id);
create index documents_tenant_profile_id_idx on public.documents (tenant_profile_id);
create index documents_maintenance_request_id_idx on public.documents (maintenance_request_id);
create index documents_uploaded_by_idx on public.documents (uploaded_by);

create trigger documents_set_updated_at
  before update on public.documents
  for each row execute function public.set_updated_at();

alter table public.documents enable row level security;

-- ---------------------------------------------------------------------------
-- Notifications: in-app notifications sent to a member (and optionally by email)
-- ---------------------------------------------------------------------------

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null,
  user_id uuid not null,
  -- Event key, e.g. 'rent_charge.created' or 'message.received'
  type text not null check (type ~ '^[a-z_]+(\.[a-z_]+)+$'),
  title text not null check (length(trim(title)) > 0),
  body text,
  -- Relative app URL to open, e.g. '/leases/<id>'
  link text check (link is null or link like '/%'),
  read_at timestamptz,
  emailed_at timestamptz,
  created_at timestamptz not null default now(),
  -- The recipient must be a member of the organization
  foreign key (organization_id, user_id)
    references public.memberships (organization_id, user_id) on delete cascade
);

comment on table public.notifications is 'In-app notification for a member; read_at null means unread.';

create index notifications_user_id_idx on public.notifications (user_id, created_at desc);
create index notifications_unread_idx on public.notifications (user_id) where read_at is null;
create index notifications_membership_idx on public.notifications (organization_id, user_id);

alter table public.notifications enable row level security;

-- ---------------------------------------------------------------------------
-- Audit logs: append-only history of sensitive actions
-- ---------------------------------------------------------------------------

create table public.audit_logs (
  id bigint generated always as identity primary key,
  organization_id uuid not null references public.organizations (id) on delete restrict,
  -- No foreign key: the history must survive the deletion of the account
  actor_id uuid,
  -- e.g. 'insert', 'update', 'delete', 'login', 'lease.ended'
  action text not null check (length(trim(action)) > 0),
  entity_type text not null check (length(trim(entity_type)) > 0),
  entity_id uuid,
  -- Before / after values for updates, or any useful context
  changes jsonb,
  metadata jsonb,
  created_at timestamptz not null default now()
);

comment on table public.audit_logs is 'Append-only history of sensitive actions. Rows cannot be updated or deleted.';
comment on column public.audit_logs.actor_id is 'User who did the action (auth.users id); null for system actions.';

create index audit_logs_organization_id_idx on public.audit_logs (organization_id, created_at desc);
create index audit_logs_entity_idx on public.audit_logs (entity_type, entity_id);
create index audit_logs_actor_id_idx on public.audit_logs (actor_id);

alter table public.audit_logs enable row level security;

create function public.prevent_audit_log_change()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception 'audit_logs is append-only';
end;
$$;

create trigger audit_logs_append_only
  before update or delete on public.audit_logs
  for each row execute function public.prevent_audit_log_change();

create trigger audit_logs_no_truncate
  before truncate on public.audit_logs
  for each statement execute function public.prevent_audit_log_change();
