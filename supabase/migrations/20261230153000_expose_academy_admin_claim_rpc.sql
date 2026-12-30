-- Expose only the one-time claim RPC through the public PostgREST schema.
create or replace function public.claim_academy_admin()
returns boolean
language sql
security definer
set search_path = pg_catalog, private, auth
as $$
  select private.claim_academy_admin();
$$;
revoke all on function public.claim_academy_admin() from public, anon;
grant execute on function public.claim_academy_admin() to authenticated;
