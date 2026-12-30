create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to authenticated;
create or replace function private.is_academy_admin()
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, auth
as $$
  select exists (
    select 1
    from auth.users u
    where u.id = (select auth.uid())
      and lower(u.email) = 'olorunabayomiekiti@gmail.com'
      and u.email_confirmed_at is not null
  );
$$;
revoke all on function private.is_academy_admin() from public;
grant execute on function private.is_academy_admin() to authenticated;

drop policy if exists "AJ owner manages cohorts" on public.cohorts;
create policy "AJ owner manages cohorts" on public.cohorts for all to authenticated
  using (private.is_academy_admin()) with check (private.is_academy_admin());

drop policy if exists "AJ owner manages class sessions" on public.class_sessions;
create policy "AJ owner manages class sessions" on public.class_sessions for all to authenticated
  using (private.is_academy_admin()) with check (private.is_academy_admin());

drop policy if exists "AJ owner reads and updates registrations" on public.registrations;
create policy "AJ owner reads and updates registrations" on public.registrations for all to authenticated
  using (private.is_academy_admin()) with check (private.is_academy_admin());

drop policy if exists "AJ owner reads payments" on public.payments;
create policy "AJ owner reads payments" on public.payments for select to authenticated
  using (private.is_academy_admin());

drop policy if exists "AJ owner reads webhook events" on public.paystack_webhook_events;
create policy "AJ owner reads webhook events" on public.paystack_webhook_events for select to authenticated
  using (private.is_academy_admin());
