# Bang'wi POS v2 — development build

## Preview source
This app is in `pos/v2/index.html` on branch `pos/production-foundation`. It is not yet deployed to the live GitHub Pages site.

After review and merge to `main`, the expected page URL is:
`https://bangwibistro.github.io/bangwi-pan-asian-bistro/pos/v2/`

## Interface
Premium charcoal and warm-gold responsive layout with desktop sidebar and mobile bottom navigation.

## Modules
- Dashboard / sales snapshot
- New order / billing
- Orders and bills / payment collection
- Kitchen display / live order state
- Dining tables
- Menu catalogue / categories / availability
- Inventory / stock movements / recipe costing
- Expenses
- Sales reports / preliminary P&L
- Staff directory / attendance
- Payroll
- Loyalty customers
- Outlet settings and staff membership

## Database
Supabase project: `rnxisgenoencbqhuspwp`
Outlet ID: `bangwi-pan-asian-bistro`

Uses normalized POS tables and authenticated Supabase client with RLS. Never put a service-role key in browser code.

## Validation so far
- JS syntax parse passed.
- Authenticated `create_pos_order` RPC smoke test succeeded inside a rolled-back transaction.
- Supabase table counts and RLS policy presence checked.
- Legacy `restaurant_state` preserved; old menu/order/staff data seeded where possible.

## Not production-ready until
- Browser and mobile acceptance tests on actual owner, cashier and kitchen accounts.
- Multiple terminal concurrency tests.
- Payment reconciliation, refunds and GST invoice behavior tests.
- Real 58mm printer receipt/KOT tests.
- Inventory recipe stock consumption automation (recipe cost display exists; automatic stock decrement per sale is not yet enabled).
- Verify all payroll, loyalty and P&L calculations against business records.
- Backup/restore and error-recovery tests.
- Owner sign-off before the live site is switched.
