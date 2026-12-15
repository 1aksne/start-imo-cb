-- Admins must use two-factor authentication.
--
-- An admin signed in with a password only has an `aal1` session. Admin rights
-- (every "admins ..." policy) now require an `aal2` session, obtained after
-- entering a TOTP code. With aal1, an admin can still read her own profile and
-- memberships: the app uses them to send her to the 2FA enrollment or
-- verification page.

create or replace function private.is_org_admin(p_organization_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    coalesce((select auth.jwt() ->> 'aal'), '') = 'aal2'
    and exists (
      select 1 from public.memberships
      where organization_id = p_organization_id
        and user_id = (select auth.uid())
        and role = 'admin'
    );
$$;

comment on function private.is_org_admin(uuid) is
  'True if the current user is an admin of the organization AND signed in with 2FA (aal2).';

-- Same rule for profiles: an admin sees her members' profiles only with aal2
create or replace function private.can_see_profile(p_profile_id uuid)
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
        and (
          (me.role = 'admin' and coalesce((select auth.jwt() ->> 'aal'), '') = 'aal2')
          or target.role = 'admin'
        )
    )
    or exists (
      select 1
      from public.conversation_participants target
      join public.conversation_participants me on me.conversation_id = target.conversation_id
      where target.user_id = p_profile_id
        and me.user_id = (select auth.uid())
    );
$$;

-- ---------------------------------------------------------------------------
-- Global guard: an admin account without 2FA reaches nothing else
-- ---------------------------------------------------------------------------

-- True if the session satisfies the 2FA rule: aal2, or the user is admin nowhere.
create function private.is_mfa_satisfied()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    coalesce((select auth.jwt() ->> 'aal'), '') = 'aal2'
    or not exists (
      select 1 from public.memberships
      where user_id = (select auth.uid())
        and role = 'admin'
    );
$$;

revoke all on function private.is_mfa_satisfied() from public;
grant execute on function private.is_mfa_satisfied() to authenticated;

-- Restrictive policies are combined with AND on top of the existing ones.
do $$
declare
  t text;
begin
  foreach t in array array[
    'organizations', 'properties', 'units', 'tenant_profiles', 'leases', 'lease_tenants',
    'rent_charges', 'payments', 'payment_allocations', 'expenses', 'conversations',
    'conversation_participants', 'messages', 'maintenance_requests', 'documents',
    'notifications', 'audit_logs'
  ]
  loop
    execute format(
      'create policy "admins need 2FA" on public.%I as restrictive for all to authenticated
         using (private.is_mfa_satisfied()) with check (private.is_mfa_satisfied())',
      t
    );
  end loop;
end;
$$;

-- Own profile and own memberships stay readable, so the app can route the
-- admin to the 2FA page.
create policy "admins need 2FA" on public.profiles as restrictive for all to authenticated
  using (id = (select auth.uid()) or private.is_mfa_satisfied())
  with check (id = (select auth.uid()) or private.is_mfa_satisfied());

create policy "admins need 2FA" on public.memberships as restrictive for all to authenticated
  using (user_id = (select auth.uid()) or private.is_mfa_satisfied())
  with check (private.is_mfa_satisfied());
