# Bang'wi POS — production foundation

This folder contains the additive database foundation for moving the current POS away from a single shared JSON snapshot.

## Current implementation status

- Existing interface: `../index.html` (Quick POS, tables, orders/KOT, menu, kitchen, inventory, accounts, staff/payroll, loyalty and reports).
- Current cloud connector: Supabase Auth plus a single `restaurant_state` row containing a browser `localStorage` snapshot.
- Important limitation: that snapshot is a prototype sync mechanism. Two terminals saving at the same time can overwrite one another; it is not safe as the final transactional order store.
- This migration adds normalized tables for outlet membership, menu, tables, orders, order items, stock movements and expenses. It does not delete or modify the existing snapshot table.

## Apply only after review

1. Open the Bang'wi Supabase project SQL Editor.
2. Review `001_production_foundation.sql`.
3. Create the owner's Supabase Auth account.
4. Run the migration.
5. Add the owner to `restaurant_memberships` using the commented SQL at the bottom of the migration, substituting the owner's Auth user UUID.
6. Create staff accounts and add each account with one of the roles: `manager`, `cashier`, or `kitchen`.

Do not paste a Supabase service-role key into the browser. Keep the existing prototype available until the normalized order flow has been tested on a separate branch.

## Next development phase

Connect the Quick POS order flow to `orders` and `order_items` using database transactions/RPCs, then add realtime kitchen updates and 58mm receipt/KOT print layouts. Migrate inventory and expenses only after order creation and payment reconciliation pass testing.
