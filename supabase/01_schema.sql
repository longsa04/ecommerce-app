-- =====================================================
-- 2YN Specter - 01 Schema (tables)
-- Run this FIRST in Supabase > SQL Editor.
--
-- Creates 5 tables:
--   profiles     one row per user account (name, role)
--   categories   product categories
--   products     the shop catalogue
--   orders       one row per order
--   order_items  the products inside each order
-- =====================================================


-- ---------- PROFILES ----------
-- Supabase already stores login accounts in auth.users.
-- This table adds our own info (name, role) for each account.
create table public.profiles (
  id         uuid primary key references auth.users (id) on delete cascade,
  full_name  text,
  email      text,
  role       text not null default 'customer' check (role in ('customer', 'admin')),
  created_at timestamptz not null default now()
);

-- When someone signs up, create their profile row automatically.
-- The app sends full_name as extra data during sign up.
create function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, email)
  values (new.id, new.raw_user_meta_data ->> 'full_name', new.email);
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();


-- ---------- CATEGORIES ----------
create table public.categories (
  id         bigint generated always as identity primary key,
  name       text not null unique,
  icon_name  text not null default 'category', -- Flutter icon name, e.g. 'laptop_mac'
  sort_order int not null default 0,
  is_active  boolean not null default true,
  created_at timestamptz not null default now()
);


-- ---------- PRODUCTS ----------
create table public.products (
  id          bigint generated always as identity primary key,
  category_id bigint not null references public.categories (id),
  name        text not null,
  brand       text,
  image_url   text, -- Storage URL, or an old 'assets/...' path
  price       numeric(10, 2) not null check (price >= 0),
  stock       int not null default 0 check (stock >= 0),
  specs       text[] not null default '{}',
  description text,
  is_popular  boolean not null default false,
  is_new      boolean not null default false,
  is_active   boolean not null default true, -- false = hidden from the app
  created_at  timestamptz not null default now()
);


-- ---------- ORDERS ----------
-- Order codes look like SP1001, SP1002, ... (same style as the old app)
create sequence public.order_code_seq start 1001;

create table public.orders (
  id                bigint generated always as identity primary key,
  order_code        text not null unique default 'SP' || nextval('public.order_code_seq'),
  user_id           uuid not null default auth.uid() references public.profiles (id),
  customer_name     text not null,
  phone             text not null,
  address           text not null,
  total             numeric(10, 2) not null default 0,
  payment_method    text not null check (payment_method in ('cod', 'card')),
  payment_status    text not null default 'unpaid'
                    check (payment_status in ('unpaid', 'paid', 'failed')),
  order_status      text not null default 'pending'
                    check (order_status in ('pending', 'processing', 'shipped', 'delivered', 'cancelled')),
  stripe_session_id text,
  created_at        timestamptz not null default now()
);


-- ---------- ORDER ITEMS ----------
-- product_name and unit_price are COPIED at order time,
-- so old orders keep the old price if the admin changes it later.
create table public.order_items (
  id           bigint generated always as identity primary key,
  order_id     bigint not null references public.orders (id) on delete cascade,
  product_id   bigint not null references public.products (id),
  product_name text not null default '',
  unit_price   numeric(10, 2) not null default 0,
  qty          int not null check (qty > 0)
);


-- =====================================================
-- SAFETY TRIGGERS
-- The phone app is not trusted with prices or payment status.
-- These run inside the database, so the app cannot skip them.
-- =====================================================

-- A new order always starts as: total 0, unpaid, pending.
create function public.prepare_new_order()
returns trigger
language plpgsql
as $$
begin
  new.total := 0;
  new.payment_status := 'unpaid';
  new.order_status := 'pending';
  new.stripe_session_id := null;
  return new;
end;
$$;

create trigger before_order_insert
  before insert on public.orders
  for each row execute function public.prepare_new_order();

-- Each order item takes its name and price from the products table,
-- ignoring whatever price the app sent.
create function public.prepare_order_item()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
begin
  select p.name, p.price
    into new.product_name, new.unit_price
    from public.products p
   where p.id = new.product_id;
  return new;
end;
$$;

create trigger before_order_item_insert
  before insert on public.order_items
  for each row execute function public.prepare_order_item();

-- After items are added, recalculate the order total.
create function public.update_order_total()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
begin
  update public.orders o
     set total = (select coalesce(sum(i.unit_price * i.qty), 0)
                    from public.order_items i
                   where i.order_id = new.order_id)
   where o.id = new.order_id;
  return new;
end;
$$;

create trigger after_order_item_insert
  after insert on public.order_items
  for each row execute function public.update_order_total();
