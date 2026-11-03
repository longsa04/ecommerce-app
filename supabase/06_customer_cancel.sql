-- =====================================================
-- 2YN Specter - 06 Customer cancels their own order
-- Run this SIXTH, after 05_realtime.sql. Safe to run again.
--
-- Customers may NOT update orders directly (RLS: admin only).
-- This function lets a customer cancel ONE kind of order only:
--   their own, still 'pending' (not prepared yet) and not paid.
-- Paid orders need a refund, so the shop must cancel those.
--
-- Setting the status to 'cancelled' fires the trigger from
-- 04_stock.sql, so the stock goes back automatically.
-- =====================================================

create or replace function public.cancel_my_order(p_order_id bigint)
returns void
language plpgsql
security definer set search_path = ''
as $$
declare
  the_order record;
begin
  select o.user_id, o.order_status, o.payment_status
    into the_order
    from public.orders o
   where o.id = p_order_id
     for update;

  -- someone else's order looks the same as "no such order"
  if not found or the_order.user_id is distinct from auth.uid() then
    raise exception 'Order not found.';
  end if;
  if the_order.payment_status = 'paid' then
    raise exception 'This order is already paid. Please contact the shop to cancel it.';
  end if;
  if the_order.order_status <> 'pending' then
    raise exception 'This order is already % and cannot be cancelled.', the_order.order_status;
  end if;

  update public.orders
     set order_status = 'cancelled'
   where id = p_order_id;
end;
$$;

-- Only logged-in users may call it.
revoke execute on function public.cancel_my_order(bigint) from public, anon;
grant execute on function public.cancel_my_order(bigint) to authenticated;
