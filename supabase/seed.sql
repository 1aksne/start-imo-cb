-- =============================================================================
-- Demo data for LOCAL development only (loaded by `npm run db:reset`).
--
-- Everything here is fictitious: names, addresses, e-mails (.test domain,
-- reserved and never deliverable), phone numbers (French fiction range
-- 01 99 00 xx xx). Never put real people, IDs, leases or bank data here.
--
-- Demo accounts (password for all: demo-password):
--   gerante@demo.test   admin   (SCI manager, 2FA enabled at first login)
--   camille@demo.test   tenant  (shared lease, apartment A1)
--   alex@demo.test      tenant  (furnished apartment A2 + parking P1)
--   sam@demo.test       tenant  (furnished studio B1, late on payments)
--
-- Reference date of the scenario: December 2026.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Auth users (profiles are created by the on_auth_user_created trigger)
-- -----------------------------------------------------------------------------

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change_token_new, email_change
)
select
  '00000000-0000-0000-0000-000000000000', u.id, 'authenticated', 'authenticated', u.email,
  extensions.crypt('demo-password', extensions.gen_salt('bf')), now(),
  '{"provider":"email","providers":["email"]}',
  jsonb_build_object('full_name', u.full_name), now(), now(),
  '', '', '', ''
from (values
  ('a0000000-0000-4000-8000-000000000001'::uuid, 'gerante@demo.test', 'Claire Démo'),
  ('a0000000-0000-4000-8000-000000000002'::uuid, 'camille@demo.test', 'Camille Exemple'),
  ('a0000000-0000-4000-8000-000000000003'::uuid, 'alex@demo.test', 'Alex Fictif'),
  ('a0000000-0000-4000-8000-000000000004'::uuid, 'sam@demo.test', 'Sam Essai')
) as u (id, email, full_name);

insert into auth.identities (id, user_id, provider_id, provider, identity_data, last_sign_in_at, created_at, updated_at)
select gen_random_uuid(), id, id::text, 'email',
  jsonb_build_object('sub', id::text, 'email', email, 'email_verified', true),
  now(), now(), now()
from auth.users
where email like '%@demo.test';

update public.profiles p
set phone = v.phone
from (values
  ('a0000000-0000-4000-8000-000000000001'::uuid, '01 99 00 00 01'),
  ('a0000000-0000-4000-8000-000000000002'::uuid, '01 99 00 00 02'),
  ('a0000000-0000-4000-8000-000000000003'::uuid, '01 99 00 00 03'),
  ('a0000000-0000-4000-8000-000000000004'::uuid, '01 99 00 00 04')
) as v (id, phone)
where p.id = v.id;

-- -----------------------------------------------------------------------------
-- Organization and members
-- -----------------------------------------------------------------------------

insert into public.organizations (id, name)
values ('b0000000-0000-4000-8000-000000000001', 'SCI Démo');

insert into public.memberships (organization_id, user_id, role) values
  ('b0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000001', 'admin'),
  ('b0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000002', 'tenant'),
  ('b0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000003', 'tenant'),
  ('b0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000004', 'tenant');

-- -----------------------------------------------------------------------------
-- Property and 5 units
-- -----------------------------------------------------------------------------

insert into public.properties (id, organization_id, name, address_line1, postal_code, city, notes)
values (
  'c0000000-0000-4000-8000-000000000001', 'b0000000-0000-4000-8000-000000000001',
  'Résidence des Tilleuls', '12 rue de l''Exemple', '75000', 'Paris',
  'Immeuble fictif de démonstration.'
);

insert into public.units (id, organization_id, property_id, label, type, floor, surface_m2, rooms, description) values
  ('d0000000-0000-4000-8000-0000000000a1', 'b0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001', 'A1', 'apartment', 1, 48.50, 2, 'T2 sur rue'),
  ('d0000000-0000-4000-8000-0000000000a2', 'b0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001', 'A2', 'apartment', 2, 64.00, 3, 'T3 meublé avec balcon'),
  ('d0000000-0000-4000-8000-0000000000b1', 'b0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001', 'B1', 'apartment', 0, 22.00, 1, 'Studio meublé sur cour'),
  ('d0000000-0000-4000-8000-0000000000b2', 'b0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001', 'B2', 'apartment', 3, 85.00, 4, 'T4 en cours de relocation'),
  ('d0000000-0000-4000-8000-0000000000f1', 'b0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001', 'P1', 'parking', -1, null, null, 'Place de parking en sous-sol');

-- -----------------------------------------------------------------------------
-- Tenants (some with an account, some without)
-- -----------------------------------------------------------------------------

insert into public.tenant_profiles (id, organization_id, user_id, first_name, last_name, email, phone) values
  ('e0000000-0000-4000-8000-000000000001', 'b0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000002', 'Camille', 'Exemple', 'camille@demo.test', '01 99 00 00 02'),
  ('e0000000-0000-4000-8000-000000000002', 'b0000000-0000-4000-8000-000000000001', null, 'Dominique', 'Exemple', 'dominique@demo.test', '01 99 00 00 05'),
  ('e0000000-0000-4000-8000-000000000003', 'b0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000003', 'Alex', 'Fictif', 'alex@demo.test', '01 99 00 00 03'),
  ('e0000000-0000-4000-8000-000000000004', 'b0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000004', 'Sam', 'Essai', 'sam@demo.test', '01 99 00 00 04'),
  ('e0000000-0000-4000-8000-000000000005', 'b0000000-0000-4000-8000-000000000001', null, 'Jo', 'Ancien', 'jo@demo.test', null),
  ('e0000000-0000-4000-8000-000000000006', 'b0000000-0000-4000-8000-000000000001', null, 'Lou', 'Futur', 'lou@demo.test', '01 99 00 00 06');

-- -----------------------------------------------------------------------------
-- Leases (amounts in cents)
-- -----------------------------------------------------------------------------

insert into public.leases (id, organization_id, unit_id, type, status, start_date, end_date, rent_cents, charges_cents, deposit_cents, payment_day, notes) values
  -- A1: unfurnished, shared by Camille and Dominique
  ('f0000000-0000-4000-8000-000000000001', 'b0000000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-0000000000a1', 'unfurnished', 'active', '2025-09-01', null, 75000, 6000, 75000, 5, null),
  -- A2: furnished, Alex
  ('f0000000-0000-4000-8000-000000000002', 'b0000000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-0000000000a2', 'furnished', 'active', '2026-03-01', null, 95000, 8000, 190000, 1, null),
  -- B1: previous furnished lease, ended
  ('f0000000-0000-4000-8000-000000000003', 'b0000000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-0000000000b1', 'furnished', 'ended', '2024-01-01', '2026-04-30', 50000, 4000, 100000, 1, 'Départ du locataire au 30/04/2026.'),
  -- B1: current furnished lease, Sam
  ('f0000000-0000-4000-8000-000000000004', 'b0000000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-0000000000b1', 'furnished', 'active', '2026-06-01', null, 52000, 4000, 104000, 1, null),
  -- B2: draft lease for an upcoming tenant
  ('f0000000-0000-4000-8000-000000000005', 'b0000000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-0000000000b2', 'unfurnished', 'draft', '2027-01-01', null, 120000, 10000, 120000, 5, 'En attente de signature.'),
  -- P1: parking, Alex
  ('f0000000-0000-4000-8000-000000000006', 'b0000000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-0000000000f1', 'parking', 'active', '2026-03-01', null, 6000, 0, 0, 1, null);

insert into public.lease_tenants (lease_id, tenant_profile_id, organization_id, is_primary) values
  ('f0000000-0000-4000-8000-000000000001', 'e0000000-0000-4000-8000-000000000001', 'b0000000-0000-4000-8000-000000000001', true),
  ('f0000000-0000-4000-8000-000000000001', 'e0000000-0000-4000-8000-000000000002', 'b0000000-0000-4000-8000-000000000001', false),
  ('f0000000-0000-4000-8000-000000000002', 'e0000000-0000-4000-8000-000000000003', 'b0000000-0000-4000-8000-000000000001', true),
  ('f0000000-0000-4000-8000-000000000003', 'e0000000-0000-4000-8000-000000000005', 'b0000000-0000-4000-8000-000000000001', true),
  ('f0000000-0000-4000-8000-000000000004', 'e0000000-0000-4000-8000-000000000004', 'b0000000-0000-4000-8000-000000000001', true),
  ('f0000000-0000-4000-8000-000000000005', 'e0000000-0000-4000-8000-000000000006', 'b0000000-0000-4000-8000-000000000001', true),
  ('f0000000-0000-4000-8000-000000000006', 'e0000000-0000-4000-8000-000000000003', 'b0000000-0000-4000-8000-000000000001', true);

-- -----------------------------------------------------------------------------
-- Rent charges: October to December 2026 for every active lease
-- -----------------------------------------------------------------------------

insert into public.rent_charges (organization_id, lease_id, period_start, period_end, due_date, rent_cents, charges_cents)
select
  l.organization_id,
  l.id,
  m::date,
  (m + interval '1 month - 1 day')::date,
  (m + make_interval(days => l.payment_day - 1))::date,
  l.rent_cents,
  l.charges_cents
from public.leases l
cross join generate_series('2026-10-01'::date, '2026-12-01'::date, interval '1 month') as m
where l.status = 'active';

-- -----------------------------------------------------------------------------
-- Payments and allocations
--   A1 (Camille + Dominique): Oct and Nov paid, Dec partially paid
--   A2 (Alex): Oct and Nov paid, Dec not paid yet
--   B1 (Sam): Oct paid, Nov partially paid, Dec unpaid (arrears)
--   P1 (Alex): one transfer covering the whole quarter
-- -----------------------------------------------------------------------------

insert into public.payments (id, organization_id, lease_id, amount_cents, paid_on, method, source, external_id, reference, recorded_by) values
  ('90000000-0000-4000-8000-000000000001', 'b0000000-0000-4000-8000-000000000001', 'f0000000-0000-4000-8000-000000000001', 81000, '2026-10-04', 'bank_transfer', 'manual', null, 'VIR LOYER OCT A1', 'a0000000-0000-4000-8000-000000000001'),
  ('90000000-0000-4000-8000-000000000002', 'b0000000-0000-4000-8000-000000000001', 'f0000000-0000-4000-8000-000000000001', 81000, '2026-11-05', 'bank_transfer', 'manual', null, 'VIR LOYER NOV A1', 'a0000000-0000-4000-8000-000000000001'),
  ('90000000-0000-4000-8000-000000000003', 'b0000000-0000-4000-8000-000000000001', 'f0000000-0000-4000-8000-000000000001', 50000, '2026-12-06', 'bank_transfer', 'manual', null, 'VIR PARTIEL DEC A1', 'a0000000-0000-4000-8000-000000000001'),
  ('90000000-0000-4000-8000-000000000004', 'b0000000-0000-4000-8000-000000000001', 'f0000000-0000-4000-8000-000000000002', 103000, '2026-10-01', 'direct_debit', 'manual', null, 'PRLV OCT A2', 'a0000000-0000-4000-8000-000000000001'),
  ('90000000-0000-4000-8000-000000000005', 'b0000000-0000-4000-8000-000000000001', 'f0000000-0000-4000-8000-000000000002', 103000, '2026-11-02', 'direct_debit', 'manual', null, 'PRLV NOV A2', 'a0000000-0000-4000-8000-000000000001'),
  ('90000000-0000-4000-8000-000000000006', 'b0000000-0000-4000-8000-000000000001', 'f0000000-0000-4000-8000-000000000004', 56000, '2026-10-03', 'check', 'manual', null, 'CHQ 0000001', 'a0000000-0000-4000-8000-000000000001'),
  ('90000000-0000-4000-8000-000000000007', 'b0000000-0000-4000-8000-000000000001', 'f0000000-0000-4000-8000-000000000004', 30000, '2026-11-12', 'cash', 'manual', null, null, 'a0000000-0000-4000-8000-000000000001'),
  ('90000000-0000-4000-8000-000000000008', 'b0000000-0000-4000-8000-000000000001', 'f0000000-0000-4000-8000-000000000006', 18000, '2026-10-02', 'bank_transfer', 'bank_import', 'DEMO-TX-0001', 'VIR PARKING T4 2026', null);

insert into public.payment_allocations (organization_id, payment_id, rent_charge_id, amount_cents)
select rc.organization_id, a.payment_id, rc.id, a.amount_cents
from (values
  ('90000000-0000-4000-8000-000000000001'::uuid, 'f0000000-0000-4000-8000-000000000001'::uuid, '2026-10-01'::date, 81000),
  ('90000000-0000-4000-8000-000000000002'::uuid, 'f0000000-0000-4000-8000-000000000001'::uuid, '2026-11-01'::date, 81000),
  ('90000000-0000-4000-8000-000000000003'::uuid, 'f0000000-0000-4000-8000-000000000001'::uuid, '2026-12-01'::date, 50000),
  ('90000000-0000-4000-8000-000000000004'::uuid, 'f0000000-0000-4000-8000-000000000002'::uuid, '2026-10-01'::date, 103000),
  ('90000000-0000-4000-8000-000000000005'::uuid, 'f0000000-0000-4000-8000-000000000002'::uuid, '2026-11-01'::date, 103000),
  ('90000000-0000-4000-8000-000000000006'::uuid, 'f0000000-0000-4000-8000-000000000004'::uuid, '2026-10-01'::date, 56000),
  ('90000000-0000-4000-8000-000000000007'::uuid, 'f0000000-0000-4000-8000-000000000004'::uuid, '2026-11-01'::date, 30000),
  ('90000000-0000-4000-8000-000000000008'::uuid, 'f0000000-0000-4000-8000-000000000006'::uuid, '2026-10-01'::date, 6000),
  ('90000000-0000-4000-8000-000000000008'::uuid, 'f0000000-0000-4000-8000-000000000006'::uuid, '2026-11-01'::date, 6000),
  ('90000000-0000-4000-8000-000000000008'::uuid, 'f0000000-0000-4000-8000-000000000006'::uuid, '2026-12-01'::date, 6000)
) as a (payment_id, lease_id, period_start, amount_cents)
join public.rent_charges rc on rc.lease_id = a.lease_id and rc.period_start = a.period_start;

-- -----------------------------------------------------------------------------
-- Expenses
-- -----------------------------------------------------------------------------

insert into public.expenses (organization_id, property_id, unit_id, category, label, amount_cents, spent_on, supplier, is_recoverable, recorded_by) values
  ('b0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001', null, 'insurance', 'Assurance propriétaire non occupant 2026', 48000, '2026-01-15', 'Assureur Fictif', false, 'a0000000-0000-4000-8000-000000000001'),
  ('b0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001', null, 'property_tax', 'Taxe foncière 2026', 210000, '2026-10-15', null, false, 'a0000000-0000-4000-8000-000000000001'),
  ('b0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001', null, 'utilities', 'Électricité parties communes T3', 9500, '2026-10-05', 'Fournisseur Démo', true, 'a0000000-0000-4000-8000-000000000001'),
  ('b0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-0000000000b2', 'works', 'Rafraîchissement peintures B2', 180000, '2026-11-20', 'Artisan Exemple', false, 'a0000000-0000-4000-8000-000000000001'),
  ('b0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-0000000000a1', 'maintenance', 'Remplacement joint évier A1', 8500, '2026-12-03', 'Plombier Fictif', false, 'a0000000-0000-4000-8000-000000000001');

-- -----------------------------------------------------------------------------
-- Exchanges: a conversation about a leak, its maintenance request, notifications
-- -----------------------------------------------------------------------------

insert into public.conversations (id, organization_id, subject, lease_id, created_by)
values ('80000000-0000-4000-8000-000000000001', 'b0000000-0000-4000-8000-000000000001', 'Fuite sous l''évier', 'f0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000002');

-- Participants (creator + admins) are added by trigger; set their read marker
update public.conversation_participants cp
set last_read_at = v.last_read_at
from (values
  ('a0000000-0000-4000-8000-000000000001'::uuid, '2026-12-01 10:00+01'::timestamptz),
  ('a0000000-0000-4000-8000-000000000002'::uuid, '2026-12-03 18:00+01'::timestamptz)
) as v (user_id, last_read_at)
where cp.conversation_id = '80000000-0000-4000-8000-000000000001'
  and cp.user_id = v.user_id;

insert into public.messages (organization_id, conversation_id, sender_id, body, created_at) values
  ('b0000000-0000-4000-8000-000000000001', '80000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000002', 'Bonjour, il y a une petite fuite sous l''évier de la cuisine.', '2026-12-01 09:12+01'),
  ('b0000000-0000-4000-8000-000000000001', '80000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000001', 'Merci, un plombier passe mercredi matin.', '2026-12-01 11:30+01'),
  ('b0000000-0000-4000-8000-000000000001', '80000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000002', 'C''est réparé, merci !', '2026-12-03 17:45+01');

insert into public.maintenance_requests (organization_id, unit_id, lease_id, reported_by, title, description, status, priority, conversation_id, resolved_at) values
  ('b0000000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-0000000000a1', 'f0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000002', 'Fuite évier cuisine', 'Goutte à goutte sous l''évier.', 'resolved', 'normal', '80000000-0000-4000-8000-000000000001', '2026-12-03 12:00+01'),
  ('b0000000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-0000000000b1', 'f0000000-0000-4000-8000-000000000004', 'a0000000-0000-4000-8000-000000000004', 'Radiateur froid', 'Le radiateur de la pièce principale ne chauffe plus.', 'open', 'urgent', null, null);

insert into public.notifications (organization_id, user_id, type, title, body, link, read_at) values
  ('b0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000001', 'maintenance_request.created', 'Nouvelle demande : Radiateur froid', 'Studio B1 — priorité urgente', '/requests', null),
  ('b0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000004', 'rent_charge.overdue', 'Loyer de décembre en attente', 'Montant restant : 560,00 €', '/payments', null),
  ('b0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000002', 'message.received', 'Nouveau message', 'Merci, un plombier passe mercredi matin.', '/messages', '2026-12-01 12:00+01');
