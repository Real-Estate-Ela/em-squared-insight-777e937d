-- Keep SECURITY DEFINER helpers used only by RLS outside the exposed public
-- schema. They remain callable by authenticated users during policy checks,
-- but are no longer published as Data API RPC endpoints.

create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated;

create or replace function private.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
      from public.profiles
     where id = (select auth.uid())
       and role = 'admin'
  );
$$;

create or replace function private.my_role()
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select role
    from public.profiles
   where id = (select auth.uid());
$$;

revoke execute on function private.is_admin() from public, anon;
revoke execute on function private.my_role() from public, anon;
grant execute on function private.is_admin() to authenticated;
grant execute on function private.my_role() to authenticated;

drop policy if exists "Admins can read all profiles" on public.profiles;
drop policy if exists "Admins can update all profiles" on public.profiles;
drop policy if exists "Users can update own profile" on public.profiles;

create policy "Admins can read all profiles"
  on public.profiles for select to authenticated
  using ((select private.is_admin()));

create policy "Admins can update all profiles"
  on public.profiles for update to authenticated
  using ((select private.is_admin()));

create policy "Users can update own profile"
  on public.profiles for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id and role = (select private.my_role()));

drop function if exists public.is_admin();
drop function if exists public.my_role();
