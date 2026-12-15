-- Row Level Security policies
--
-- Roles (per organization, from public.memberships):
--   admin  : the SCI manager. Full access to the data of her organization.
--   tenant : sees only what concerns his own leases (current and past, never
--            drafts), can open conversations, post messages, report
--            maintenance requests, edit his profile and read his notifications.
--
-- Anonymous users get nothing: every policy targets the `authenticated` role.
-- The service role (server-side secret key) bypasses RLS; use it only for
-- trusted server tasks (invitations, imports, scheduled jobs).
--
-- Helper functions live in the `private` schema, which is not exposed by the
-- API. They are `security definer` so policies can read memberships and
-- leases without recursive RLS checks.

-- ---------------------------------------------------------------------------
-- Helper functions
-- ---------------------------------------------------------------------------

create schema if not exists private;
grant usage on schema private to authenticated;

-- Is the current user a member (any role) of the organization?
create function private.is_org_member(p_organization_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.memberships
    where organization_id = p_organization_id
      and user_id = (select auth.uid())
  );
$$;

-- Is the current user an admin of the organization?
create function private.is_org_admin(p_organization_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.memberships
    where organization_id = p_organization_id
      and user_id = (select auth.uid())
      and role = 'admin'
  );
$$;

-- Leases (non-draft) on which the current user is a tenant
create function private.my_lease_ids()
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select lt.lease_id
  from public.lease_tenants lt
  join public.tenant_profiles tp on tp.id = lt.tenant_profile_id
  join public.leases l on l.id = lt.lease_id
  where tp.user_id = (select auth.uid())
    and l.status <> 'draft';
$$;

-- Units rented (now or in the past) by the current user
create function private.my_unit_ids()
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select l.unit_id
  from public.leases l
  where l.id in (select private.my_lease_ids());
$$;

-- Tenant profiles of the current user and of his co-tenants
create function private.my_visible_tenant_profile_ids()
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select tp.id from public.tenant_profiles tp where tp.user_id = (select auth.uid())
  union
  select lt.tenant_profile_id
  from public.lease_tenants lt
  where lt.lease_id in (select private.my_lease_ids());
$$;

-- Is the current user a participant of the conversation?
create function private.is_conversation_participant(p_conversation_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.conversation_participants
    where conversation_id = p_conversation_id
      and user_id = (select auth.uid())
  );
$$;

-- Can the current user see this profile? Yes for: himself, members of an
-- organization he administers, admins of his organizations, and people he
-- shares a conversation with.
create function private.can_see_profile(p_profile_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    p_profile_id = (select auth.uid())
    or exists (
      select 1
      from public.memberships target
      join public.memberships me on me.organization_id = target.organization_id
      where target.user_id = p_profile_id
        and me.user_id = (select auth.uid())
        and (me.role = 'admin' or target.role = 'admin')
    )
    or exists (
      select 1
      from public.conversation_participants target
      join public.conversation_participants me on me.conversation_id = target.conversation_id
      where target.user_id = p_profile_id
        and me.user_id = (select auth.uid())
    );
$$;

revoke all on all functions in schema private from public;
grant execute on all functions in schema private to authenticated;

-- ---------------------------------------------------------------------------
-- Column-level privileges: what users may update on tables they share with
-- the system. RLS decides which rows; these grants decide which columns.
-- ---------------------------------------------------------------------------

revoke update on public.profiles from authenticated;
grant update (full_name, phone) on public.profiles to authenticated;

revoke update on public.notifications from authenticated;
grant update (read_at) on public.notifications to authenticated;

revoke update on public.conversation_participants from authenticated;
grant update (last_read_at) on public.conversation_participants to authenticated;

-- Messages cannot be edited or deleted from the app for now
revoke update, delete on public.messages from authenticated;

-- Audit logs are written by the server only, never changed
revoke insert, update, delete on public.audit_logs from authenticated;

-- ---------------------------------------------------------------------------
-- Identity
-- ---------------------------------------------------------------------------

create policy "members can read their organizations"
  on public.organizations for select to authenticated
  using (private.is_org_member(id));

create policy "admins can update their organization"
  on public.organizations for update to authenticated
  using (private.is_org_admin(id))
  with check (private.is_org_admin(id));

create policy "users can read visible profiles"
  on public.profiles for select to authenticated
  using (private.can_see_profile(id));

create policy "users can update their own profile"
  on public.profiles for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

create policy "users can read their memberships, admins all of the organization"
  on public.memberships for select to authenticated
  using (user_id = (select auth.uid()) or private.is_org_admin(organization_id));

-- Admins manage the members of their organization, but never their own
-- membership (prevents an admin from locking herself out by mistake).
create policy "admins can add members"
  on public.memberships for insert to authenticated
  with check (private.is_org_admin(organization_id) and user_id <> (select auth.uid()));

create policy "admins can change members"
  on public.memberships for update to authenticated
  using (private.is_org_admin(organization_id) and user_id <> (select auth.uid()))
  with check (private.is_org_admin(organization_id) and user_id <> (select auth.uid()));

create policy "admins can remove members"
  on public.memberships for delete to authenticated
  using (private.is_org_admin(organization_id) and user_id <> (select auth.uid()));

-- ---------------------------------------------------------------------------
-- Property
-- ---------------------------------------------------------------------------

create policy "admins manage properties"
  on public.properties for all to authenticated
  using (private.is_org_admin(organization_id))
  with check (private.is_org_admin(organization_id));

create policy "tenants can read the properties they rent in"
  on public.properties for select to authenticated
  using (
    id in (select u.property_id from public.units u where u.id in (select private.my_unit_ids()))
  );

create policy "admins manage units"
  on public.units for all to authenticated
  using (private.is_org_admin(organization_id))
  with check (private.is_org_admin(organization_id));

create policy "tenants can read the units they rent"
  on public.units for select to authenticated
  using (id in (select private.my_unit_ids()));

-- ---------------------------------------------------------------------------
-- Leasing
-- ---------------------------------------------------------------------------

create policy "admins manage tenant profiles"
  on public.tenant_profiles for all to authenticated
  using (private.is_org_admin(organization_id))
  with check (private.is_org_admin(organization_id));

create policy "tenants can read their profile and their co-tenants"
  on public.tenant_profiles for select to authenticated
  using (id in (select private.my_visible_tenant_profile_ids()));

create policy "admins manage leases"
  on public.leases for all to authenticated
  using (private.is_org_admin(organization_id))
  with check (private.is_org_admin(organization_id));

create policy "tenants can read their leases"
  on public.leases for select to authenticated
  using (id in (select private.my_lease_ids()));

create policy "admins manage lease tenants"
  on public.lease_tenants for all to authenticated
  using (private.is_org_admin(organization_id))
  with check (private.is_org_admin(organization_id));

create policy "tenants can read the tenants of their leases"
  on public.lease_tenants for select to authenticated
  using (lease_id in (select private.my_lease_ids()));

-- ---------------------------------------------------------------------------
-- Finances
-- ---------------------------------------------------------------------------

create policy "admins manage rent charges"
  on public.rent_charges for all to authenticated
  using (private.is_org_admin(organization_id))
  with check (private.is_org_admin(organization_id));

create policy "tenants can read the rent charges of their leases"
  on public.rent_charges for select to authenticated
  using (lease_id in (select private.my_lease_ids()));

create policy "admins manage payments"
  on public.payments for all to authenticated
  using (private.is_org_admin(organization_id))
  with check (private.is_org_admin(organization_id));

create policy "tenants can read the payments of their leases"
  on public.payments for select to authenticated
  using (lease_id in (select private.my_lease_ids()));

create policy "admins manage payment allocations"
  on public.payment_allocations for all to authenticated
  using (private.is_org_admin(organization_id))
  with check (private.is_org_admin(organization_id));

create policy "tenants can read the allocations of their payments"
  on public.payment_allocations for select to authenticated
  using (
    payment_id in (
      select p.id from public.payments p where p.lease_id in (select private.my_lease_ids())
    )
  );

create policy "admins manage expenses"
  on public.expenses for all to authenticated
  using (private.is_org_admin(organization_id))
  with check (private.is_org_admin(organization_id));

-- ---------------------------------------------------------------------------
-- Exchanges
-- ---------------------------------------------------------------------------

-- Conversations: the creator and every admin of the organization become
-- participants automatically.
create function private.add_conversation_participants()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.conversation_participants (conversation_id, user_id, organization_id)
  select new.id, m.user_id, new.organization_id
  from public.memberships m
  where m.organization_id = new.organization_id
    and (m.role = 'admin' or m.user_id = new.created_by)
  on conflict do nothing;
  return new;
end;
$$;

create trigger conversations_add_participants
  after insert on public.conversations
  for each row execute function private.add_conversation_participants();

create policy "admins manage conversations"
  on public.conversations for all to authenticated
  using (private.is_org_admin(organization_id))
  with check (private.is_org_admin(organization_id));

create policy "participants can read their conversations"
  on public.conversations for select to authenticated
  using (
    private.is_conversation_participant(id)
    or created_by = (select auth.uid())
  );

create policy "tenants can open a conversation"
  on public.conversations for insert to authenticated
  with check (
    private.is_org_member(organization_id)
    and created_by = (select auth.uid())
    and (lease_id is null or lease_id in (select private.my_lease_ids()))
  );

create policy "admins manage participants"
  on public.conversation_participants for all to authenticated
  using (private.is_org_admin(organization_id))
  with check (private.is_org_admin(organization_id));

create policy "participants can read the participants of their conversations"
  on public.conversation_participants for select to authenticated
  using (private.is_conversation_participant(conversation_id));

create policy "participants can mark their conversation as read"
  on public.conversation_participants for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "participants can read messages"
  on public.messages for select to authenticated
  using (private.is_conversation_participant(conversation_id));

create policy "participants can post messages"
  on public.messages for insert to authenticated
  with check (
    sender_id = (select auth.uid())
    and private.is_conversation_participant(conversation_id)
  );

create policy "admins manage maintenance requests"
  on public.maintenance_requests for all to authenticated
  using (private.is_org_admin(organization_id))
  with check (private.is_org_admin(organization_id));

create policy "tenants can read requests on their leases"
  on public.maintenance_requests for select to authenticated
  using (
    reported_by = (select auth.uid())
    or lease_id in (select private.my_lease_ids())
  );

-- A tenant reports a new request on one of his current leases; status,
-- resolution and linked conversation are set by the admin.
create policy "tenants can report a request"
  on public.maintenance_requests for insert to authenticated
  with check (
    reported_by = (select auth.uid())
    and status = 'open'
    and resolved_at is null
    and conversation_id is null
    and exists (
      select 1 from public.leases l
      where l.id = lease_id
        and l.unit_id = maintenance_requests.unit_id
        and l.status = 'active'
        and l.id in (select private.my_lease_ids())
    )
  );

create policy "admins manage documents"
  on public.documents for all to authenticated
  using (private.is_org_admin(organization_id))
  with check (private.is_org_admin(organization_id));

create policy "tenants can read documents shared with them"
  on public.documents for select to authenticated
  using (
    visible_to_tenant
    and (
      lease_id in (select private.my_lease_ids())
      or tenant_profile_id in (
        select tp.id from public.tenant_profiles tp where tp.user_id = (select auth.uid())
      )
      or maintenance_request_id in (
        select mr.id from public.maintenance_requests mr
        where mr.reported_by = (select auth.uid())
          or mr.lease_id in (select private.my_lease_ids())
      )
    )
  );

create policy "users can read their notifications"
  on public.notifications for select to authenticated
  using (user_id = (select auth.uid()));

create policy "users can mark their notifications as read"
  on public.notifications for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "admins can read the audit log"
  on public.audit_logs for select to authenticated
  using (private.is_org_admin(organization_id));

-- ---------------------------------------------------------------------------
-- Notes columns are visible to anyone who can read the row
-- ---------------------------------------------------------------------------

comment on column public.tenant_profiles.notes is 'Visible to the tenant himself (GDPR right of access): no confidential remarks.';
comment on column public.leases.notes is 'Visible to the tenants of the lease: no confidential remarks.';
comment on column public.properties.notes is 'Visible to tenants of the property: no confidential remarks.';
comment on column public.payments.notes is 'Visible to the tenants of the lease: no confidential remarks.';
