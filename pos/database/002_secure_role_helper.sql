-- Secure the Bang'wi membership role-check helper after the additive foundation migration.
-- Keep SECURITY DEFINER helper outside the exposed public API schema.
create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated, service_role;

alter function public.bangwi_has_role(text, text[]) set schema private;

revoke all on function private.bangwi_has_role(text, text[]) from public, anon, authenticated;
grant execute on function private.bangwi_has_role(text, text[]) to authenticated, service_role;
