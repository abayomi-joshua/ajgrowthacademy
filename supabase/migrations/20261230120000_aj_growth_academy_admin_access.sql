-- AJ Growth Academy admin access
-- Only the verified owner email can read/manage academy data.
-- Public visitors and students receive no admin permissions.
do $$ begin
  if not exists (select 1 from pg_policies where schemaname='public' and tablename='cohorts' and policyname='AJ owner manages cohorts') then
    create policy "AJ owner manages cohorts" on public.cohorts for all to authenticated
      using (lower(coalesce(auth.jwt()->>'email','')) = 'olorunabayomiekiti@gmail.com')
      with check (lower(coalesce(auth.jwt()->>'email','')) = 'olorunabayomiekiti@gmail.com');
  end if;
  if not exists (select 1 from pg_policies where schemaname='public' and tablename='class_sessions' and policyname='AJ owner manages class sessions') then
    create policy "AJ owner manages class sessions" on public.class_sessions for all to authenticated
      using (lower(coalesce(auth.jwt()->>'email','')) = 'olorunabayomiekiti@gmail.com')
      with check (lower(coalesce(auth.jwt()->>'email','')) = 'olorunabayomiekiti@gmail.com');
  end if;
  if not exists (select 1 from pg_policies where schemaname='public' and tablename='registrations' and policyname='AJ owner reads and updates registrations') then
    create policy "AJ owner reads and updates registrations" on public.registrations for all to authenticated
      using (lower(coalesce(auth.jwt()->>'email','')) = 'olorunabayomiekiti@gmail.com')
      with check (lower(coalesce(auth.jwt()->>'email','')) = 'olorunabayomiekiti@gmail.com');
  end if;
  if not exists (select 1 from pg_policies where schemaname='public' and tablename='payments' and policyname='AJ owner reads payments') then
    create policy "AJ owner reads payments" on public.payments for select to authenticated
      using (lower(coalesce(auth.jwt()->>'email','')) = 'olorunabayomiekiti@gmail.com');
  end if;
  if not exists (select 1 from pg_policies where schemaname='public' and tablename='paystack_webhook_events' and policyname='AJ owner reads webhook events') then
    create policy "AJ owner reads webhook events" on public.paystack_webhook_events for select to authenticated
      using (lower(coalesce(auth.jwt()->>'email','')) = 'olorunabayomiekiti@gmail.com');
  end if;
end $$;
