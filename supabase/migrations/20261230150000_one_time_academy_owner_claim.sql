-- Secure one-time AJ Growth Academy owner claim.
create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to authenticated;

create table if not exists private.academy_admin_owner (
  singleton boolean primary key default true check (singleton),
  allowed_email text not null,
  owner_user_id uuid unique references auth.users(id) on delete restrict,
  claimed_at timestamptz
);
revoke all on private.academy_admin_owner from public, anon, authenticated;
insert into private.academy_admin_owner(singleton, allowed_email)
values (true, 'olorunabayomiekiti@gmail.com')
on conflict (singleton) do update set allowed_email = excluded.allowed_email;

create or replace function private.claim_academy_admin()
returns boolean language plpgsql security definer
set search_path = pg_catalog, auth, private
as $$
declare v_uid uuid := auth.uid(); v_email text; v_owner uuid;
begin
  if v_uid is null then return false; end if;
  select lower(u.email) into v_email from auth.users u
  where u.id = v_uid and u.email_confirmed_at is not null;
  if v_email is null then return false; end if;
  update private.academy_admin_owner
  set owner_user_id = v_uid, claimed_at = now()
  where singleton = true and owner_user_id is null and lower(allowed_email) = v_email;
  select owner_user_id into v_owner from private.academy_admin_owner where singleton = true;
  return v_owner = v_uid;
end;
$$;

create or replace function private.is_academy_admin()
returns boolean language sql stable security definer
set search_path = pg_catalog, auth, private
as $$
  select exists (select 1 from private.academy_admin_owner o
    where o.singleton = true and o.owner_user_id = (select auth.uid()));
$$;
revoke all on function private.claim_academy_admin() from public;
revoke all on function private.is_academy_admin() from public;
grant execute on function private.claim_academy_admin() to authenticated;
grant execute on function private.is_academy_admin() to authenticated;

create table if not exists public.announcements (
  id uuid primary key default gen_random_uuid(),
  title text not null check (length(trim(title)) between 2 and 160),
  body text not null check (length(trim(body)) between 2 and 10000),
  audience text not null default 'all' check (audience in ('all','cohort')),
  cohort_id uuid references public.cohorts(id) on delete set null,
  is_published boolean not null default false,
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint announcement_cohort_audience_check check ((audience='all') or (cohort_id is not null))
);
alter table public.announcements enable row level security;
grant select,insert,update,delete on public.announcements to authenticated;

drop policy if exists "AJ owner manages cohorts" on public.cohorts;
create policy "AJ owner manages cohorts" on public.cohorts for all to authenticated
using (private.is_academy_admin()) with check (private.is_academy_admin());
drop policy if exists "Admins can read cohorts" on public.cohorts;

drop policy if exists "AJ owner manages class sessions" on public.class_sessions;
create policy "AJ owner manages class sessions" on public.class_sessions for all to authenticated
using (private.is_academy_admin()) with check (private.is_academy_admin());
drop policy if exists "Admins can read class sessions" on public.class_sessions;

drop policy if exists "AJ owner reads and updates registrations" on public.registrations;
create policy "AJ owner reads and updates registrations" on public.registrations for all to authenticated
using (private.is_academy_admin()) with check (private.is_academy_admin());
drop policy if exists "Admins can read registrations" on public.registrations;

drop policy if exists "AJ owner reads payments" on public.payments;
create policy "AJ owner reads payments" on public.payments for select to authenticated
using (private.is_academy_admin());
drop policy if exists "Admins can read payments" on public.payments;

drop policy if exists "AJ owner reads webhook events" on public.paystack_webhook_events;
create policy "AJ owner reads webhook events" on public.paystack_webhook_events for select to authenticated
using (private.is_academy_admin());
drop policy if exists "Admins can read webhook events" on public.paystack_webhook_events;

drop policy if exists "AJ owner manages announcements" on public.announcements;
create policy "AJ owner manages announcements" on public.announcements for all to authenticated
using (private.is_academy_admin()) with check (private.is_academy_admin());
