-- Permit outlet owners to manage staff membership rows.
-- Users can read their own membership; owners can read all memberships for their outlet.
drop policy if exists "members read own or managed memberships" on public.restaurant_memberships;
create policy "members read own or managed memberships" on public.restaurant_memberships
  for select to authenticated
  using (
    user_id = (select auth.uid())
    or private.bangwi_has_role(restaurant_id, array['owner'])
  );

drop policy if exists "owners add staff memberships" on public.restaurant_memberships;
create policy "owners add staff memberships" on public.restaurant_memberships
  for insert to authenticated
  with check (private.bangwi_has_role(restaurant_id, array['owner']));

drop policy if exists "owners update staff memberships" on public.restaurant_memberships;
create policy "owners update staff memberships" on public.restaurant_memberships
  for update to authenticated
  using (private.bangwi_has_role(restaurant_id, array['owner']))
  with check (private.bangwi_has_role(restaurant_id, array['owner']));

drop policy if exists "owners remove staff memberships" on public.restaurant_memberships;
create policy "owners remove staff memberships" on public.restaurant_memberships
  for delete to authenticated
  using (private.bangwi_has_role(restaurant_id, array['owner']));
