-- Row Level Security tests: data isolation between organizations and roles.
-- Run with `npm run test:db`. Everything runs in a transaction rolled back at the end.
--
-- Cast:
--   SCI A : admin_a, tenant_a1 (current lease L1 shared with a co-tenant,
--           past lease L0, draft lease L3), tenant_a2 (lease L2)
--   SCI B : admin_b, tenant_b (lease LB)

begin;

create extension if not exists pgtap with schema extensions;

select plan(85);

-- ---------------------------------------------------------------------------
-- Fixtures (inserted as postgres, RLS bypassed)
-- ---------------------------------------------------------------------------

insert into auth.users (id, email, raw_user_meta_data) values
  ('11111111-0000-4000-8000-000000000001', 'admin_a@rls.test', '{"full_name":"Admin A"}'),
  ('11111111-0000-4000-8000-000000000002', 'tenant_a1@rls.test', '{"full_name":"Tenant A1"}'),
  ('11111111-0000-4000-8000-000000000003', 'tenant_a2@rls.test', '{"full_name":"Tenant A2"}'),
  ('11111111-0000-4000-8000-000000000004', 'admin_b@rls.test', '{"full_name":"Admin B"}'),
  ('11111111-0000-4000-8000-000000000005', 'tenant_b@rls.test', '{"full_name":"Tenant B"}');

insert into public.organizations (id, name) values
  ('22222222-0000-4000-8000-00000000000a', 'SCI A'),
  ('22222222-0000-4000-8000-00000000000b', 'SCI B');

insert into public.memberships (organization_id, user_id, role) values
  ('22222222-0000-4000-8000-00000000000a', '11111111-0000-4000-8000-000000000001', 'admin'),
  ('22222222-0000-4000-8000-00000000000a', '11111111-0000-4000-8000-000000000002', 'tenant'),
  ('22222222-0000-4000-8000-00000000000a', '11111111-0000-4000-8000-000000000003', 'tenant'),
  ('22222222-0000-4000-8000-00000000000b', '11111111-0000-4000-8000-000000000004', 'admin'),
  ('22222222-0000-4000-8000-00000000000b', '11111111-0000-4000-8000-000000000005', 'tenant');

insert into public.properties (id, organization_id, name, address_line1, postal_code, city) values
  ('33333333-0000-4000-8000-00000000000a', '22222222-0000-4000-8000-00000000000a', 'Imm A', '1 rue A', '75001', 'Paris'),
  ('33333333-0000-4000-8000-00000000000b', '22222222-0000-4000-8000-00000000000b', 'Imm B', '1 rue B', '75002', 'Paris');

insert into public.units (id, organization_id, property_id, label, type) values
  ('44444444-0000-4000-8000-0000000000a1', '22222222-0000-4000-8000-00000000000a', '33333333-0000-4000-8000-00000000000a', 'A1', 'apartment'),
  ('44444444-0000-4000-8000-0000000000a2', '22222222-0000-4000-8000-00000000000a', '33333333-0000-4000-8000-00000000000a', 'A2', 'apartment'),
  ('44444444-0000-4000-8000-0000000000a3', '22222222-0000-4000-8000-00000000000a', '33333333-0000-4000-8000-00000000000a', 'A3', 'apartment'),
  ('44444444-0000-4000-8000-0000000000b1', '22222222-0000-4000-8000-00000000000b', '33333333-0000-4000-8000-00000000000b', 'B1', 'apartment');

insert into public.tenant_profiles (id, organization_id, user_id, first_name, last_name) values
  ('55555555-0000-4000-8000-0000000000a1', '22222222-0000-4000-8000-00000000000a', '11111111-0000-4000-8000-000000000002', 'Tenant', 'A1'),
  ('55555555-0000-4000-8000-0000000000ac', '22222222-0000-4000-8000-00000000000a', null, 'CoTenant', 'A1'),
  ('55555555-0000-4000-8000-0000000000a2', '22222222-0000-4000-8000-00000000000a', '11111111-0000-4000-8000-000000000003', 'Tenant', 'A2'),
  ('55555555-0000-4000-8000-0000000000b1', '22222222-0000-4000-8000-00000000000b', '11111111-0000-4000-8000-000000000005', 'Tenant', 'B');

insert into public.leases (id, organization_id, unit_id, type, status, start_date, end_date, rent_cents) values
  -- L0: past lease of tenant_a1 on A2
  ('66666666-0000-4000-8000-000000000000', '22222222-0000-4000-8000-00000000000a', '44444444-0000-4000-8000-0000000000a2', 'unfurnished', 'ended', '2020-01-01', '2021-12-31', 70000),
  -- L1: current lease of tenant_a1 + co-tenant on A1
  ('66666666-0000-4000-8000-000000000001', '22222222-0000-4000-8000-00000000000a', '44444444-0000-4000-8000-0000000000a1', 'unfurnished', 'active', '2022-01-01', null, 80000),
  -- L2: current lease of tenant_a2 on A2
  ('66666666-0000-4000-8000-000000000002', '22222222-0000-4000-8000-00000000000a', '44444444-0000-4000-8000-0000000000a2', 'furnished', 'active', '2022-01-01', null, 90000),
  -- L3: draft lease for tenant_a1 on A3 (must stay hidden from the tenant)
  ('66666666-0000-4000-8000-000000000003', '22222222-0000-4000-8000-00000000000a', '44444444-0000-4000-8000-0000000000a3', 'unfurnished', 'draft', '2030-01-01', null, 100000),
  -- LB: lease of tenant_b in SCI B
  ('66666666-0000-4000-8000-00000000000b', '22222222-0000-4000-8000-00000000000b', '44444444-0000-4000-8000-0000000000b1', 'unfurnished', 'active', '2022-01-01', null, 60000);

insert into public.lease_tenants (lease_id, tenant_profile_id, organization_id, is_primary) values
  ('66666666-0000-4000-8000-000000000000', '55555555-0000-4000-8000-0000000000a1', '22222222-0000-4000-8000-00000000000a', true),
  ('66666666-0000-4000-8000-000000000001', '55555555-0000-4000-8000-0000000000a1', '22222222-0000-4000-8000-00000000000a', true),
  ('66666666-0000-4000-8000-000000000001', '55555555-0000-4000-8000-0000000000ac', '22222222-0000-4000-8000-00000000000a', false),
  ('66666666-0000-4000-8000-000000000002', '55555555-0000-4000-8000-0000000000a2', '22222222-0000-4000-8000-00000000000a', true),
  ('66666666-0000-4000-8000-000000000003', '55555555-0000-4000-8000-0000000000a1', '22222222-0000-4000-8000-00000000000a', true),
  ('66666666-0000-4000-8000-00000000000b', '55555555-0000-4000-8000-0000000000b1', '22222222-0000-4000-8000-00000000000b', true);

insert into public.rent_charges (id, organization_id, lease_id, period_start, period_end, due_date, rent_cents) values
  ('77777777-0000-4000-8000-000000000001', '22222222-0000-4000-8000-00000000000a', '66666666-0000-4000-8000-000000000001', '2026-12-01', '2026-12-31', '2026-12-01', 80000),
  ('77777777-0000-4000-8000-000000000002', '22222222-0000-4000-8000-00000000000a', '66666666-0000-4000-8000-000000000002', '2026-12-01', '2026-12-31', '2026-12-01', 90000),
  ('77777777-0000-4000-8000-00000000000b', '22222222-0000-4000-8000-00000000000b', '66666666-0000-4000-8000-00000000000b', '2026-12-01', '2026-12-31', '2026-12-01', 60000);

insert into public.payments (id, organization_id, lease_id, amount_cents, paid_on, method) values
  ('88888888-0000-4000-8000-000000000001', '22222222-0000-4000-8000-00000000000a', '66666666-0000-4000-8000-000000000001', 80000, '2026-12-02', 'bank_transfer'),
  ('88888888-0000-4000-8000-000000000002', '22222222-0000-4000-8000-00000000000a', '66666666-0000-4000-8000-000000000002', 50000, '2026-12-03', 'check');

insert into public.payment_allocations (organization_id, payment_id, rent_charge_id, amount_cents) values
  ('22222222-0000-4000-8000-00000000000a', '88888888-0000-4000-8000-000000000001', '77777777-0000-4000-8000-000000000001', 80000),
  ('22222222-0000-4000-8000-00000000000a', '88888888-0000-4000-8000-000000000002', '77777777-0000-4000-8000-000000000002', 50000);

insert into public.expenses (organization_id, property_id, category, label, amount_cents, spent_on) values
  ('22222222-0000-4000-8000-00000000000a', '33333333-0000-4000-8000-00000000000a', 'insurance', 'Assurance A', 40000, '2026-01-10'),
  ('22222222-0000-4000-8000-00000000000b', '33333333-0000-4000-8000-00000000000b', 'insurance', 'Assurance B', 30000, '2026-01-10');

-- Conversations: participants (creator + admins) are added by trigger
insert into public.conversations (id, organization_id, subject, lease_id, created_by) values
  ('99999999-0000-4000-8000-0000000000a1', '22222222-0000-4000-8000-00000000000a', 'Conv A1', '66666666-0000-4000-8000-000000000001', '11111111-0000-4000-8000-000000000002'),
  ('99999999-0000-4000-8000-0000000000a2', '22222222-0000-4000-8000-00000000000a', 'Conv A2', '66666666-0000-4000-8000-000000000002', '11111111-0000-4000-8000-000000000003'),
  ('99999999-0000-4000-8000-0000000000b1', '22222222-0000-4000-8000-00000000000b', 'Conv B', null, '11111111-0000-4000-8000-000000000005');

insert into public.messages (organization_id, conversation_id, sender_id, body) values
  ('22222222-0000-4000-8000-00000000000a', '99999999-0000-4000-8000-0000000000a1', '11111111-0000-4000-8000-000000000002', 'Hello from A1'),
  ('22222222-0000-4000-8000-00000000000a', '99999999-0000-4000-8000-0000000000a2', '11111111-0000-4000-8000-000000000003', 'Hello from A2'),
  ('22222222-0000-4000-8000-00000000000b', '99999999-0000-4000-8000-0000000000b1', '11111111-0000-4000-8000-000000000005', 'Hello from B');

insert into public.maintenance_requests (id, organization_id, unit_id, lease_id, reported_by, title) values
  ('aaaaaaaa-0000-4000-8000-0000000000a1', '22222222-0000-4000-8000-00000000000a', '44444444-0000-4000-8000-0000000000a1', '66666666-0000-4000-8000-000000000001', '11111111-0000-4000-8000-000000000002', 'Request A1'),
  ('aaaaaaaa-0000-4000-8000-0000000000a2', '22222222-0000-4000-8000-00000000000a', '44444444-0000-4000-8000-0000000000a2', '66666666-0000-4000-8000-000000000002', '11111111-0000-4000-8000-000000000003', 'Request A2');

insert into public.documents (organization_id, type, title, storage_path, file_name, mime_type, size_bytes, lease_id, visible_to_tenant) values
  ('22222222-0000-4000-8000-00000000000a', 'lease', 'Bail L1', 'a/l1/bail.pdf', 'bail.pdf', 'application/pdf', 1000, '66666666-0000-4000-8000-000000000001', true),
  ('22222222-0000-4000-8000-00000000000a', 'other', 'Note interne L1', 'a/l1/interne.pdf', 'interne.pdf', 'application/pdf', 1000, '66666666-0000-4000-8000-000000000001', false),
  ('22222222-0000-4000-8000-00000000000a', 'lease', 'Bail L2', 'a/l2/bail.pdf', 'bail.pdf', 'application/pdf', 1000, '66666666-0000-4000-8000-000000000002', true);

insert into public.notifications (id, organization_id, user_id, type, title) values
  ('bbbbbbbb-0000-4000-8000-0000000000a1', '22222222-0000-4000-8000-00000000000a', '11111111-0000-4000-8000-000000000002', 'message.received', 'For A1'),
  ('bbbbbbbb-0000-4000-8000-0000000000a2', '22222222-0000-4000-8000-00000000000a', '11111111-0000-4000-8000-000000000003', 'message.received', 'For A2');

insert into public.audit_logs (organization_id, actor_id, action, entity_type) values
  ('22222222-0000-4000-8000-00000000000a', '11111111-0000-4000-8000-000000000001', 'insert', 'lease'),
  ('22222222-0000-4000-8000-00000000000b', '11111111-0000-4000-8000-000000000004', 'insert', 'lease');

select is(
  (select count(*)::int from public.conversation_participants where conversation_id = '99999999-0000-4000-8000-0000000000a1'),
  2, 'trigger: conversation creator and admin are participants'
);

-- ---------------------------------------------------------------------------
-- Anonymous visitor: sees nothing
-- ---------------------------------------------------------------------------

set local role anon;
set local request.jwt.claims = '{"role":"anon"}';

select is((select count(*)::int from public.organizations), 0, 'anon: no organizations');
select is((select count(*)::int from public.profiles), 0, 'anon: no profiles');
select is((select count(*)::int from public.leases), 0, 'anon: no leases');
select is((select count(*)::int from public.payments), 0, 'anon: no payments');
select is((select count(*)::int from public.messages), 0, 'anon: no messages');
select is((select count(*)::int from public.rent_charge_balances), 0, 'anon: no balances');
select throws_ok(
  $$ insert into public.organizations (name) values ('Hack') $$,
  '42501', null, 'anon: cannot create an organization'
);

reset role;

-- ---------------------------------------------------------------------------
-- Tenant A1: reads only what concerns his leases
-- ---------------------------------------------------------------------------

set local role authenticated;
set local request.jwt.claims = '{"sub":"11111111-0000-4000-8000-000000000002","role":"authenticated"}';

select is((select count(*)::int from public.organizations), 1, 'tenant: sees only his organization');
select is((select count(*)::int from public.memberships), 1, 'tenant: sees only his membership');
select results_eq(
  $$ select full_name from public.profiles order by full_name $$,
  $$ values ('Admin A'::text), ('Tenant A1') $$,
  'tenant: sees his profile and the admin, not other tenants'
);
select is((select count(*)::int from public.properties), 1, 'tenant: sees the property he rents in');
select results_eq(
  $$ select label from public.units order by label $$,
  $$ values ('A1'::text), ('A2') $$,
  'tenant: sees current and past units, not the draft one'
);
select results_eq(
  $$ select status::text from public.leases order by start_date $$,
  $$ values ('ended'::text), ('active') $$,
  'tenant: sees current and past leases, not drafts nor others'
);
select results_eq(
  $$ select first_name from public.tenant_profiles order by first_name $$,
  $$ values ('CoTenant'::text), ('Tenant') $$,
  'tenant: sees himself and his co-tenant only'
);
select is((select count(*)::int from public.lease_tenants), 3, 'tenant: sees tenants of his leases only');
select is((select count(*)::int from public.rent_charges), 1, 'tenant: sees only his rent charges');
select is((select count(*)::int from public.payments), 1, 'tenant: sees only his payments');
select is((select count(*)::int from public.payment_allocations), 1, 'tenant: sees only his allocations');
select is((select count(*)::int from public.rent_charge_balances), 1, 'tenant: sees only his balances');
select is((select count(*)::int from public.expenses), 0, 'tenant: sees no expenses');
select is((select count(*)::int from public.conversations), 1, 'tenant: sees only his conversations');
select is((select count(*)::int from public.messages), 1, 'tenant: sees only messages of his conversations');
select is((select count(*)::int from public.maintenance_requests), 1, 'tenant: sees only his requests');
select results_eq(
  $$ select title from public.documents $$,
  $$ values ('Bail L1'::text) $$,
  'tenant: sees only shared documents of his lease'
);
select is((select count(*)::int from public.notifications), 1, 'tenant: sees only his notifications');
select is((select count(*)::int from public.audit_logs), 0, 'tenant: cannot read the audit log');

-- ---------------------------------------------------------------------------
-- Tenant A1: allowed actions
-- ---------------------------------------------------------------------------

select lives_ok(
  $$ insert into public.messages (organization_id, conversation_id, sender_id, body)
     values ('22222222-0000-4000-8000-00000000000a', '99999999-0000-4000-8000-0000000000a1',
             '11111111-0000-4000-8000-000000000002', 'Reply') $$,
  'tenant: can post in his conversation'
);
select lives_ok(
  $$ insert into public.conversations (organization_id, subject, lease_id, created_by)
     values ('22222222-0000-4000-8000-00000000000a', 'New question',
             '66666666-0000-4000-8000-000000000001', '11111111-0000-4000-8000-000000000002') $$,
  'tenant: can open a conversation about his lease'
);
select is(
  (select count(*)::int from public.conversation_participants cp
   join public.conversations c on c.id = cp.conversation_id where c.subject = 'New question'),
  2, 'tenant: new conversation includes the admin'
);
select lives_ok(
  $$ insert into public.maintenance_requests (organization_id, unit_id, lease_id, reported_by, title)
     values ('22222222-0000-4000-8000-00000000000a', '44444444-0000-4000-8000-0000000000a1',
             '66666666-0000-4000-8000-000000000001', '11111111-0000-4000-8000-000000000002', 'Leak') $$,
  'tenant: can report a request on his current lease'
);
select lives_ok(
  $$ update public.profiles set full_name = 'Tenant A1 bis' where id = '11111111-0000-4000-8000-000000000002' $$,
  'tenant: can update his profile'
);
select lives_ok(
  $$ update public.notifications set read_at = now() where id = 'bbbbbbbb-0000-4000-8000-0000000000a1' $$,
  'tenant: can mark his notification as read'
);
select lives_ok(
  $$ update public.conversation_participants set last_read_at = now()
     where user_id = '11111111-0000-4000-8000-000000000002' $$,
  'tenant: can mark his conversations as read'
);

-- ---------------------------------------------------------------------------
-- Tenant A1: forbidden actions
-- ---------------------------------------------------------------------------

select throws_ok(
  $$ insert into public.messages (organization_id, conversation_id, sender_id, body)
     values ('22222222-0000-4000-8000-00000000000a', '99999999-0000-4000-8000-0000000000a2',
             '11111111-0000-4000-8000-000000000002', 'Intrusion') $$,
  '42501', null, 'tenant: cannot post in another tenant conversation'
);
select throws_ok(
  $$ insert into public.messages (organization_id, conversation_id, sender_id, body)
     values ('22222222-0000-4000-8000-00000000000a', '99999999-0000-4000-8000-0000000000a1',
             '11111111-0000-4000-8000-000000000001', 'Fake admin') $$,
  '42501', null, 'tenant: cannot post on behalf of someone else'
);
select throws_ok(
  $$ insert into public.conversations (organization_id, subject, lease_id, created_by)
     values ('22222222-0000-4000-8000-00000000000a', 'Spy',
             '66666666-0000-4000-8000-000000000002', '11111111-0000-4000-8000-000000000002') $$,
  '42501', null, 'tenant: cannot open a conversation about another lease'
);
select throws_ok(
  $$ insert into public.conversations (organization_id, subject, created_by)
     values ('22222222-0000-4000-8000-00000000000b', 'Spy B', '11111111-0000-4000-8000-000000000002') $$,
  '42501', null, 'tenant: cannot open a conversation in another organization'
);
select throws_ok(
  $$ insert into public.maintenance_requests (organization_id, unit_id, lease_id, reported_by, title)
     values ('22222222-0000-4000-8000-00000000000a', '44444444-0000-4000-8000-0000000000a2',
             '66666666-0000-4000-8000-000000000002', '11111111-0000-4000-8000-000000000002', 'Fake') $$,
  '42501', null, 'tenant: cannot report a request on another lease'
);
select throws_ok(
  $$ insert into public.maintenance_requests (organization_id, unit_id, lease_id, reported_by, title)
     values ('22222222-0000-4000-8000-00000000000a', '44444444-0000-4000-8000-0000000000a2',
             '66666666-0000-4000-8000-000000000000', '11111111-0000-4000-8000-000000000002', 'Old') $$,
  '42501', null, 'tenant: cannot report a request on an ended lease'
);
select throws_ok(
  $$ insert into public.maintenance_requests (organization_id, unit_id, lease_id, reported_by, title, status, resolved_at)
     values ('22222222-0000-4000-8000-00000000000a', '44444444-0000-4000-8000-0000000000a1',
             '66666666-0000-4000-8000-000000000001', '11111111-0000-4000-8000-000000000002', 'Done', 'resolved', now()) $$,
  '42501', null, 'tenant: cannot create an already resolved request'
);
select throws_ok(
  $$ insert into public.properties (organization_id, name, address_line1, postal_code, city)
     values ('22222222-0000-4000-8000-00000000000a', 'Hack', '1 rue', '75001', 'Paris') $$,
  '42501', null, 'tenant: cannot create a property'
);
select throws_ok(
  $$ insert into public.payments (organization_id, lease_id, amount_cents, paid_on, method)
     values ('22222222-0000-4000-8000-00000000000a', '66666666-0000-4000-8000-000000000001', 1, '2026-12-10', 'cash') $$,
  '42501', null, 'tenant: cannot record a payment'
);
select throws_ok(
  $$ insert into public.memberships (organization_id, user_id, role)
     values ('22222222-0000-4000-8000-00000000000b', '11111111-0000-4000-8000-000000000002', 'admin') $$,
  '42501', null, 'tenant: cannot join another organization'
);
select throws_ok(
  $$ update public.notifications set title = 'Changed' where id = 'bbbbbbbb-0000-4000-8000-0000000000a1' $$,
  '42501', null, 'tenant: can only change read_at on a notification'
);
select throws_ok(
  $$ insert into public.audit_logs (organization_id, action, entity_type)
     values ('22222222-0000-4000-8000-00000000000a', 'fake', 'lease') $$,
  '42501', null, 'tenant: cannot write to the audit log'
);


-- Updates and deletes on rows the tenant cannot manage affect no row
update public.leases set rent_cents = 1 where id = '66666666-0000-4000-8000-000000000001';
update public.profiles set full_name = 'Hacked' where id = '11111111-0000-4000-8000-000000000001';
delete from public.rent_charges;
delete from public.documents;

reset role;

select is(
  (select rent_cents from public.leases where id = '66666666-0000-4000-8000-000000000001'),
  80000, 'tenant: cannot change the rent of his lease'
);
select is(
  (select full_name from public.profiles where id = '11111111-0000-4000-8000-000000000001'),
  'Admin A', 'tenant: cannot change the profile of someone else'
);
select is(
  (select count(*)::int from public.rent_charges where organization_id in ('22222222-0000-4000-8000-00000000000a', '22222222-0000-4000-8000-00000000000b')),
  3, 'tenant: cannot delete rent charges'
);
select is(
  (select count(*)::int from public.documents where organization_id = '22222222-0000-4000-8000-00000000000a'),
  3, 'tenant: cannot delete documents'
);

-- ---------------------------------------------------------------------------
-- Admin A without 2FA (aal1): only her own profile and memberships
-- ---------------------------------------------------------------------------

set local role authenticated;
set local request.jwt.claims = '{"sub":"11111111-0000-4000-8000-000000000001","role":"authenticated","aal":"aal1"}';

select is((select count(*)::int from public.memberships), 1, 'admin aal1: sees only her own membership');
select results_eq(
  $$ select full_name from public.profiles $$,
  $$ values ('Admin A'::text) $$,
  'admin aal1: sees only her own profile'
);
select is((select count(*)::int from public.organizations), 0, 'admin aal1: no organization data');
select is((select count(*)::int from public.properties), 0, 'admin aal1: no properties');
select is((select count(*)::int from public.leases), 0, 'admin aal1: no leases');
select is((select count(*)::int from public.payments), 0, 'admin aal1: no payments');
select is((select count(*)::int from public.conversations), 0, 'admin aal1: no conversations');
select is((select count(*)::int from public.messages), 0, 'admin aal1: no messages, even as participant');
select is((select count(*)::int from public.audit_logs), 0, 'admin aal1: no audit log');
select throws_ok(
  $$ insert into public.properties (organization_id, name, address_line1, postal_code, city)
     values ('22222222-0000-4000-8000-00000000000a', 'No 2FA', '1 rue', '75001', 'Paris') $$,
  '42501', null, 'admin aal1: cannot create a property'
);

reset role;

-- ---------------------------------------------------------------------------
-- Admin A: full access to SCI A, nothing from SCI B
-- ---------------------------------------------------------------------------

set local role authenticated;
set local request.jwt.claims = '{"sub":"11111111-0000-4000-8000-000000000001","role":"authenticated","aal":"aal2"}';

select is((select count(*)::int from public.organizations), 1, 'admin: sees only her organization');
select is((select count(*)::int from public.memberships), 3, 'admin: sees all members of her organization');
select is((select count(*)::int from public.profiles), 3, 'admin: sees profiles of her members only');
select is((select count(*)::int from public.properties), 1, 'admin: sees only her properties');
select is((select count(*)::int from public.units), 3, 'admin: sees all her units');
select is((select count(*)::int from public.tenant_profiles), 3, 'admin: sees all her tenants');
select is((select count(*)::int from public.leases), 4, 'admin: sees all her leases, drafts included');
select is((select count(*)::int from public.rent_charges), 2, 'admin: sees only her rent charges');
select is((select count(*)::int from public.payments), 2, 'admin: sees only her payments');
select is((select count(*)::int from public.expenses), 1, 'admin: sees only her expenses');
-- Conv A1, Conv A2 and the conversation opened by tenant A1 above
select is((select count(*)::int from public.conversations), 3, 'admin: sees all conversations of her organization');
select is((select count(*)::int from public.documents), 3, 'admin: sees all documents, private ones included');
select is((select count(*)::int from public.audit_logs), 1, 'admin: sees only her audit log');

select lives_ok(
  $$ insert into public.properties (organization_id, name, address_line1, postal_code, city)
     values ('22222222-0000-4000-8000-00000000000a', 'New A', '2 rue A', '75001', 'Paris') $$,
  'admin: can create a property in her organization'
);
select lives_ok(
  $$ update public.leases set rent_cents = 82000 where id = '66666666-0000-4000-8000-000000000001' $$,
  'admin: can update a lease'
);
select throws_ok(
  $$ insert into public.properties (organization_id, name, address_line1, postal_code, city)
     values ('22222222-0000-4000-8000-00000000000b', 'Intrusion', '1 rue', '75001', 'Paris') $$,
  '42501', null, 'admin: cannot create a property in another organization'
);
select throws_ok(
  $$ insert into public.memberships (organization_id, user_id, role)
     values ('22222222-0000-4000-8000-00000000000b', '11111111-0000-4000-8000-000000000001', 'admin') $$,
  '42501', null, 'admin: cannot join another organization'
);

update public.leases set rent_cents = 1 where id = '66666666-0000-4000-8000-00000000000b';
delete from public.memberships where user_id = '11111111-0000-4000-8000-000000000001';

reset role;

select is(
  (select rent_cents from public.leases where id = '66666666-0000-4000-8000-00000000000b'),
  60000, 'admin: cannot change a lease of another organization'
);
select is(
  (select count(*)::int from public.memberships where user_id = '11111111-0000-4000-8000-000000000001'),
  1, 'admin: cannot remove her own membership'
);

-- ---------------------------------------------------------------------------
-- Admin B and tenant B: nothing from SCI A
-- ---------------------------------------------------------------------------

set local role authenticated;
set local request.jwt.claims = '{"sub":"11111111-0000-4000-8000-000000000004","role":"authenticated","aal":"aal2"}';

select is((select count(*)::int from public.leases), 1, 'admin B: sees only SCI B leases');
select is(
  (select count(*)::int from public.properties where organization_id = '22222222-0000-4000-8000-00000000000a'),
  0, 'admin B: sees no SCI A property'
);
select is((select count(*)::int from public.messages), 1, 'admin B: sees only SCI B messages');

set local request.jwt.claims = '{"sub":"11111111-0000-4000-8000-000000000005","role":"authenticated"}';

select is((select count(*)::int from public.leases), 1, 'tenant B: sees only his lease');
select is((select count(*)::int from public.tenant_profiles), 1, 'tenant B: sees only his tenant profile');
select is((select count(*)::int from public.conversations), 1, 'tenant B: sees only his conversation');

reset role;

select * from finish();

rollback;
