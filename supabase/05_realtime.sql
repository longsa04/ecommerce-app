-- =====================================================
-- 2YN Specter - 05 Realtime (live updates)
-- Run this FIFTH, after 04_stock.sql. Safe to run again.
--
-- Switches on Supabase Realtime for two tables:
--   orders    the dashboard sees new orders at once,
--             the customer sees status changes at once
--   products  the dashboard sees stock go down at once
--
-- Realtime still follows the RLS rules from 02_policies.sql:
-- a customer is only told about their OWN orders.
-- =====================================================

do $$
begin
  if not exists (select 1 from pg_publication_tables
                  where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'orders') then
    alter publication supabase_realtime add table public.orders;
  end if;

  if not exists (select 1 from pg_publication_tables
                  where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'products') then
    alter publication supabase_realtime add table public.products;
  end if;
end;
$$;
