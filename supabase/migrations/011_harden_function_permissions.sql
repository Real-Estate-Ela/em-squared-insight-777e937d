-- Harden database functions flagged by Supabase Security Advisor.
-- PostgreSQL grants EXECUTE to PUBLIC by default, including SECURITY DEFINER
-- functions. Revoke that implicit access and grant only the roles used by the
-- application and Supabase Auth.

-- Trigger-only functions. Supabase Auth owns the auth.users operations that
-- fire these triggers; browser-facing roles must not invoke them through RPC.
revoke execute on function public.handle_new_user() from public, anon, authenticated;
grant execute on function public.handle_new_user() to supabase_auth_admin;

do $$
begin
  if to_regprocedure('public.sync_profile_email()') is not null then
    execute 'revoke execute on function public.sync_profile_email() from public, anon, authenticated';
    execute 'grant execute on function public.sync_profile_email() to supabase_auth_admin';
  end if;
end
$$;

-- Internal billing helper. It is called only from owner-executed RPCs below.
revoke execute on function public.current_period(uuid) from public, anon, authenticated;

-- Authenticated application RPCs.
revoke execute on function public.consume_analysis(text, text) from public, anon;
revoke execute on function public.consume_report(uuid, text) from public, anon;
revoke execute on function public.my_entitlements() from public, anon;
revoke execute on function public.is_admin() from public, anon;
revoke execute on function public.my_role() from public, anon;

grant execute on function public.consume_analysis(text, text) to authenticated;
grant execute on function public.consume_report(uuid, text) to authenticated;
grant execute on function public.my_entitlements() to authenticated;
grant execute on function public.is_admin() to authenticated;
grant execute on function public.my_role() to authenticated;

-- Utility trigger function: never a public RPC.
do $$
begin
  if to_regprocedure('public.set_updated_at()') is not null then
    execute 'revoke execute on function public.set_updated_at() from public, anon, authenticated';
  end if;
end
$$;

-- Make new public-schema functions opt-in instead of publicly executable.
alter default privileges for role postgres in schema public
  revoke execute on functions from public;
