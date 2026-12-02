# Bang'wi POS — database foundation

This branch contains the additive database foundation for the Bang'wi POS.

## Applied to Supabase

Project ref: `rnxisgenoencbqhuspwp`  
Project URL: `https://rnxisgenoencbqhuspwp.supabase.co`

The following database migrations were applied to the existing active project on **2 December 2026**. Supabase records their own version timestamps:

1. `bangwi_pos_production_foundation` — adds outlet membership, normalized POS menu, table, order, order-item, inventory, stock-movement and expense tables. Existing prototype tables and `restaurant_state` remain intact.
2. `secure_bangwi_pos_role_helper` — moves the security-definer membership role-check helper into the non-exposed `private` schema and restricts function execution.
3. `restrict_pos_data_api_access` — removes anonymous table access from the new POS tables and grants required table/sequence privileges to signed-in users, with RLS remaining in force.
4. `manage_bangwi_staff_memberships` — lets the outlet owner manage staff membership rows while users can read their own membership.

The existing Auth account in this project was assigned the `owner` role for restaurant id `bangwi-pan-asian-bistro`.

## Tables

- `restaurants`, `restaurant_memberships`
- `pos_menu_categories`, `pos_menu_items`, `pos_dining_tables`
- `pos_orders`, `pos_order_items`
- `inventory_items`, `stock_movements`, `expenses`

All new public tables have RLS enabled. Anonymous access is revoked. The `private.bangwi_has_role` helper is not exposed through the public Data API.

The SQL files in this folder are the ordered source reference for these applied changes. Supabase's migration history is the authoritative record of what has been deployed.

## Current application status

The existing POS page at `../index.html` is still the prototype UI and continues to use the legacy `restaurant_state` JSON snapshot flow. The normalized tables are ready, but the frontend has **not yet been switched** to transactional `pos_orders` / `pos_order_items` operations, realtime kitchen updates, or final 58mm print layouts.

Do not treat the current POS as production-ready for concurrent terminals until this integration has been completed and tested. Never place a Supabase service-role key in browser code. Use only the project's publishable key with authenticated Supabase Auth sessions.

## Next development phase

1. Connect menu and table management to the `pos_*` tables.
2. Build transactional order creation and payment recording (prefer a database function/RPC so an order and its lines commit atomically).
3. Add realtime KOT/kitchen status updates.
4. Add tested 58mm receipt and KOT layouts.
5. Test multiple devices and staff roles before switching the public POS link from the prototype.
6. Migrate inventory and expenses after order/payment behavior passes tests.

## Existing project warnings

A Supabase security check still reports older project-wide warnings for three pre-existing SECURITY DEFINER functions (`get_public_order_status`, `is_staff`, and `place_customer_order`) and disabled leaked-password protection. These were not modified as part of this POS foundation deployment.
