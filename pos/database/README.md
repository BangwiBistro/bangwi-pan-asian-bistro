# Bang'wi POS — database foundation

This branch contains the additive database foundation for the Bang'wi POS.

## What has been applied to Supabase

Project ref: `rnxisgenoencbqhuspwp`

The following migrations were applied through the authenticated Supabase connection on 2 December 2026:

1. `001_production_foundation` — adds outlet, membership, normalized POS menu, table, order, order-item, inventory, stock-movement and expense tables. The existing prototype tables and `restaurant_state` remain intact.
2. `002_secure_role_helper` — moves the security-definer role-check helper into the non-exposed `private` schema and restricts function execution.
3. `003_manage_staff_memberships` — allows the outlet owner to list and manage staff memberships while users can still read their own membership.
4. `004_restrict_pos_data_api_access` — removes anonymous table access and grants the authenticated role the table privileges needed by the POS, still subject to RLS.

The existing Supabase Auth account in the project was assigned the `owner` role for restaurant id `bangwi-pan-asian-bistro`.

## Tables

- `restaurants`, `restaurant_memberships`
- `pos_menu_categories`, `pos_menu_items`, `pos_dining_tables`
- `pos_orders`, `pos_order_items`
- `inventory_items`, `stock_movements`, `expenses`

All new public tables have RLS enabled. Anonymous privileges were revoked from the new tables. Keep the `private.bangwi_has_role` function in the non-exposed `private` schema.

## Important: current application status

The existing POS page at `../index.html` is still the prototype UI and continues to use the legacy `restaurant_state` JSON snapshot flow. The new normalized tables are now ready, but the frontend has **not yet been switched** to transactional `pos_orders` / `pos_order_items` operations, realtime kitchen updates, or final 58mm print layouts.

Do not treat the existing POS as production-ready for concurrent terminals until that integration is completed and tested. Never place a Supabase service-role key in browser code. Use only the project's publishable key with authenticated Supabase Auth sessions.

## Next development phase

1. Connect menu and table management to the `pos_*` tables.
2. Build transactional order creation and payment recording (prefer a database function/RPC so order and line items commit atomically).
3. Add realtime KOT/kitchen status updates.
4. Add tested 58mm receipt and KOT layouts.
5. Test multiple devices and staff roles before switching the public POS link from the prototype.
6. Migrate inventory and expenses after order/payment behavior passes tests.
