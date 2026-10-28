-- =====================================================
-- 2YN Specter - 02 Security rules (RLS) and image storage
-- Run this SECOND, after 01_schema.sql.
--
-- Roles used by Supabase:
--   anon          = app user who is NOT logged in
--   authenticated = app user who IS logged in (customer or admin)
-- Admin is decided by profiles.role = 'admin'.
-- =====================================================


-- ---------- HELPER: is the current user an admin? ----------
create function public.is_admin()
returns boolean
language sql
stable
security definer set search_path = ''
as $$
  select exists (
    select 1 from public.profiles
     where id = auth.uid() and role = 'admin'
  );
$$;


-- ---------- TABLE ACCESS ----------
-- These say which tables each role may touch at all.
-- The RLS policies below then decide WHICH ROWS.
grant select on public.categories, public.products to anon, authenticated;
grant insert, update, delete on public.categories, public.products to authenticated;
grant select on public.profiles to authenticated;
-- Users may only change their name. The role column can NOT be changed
-- from the app, so nobody can make themselves admin.
revoke insert, update, delete on public.profiles from anon, authenticated;
grant update (full_name) on public.profiles to authenticated;
grant select, insert, update on public.orders to authenticated;
grant select, insert on public.order_items to authenticated;
grant usage on all sequences in schema public to authenticated;

-- Turn on Row Level Security for every table.
alter table public.profiles    enable row level security;
alter table public.categories  enable row level security;
alter table public.products    enable row level security;
alter table public.orders      enable row level security;
alter table public.order_items enable row level security;


-- ---------- PROFILES ----------
create policy "Users read own profile, admin reads all"
  on public.profiles for select to authenticated
  using (id = auth.uid() or public.is_admin());

create policy "Users update own name"
  on public.profiles for update to authenticated
  using (id = auth.uid())
  with check (id = auth.uid());


-- ---------- CATEGORIES ----------
create policy "Everyone reads active categories, admin reads all"
  on public.categories for select to anon, authenticated
  using (is_active or public.is_admin());

create policy "Admin adds categories"
  on public.categories for insert to authenticated
  with check (public.is_admin());

create policy "Admin edits categories"
  on public.categories for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy "Admin deletes categories"
  on public.categories for delete to authenticated
  using (public.is_admin());


-- ---------- PRODUCTS ----------
create policy "Everyone reads active products, admin reads all"
  on public.products for select to anon, authenticated
  using (is_active or public.is_admin());

create policy "Admin adds products"
  on public.products for insert to authenticated
  with check (public.is_admin());

create policy "Admin edits products"
  on public.products for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy "Admin deletes products"
  on public.products for delete to authenticated
  using (public.is_admin());


-- ---------- ORDERS ----------
create policy "Customers read own orders, admin reads all"
  on public.orders for select to authenticated
  using (user_id = auth.uid() or public.is_admin());

create policy "Customers create orders for themselves"
  on public.orders for insert to authenticated
  with check (user_id = auth.uid());

create policy "Admin updates orders"
  on public.orders for update to authenticated
  using (public.is_admin()) with check (public.is_admin());


-- ---------- ORDER ITEMS ----------
create policy "Read items of own orders, admin reads all"
  on public.order_items for select to authenticated
  using (
    public.is_admin()
    or exists (select 1 from public.orders o
                where o.id = order_id and o.user_id = auth.uid())
  );

create policy "Add items to own unpaid orders"
  on public.order_items for insert to authenticated
  with check (
    exists (select 1 from public.orders o
             where o.id = order_id
               and o.user_id = auth.uid()
               and o.payment_status = 'unpaid')
  );


-- =====================================================
-- IMAGE STORAGE
-- A public bucket: anyone can VIEW images by URL,
-- only admins can upload, replace or delete.
-- =====================================================
insert into storage.buckets (id, name, public)
values ('product-images', 'product-images', true)
on conflict (id) do nothing;

create policy "Anyone views product images"
  on storage.objects for select to anon, authenticated
  using (bucket_id = 'product-images');

create policy "Admin uploads product images"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'product-images' and public.is_admin());

create policy "Admin replaces product images"
  on storage.objects for update to authenticated
  using (bucket_id = 'product-images' and public.is_admin());

create policy "Admin deletes product images"
  on storage.objects for delete to authenticated
  using (bucket_id = 'product-images' and public.is_admin());
