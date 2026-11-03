-- =====================================================
-- 2YN Specter - 04 Stock
-- Run this FOURTH, after 01, 02 and 03. Safe to run again.
--
-- What it adds:
--   1. place_order()  saves an order and all its items in ONE step.
--                     If anything fails (e.g. not enough stock),
--                     nothing is saved - no half-finished orders.
--   2. Each order item checks the stock and takes it off the shelf.
--   3. Cancelling an order puts its stock back.
-- =====================================================


-- ---------- 1. PLACE ORDER (one transaction) ----------
-- The app calls this with the shipping info and a list like
--   [{"product_id": 3, "qty": 2}, {"product_id": 7, "qty": 1}]
-- "security invoker" = it runs as the customer, so all RLS rules
-- and the safety triggers from 01_schema.sql still apply.
create or replace function public.place_order(
  p_name           text,
  p_phone          text,
  p_address        text,
  p_payment_method text,  
  p_items          jsonb
)
returns bigint
language plpgsql
security invoker set search_path = ''
as $$
declare
  new_order_id bigint;
begin
  insert into public.orders (customer_name, phone, address, payment_method)
  values (p_name, p_phone, p_address, p_payment_method)
  returning id into new_order_id;

  insert into public.order_items (order_id, product_id, qty)
  select new_order_id, (item ->> 'product_id')::bigint, (item ->> 'qty')::int
    from jsonb_array_elements(p_items) as item;

  return new_order_id;
end;
$$;

-- Only logged-in users may place orders.
revoke execute on function public.place_order(text, text, text, text, jsonb) from public, anon;
grant execute on function public.place_order(text, text, text, text, jsonb) to authenticated;


-- ---------- 2. CHECK AND TAKE STOCK FOR EACH ITEM ----------
-- Replaces the Day 1 version: it still copies the real name and price,
-- and now also checks the stock and lowers it.
-- "for update" locks the product row, so two customers cannot both
-- buy the last laptop at the same moment.
create or replace function public.prepare_order_item()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
declare
  product record;
begin
  select p.name, p.price, p.stock, p.is_active
    into product
    from public.products p
   where p.id = new.product_id
     for update;

  if not found then
    raise exception 'A product in your cart no longer exists.';
  end if;
  if not product.is_active then
    raise exception '% is no longer available.', product.name;
  end if;
  if product.stock = 0 then
    raise exception '% is out of stock.', product.name;
  end if;
  if product.stock < new.qty then
    raise exception 'Only % left of %. Please lower the quantity.', product.stock, product.name;
  end if;

  new.product_name := product.name;
  new.unit_price := product.price;

  update public.products
     set stock = stock - new.qty
   where id = new.product_id;

  return new;
end;
$$;


-- ---------- 3. CANCEL = PUT STOCK BACK ----------
-- Admin sets an order to 'cancelled'  -> its items go back to stock.
-- Admin re-opens a cancelled order    -> the stock is taken again
--                                        (refused if there is not enough).
create or replace function public.restock_on_cancel()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
declare
  direction int;
begin
  if new.order_status = 'cancelled' and old.order_status <> 'cancelled' then
    direction := 1;
  elsif old.order_status = 'cancelled' and new.order_status <> 'cancelled' then
    direction := -1;
    if exists (
      select 1
        from public.order_items i
        join public.products p on p.id = i.product_id
       where i.order_id = new.id
       group by p.id, p.stock
      having p.stock < sum(i.qty)
    ) then
      raise exception 'Not enough stock to re-open this order.';
    end if;
  else
    return new;
  end if;

  update public.products p
     set stock = p.stock + direction * s.qty
    from (select product_id, sum(qty) as qty
            from public.order_items
           where order_id = new.id
           group by product_id) s
   where p.id = s.product_id;

  return new;
end;
$$;

drop trigger if exists after_order_status_change on public.orders;
create trigger after_order_status_change
  after update of order_status on public.orders
  for each row execute function public.restock_on_cancel();
