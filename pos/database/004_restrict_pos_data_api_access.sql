-- Expose the normalized POS tables to signed-in users only.
-- RLS policies continue to enforce outlet- and role-scoped access.
revoke all on table
  public.restaurants,
  public.restaurant_memberships,
  public.pos_menu_categories,
  public.pos_menu_items,
  public.pos_dining_tables,
  public.pos_orders,
  public.pos_order_items,
  public.inventory_items,
  public.stock_movements,
  public.expenses
from anon;

grant select, insert, update, delete on table
  public.restaurants,
  public.restaurant_memberships,
  public.pos_menu_categories,
  public.pos_menu_items,
  public.pos_dining_tables,
  public.pos_orders,
  public.pos_order_items,
  public.inventory_items,
  public.stock_movements,
  public.expenses
to authenticated;

grant usage, select on sequence public.pos_orders_order_number_seq to authenticated;
