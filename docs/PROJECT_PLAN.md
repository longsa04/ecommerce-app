# 2YN Specter - Admin Dashboard, Database and Payment

Project Plan and Business Analysis Document

| Item | Value |
|---|---|
| Project | 2YN Specter - Mobile E-commerce App with Admin Dashboard |
| Course | Mobile Application - Final Project (Year 4, Semester 1) |
| Document version | 1.7 |
| Date | 28 October 2026 (updated 8 November 2026) |
| Time available | 3 working days |
| Status | **Complete.** Everything in the plan plus 8 extras (Section 25) is built, tested and pushed to GitHub. A signed release APK is built (Section 25.11). Remaining: demo preparation only (Section 19.1, step H) |

---

## Table of Contents

1. Executive Summary (and 1.1 Final Result)
2. Starting Point (before the project)
3. Beginner Concepts You Need First
4. Goals and Objectives
5. Scope (In Scope / Out of Scope)
6. Stakeholders and User Roles
7. Technology Decisions and Why
8. Payment Decision: Stripe vs Bakong
9. System Architecture
10. Data Model (Database Design)
11. Security Rules
12. Functional Requirements
13. Non-Functional Requirements
14. User Stories and Acceptance Criteria
15. Business Process Workflows
16. Admin Dashboard Screen Specification
17. Changes to the App (file by file)
18. Folder and File Structure (final)
19. 3-Day Implementation Plan
20. Testing Plan
21. Demo Script for the Lecturer
22. Risks and Mitigations
23. Prerequisites
24. Glossary
25. Features Added After the Original Plan

---

## 1. Executive Summary

2YN Specter is a Flutter mobile shopping app that sells gaming laptops, laptops, monitors, keyboards, mice, headsets and accessories. Today every product, category, cart and order lives only inside the app's memory (in `lib/data/app_data.dart`). If the app restarts, all orders are lost, and the only way to add a product is to edit code and rebuild the app.

This project adds three things:

1. **A real database (PostgreSQL, hosted by Supabase)** so products, categories and orders are stored permanently and shared between every phone.
2. **An Admin Dashboard** (built with Flutter, runs in a web browser) so a shop owner can add, edit and hide products and categories, upload product pictures, and manage customer orders without touching code.
3. **One online payment method (Stripe, in Test Mode)** so a customer can pay by card at checkout, and the order is automatically marked as Paid.

The key idea for the demo: **the admin changes something on the laptop, and the phone app shows the change.** That proves the two sides are connected through one database.

### 1.1 Final result (3 November 2026)

All three goals are delivered, and seven extras were added on top (Section 25). Every rule that matters (prices, stock, who may see or change what, who may mark an order paid) is enforced **inside the database or on the server**, not only in the app.

| Area | Delivered |
|---|---|
| Database | PostgreSQL on Supabase: 5 tables, RLS on every table, triggers for prices, totals and stock, database functions `place_order()` and `cancel_my_order()`, 38 seeded products in 7 categories |
| Customer app | Real sign up / login, live catalogue with search, stock labels, cart and favorites remembered after restart, Cash on Delivery or Stripe card payment inside the app, My Orders with live status, Pay now and Cancel order |
| Admin dashboard | Overview (counts, revenue, 7-day revenue chart, latest orders, low-stock alert), Categories, Products with image upload and stock badges, Orders with status changes; all updating live, with a pop-up for each new order |
| Payment | Stripe Checkout in Test Mode, price calculated on the server, `verify-payment` plus a signed Stripe webhook as a second safety net |
| Quality | `flutter analyze` clean; SQL tested on a local PostgreSQL (16 stock checks, 9 cancel checks, realtime setup); webhook signature tested (6 checks); cart memory unit-tested (3 tests); manual test plan T-01 to T-31 (Section 20) |
| Release | Signed release APK (about 23 MB for arm64 phones), own app icon and name, application id `com.twoyn.specter` |
| Documentation | This plan, a project `README.md` with setup steps, comments in every file |

**Delivery timeline (git history)**

| Commit | What |
|---|---|
| `e3efdc8` | Starting point: the app before this project (Section 2) |
| `6ad4435` | Supabase database schema, security rules and seed data |
| `bbff918` | Categories and products loaded from Supabase |
| `b49a072`, `641a134` | Supabase sign up, login and logout |
| `2b27c91` | Orders saved to Supabase, order status shown |
| `43a8376` | Admin dashboard: categories, products with images, orders |
| `2a39411` | One login for customers and admin, phone frame on web |
| `0c5de6e` | Stripe card payment: Edge Functions, payment page, in-app checkout |
| `c71dbcd` | Secret files ignored by git |
| `7a9a6c0` | Stock control and Stripe webhook (Section 25.1, 25.2) |
| `2db83ad` | Live order updates and low-stock alert (25.3, 25.4) |
| `34488a2` | Revenue chart, remembered cart, customer cancel (25.5 - 25.7) |

---

## 2. Starting Point (before the project)

> This section describes the app **as it was on 28 October 2026, before this project started**. It is kept to show where we began. For the finished system see Section 1.1, Section 17 and Section 25.

### 2.1 What already worked

| Screen | File | What it does |
|---|---|---|
| Login | `lib/views/login_page.dart` | Checks a hard-coded email/password (`chris@gmail.com` / `123`) |
| Main (bottom tabs) | `lib/views/main_page.dart` | Holds Home, Products, Favorite, Profile tabs |
| Home | `lib/views/home_page.dart` | Shows categories, popular and new products |
| Products | `lib/views/product_page.dart` | Lists products, filter by category |
| Product Detail | `lib/views/detail_page.dart` | Image, specs, description, add to cart |
| Favorite | `lib/views/favorite_page.dart` | Saved products |
| Cart | `lib/views/cart_page.dart` | Items, quantity, total |
| Checkout | `lib/views/checkout_page.dart` | Name, phone, address, payment choice (Cash on Delivery or Card) |
| Order Success | `lib/views/order_success_page.dart` | Confirmation |
| My Orders | `lib/views/my_orders_page.dart` | Order history |
| Profile | `lib/views/profile_page.dart` | User info, logout |

### 2.2 How the data worked then

All data is in one file: `lib/data/app_data.dart`.

- `listCategory` - 7 categories, each with a name and a Flutter icon.
- `products` - 38 products, each a map with `id, name, brand, category, image, price, specs, description, isPopular, isNew`.
- `cartItems`, `favoriteItems`, `orders` - empty lists that fill up while the app runs.
- Helper functions: `addToCart`, `cartTotal`, `getPopularProducts`, `getNewProducts`, and so on.
- Product images are stored inside the app in `assets/images/...`.

### 2.3 The gap

| Problem then | Why it matters | Solved by |
|---|---|---|
| Products are hard-coded | Shop owner cannot add or change products | Database + Admin Dashboard |
| Orders disappear on restart | Shop never sees orders | Database |
| Login is fake (one user) | Cannot tell customers apart, no admin role | Supabase Auth |
| "Credit / Debit Card" does nothing | No real payment | Stripe |
| Images are bundled in the app | New products cannot have new images | Supabase Storage |

Good news: the comment at the top of `app_data.dart` already says "Later, if we use an API, only this file needs to change." The app was designed in a way that makes this upgrade easier.

---

## 3. Beginner Concepts You Need First

These ideas are used throughout the plan.

### 3.1 Frontend, Backend, Database

- **Frontend** - what the user sees and touches. Here: the Flutter phone app and the Flutter admin website.
- **Backend** - code that runs on a server, not on the phone. It does work the phone must not be trusted with, for example talking to Stripe with a secret key.
- **Database** - where data is saved permanently, in tables (like Excel sheets with strict rules).

### 3.2 Why the phone cannot just "be" the database

Each phone has its own memory. If the admin adds a product on their laptop, your phone has no way to know unless both talk to the **same** database on the internet.

```
 Phone app  ----\
                 >----  Database on the internet  (one source of truth)
 Admin web  ----/
```

### 3.3 What is an API

An API is a set of addresses (URLs) that an app calls to read or write data. Example: "give me all products" or "create this order". Normally you must write an API server yourself. **Supabase generates the API automatically from your tables**, which is the main reason it fits a 3-day timeline.

### 3.4 What is Supabase

Supabase is an online service that gives you, in one free project:

| Supabase part | What it is | What we use it for |
|---|---|---|
| Database | A real PostgreSQL database | Products, categories, orders |
| Auto API | Ready-made API for every table | The Flutter app reads/writes data |
| Auth | Sign up, log in, sessions | Customers and admin accounts |
| Storage | File storage (like Google Drive) | Product images |
| Edge Functions | Small backend functions | Talk to Stripe secretly |
| Table Editor | Excel-like web view | You can see and fix data by hand |

So the project gets PostgreSQL without having to build or host its own server.

### 3.5 What is Row Level Security (RLS)

RLS is a set of rules inside the database that decides **who can do what to which rows**. Example rules:
- Anyone can read products.
- Only an admin can create, edit or delete products.
- A customer can only see their own orders.

Because the phone app talks directly to the database, these rules are what keep the shop safe.

### 3.6 Public key vs Secret key

- **Public key (anon key, Stripe publishable key)** - safe to put inside the app. It can only do what the RLS rules allow.
- **Secret key (Supabase service role key, Stripe secret key)** - full power. **Never** put it inside the Flutter app, because anyone can extract it from the APK. It only lives in the backend (Edge Functions).

### 3.7 What is a payment gateway

A company (Stripe, Bakong, ABA PayWay, etc.) that takes the customer's money safely and tells your system "this order is paid". Your app never sees the card number. **Test Mode** means fake money with fake test cards, which is exactly what a school demo needs.

---

## 4. Goals and Objectives

| ID | Objective | Measure of success |
|---|---|---|
| O1 | Move all shop data into a PostgreSQL database | App shows products loaded from Supabase, not from `app_data.dart` |
| O2 | Give the shop owner an Admin Dashboard | Admin can add a product with an image, and it appears in the phone app |
| O3 | Save and manage real orders | An order placed on the phone appears in the dashboard, admin updates its status, customer sees the new status |
| O4 | Accept one online payment method | A Stripe test card payment marks the order as Paid automatically |
| O5 | Deliver a clear, confident demo | A 7-minute demo following Section 21 without errors |

---

## 5. Scope

### 5.1 In Scope (we will build this)

**Database and backend**
- Supabase project with tables: `profiles`, `categories`, `products`, `orders`, `order_items`.
- Security rules (RLS) for customers and admins.
- Storage bucket for product images.
- Seed data: move the 7 existing categories and 38 existing products into the database.
- Two small Edge Functions for Stripe (create payment, verify payment).

**Admin Dashboard (Flutter Web)**
- Admin login (only accounts with role `admin` can enter).
- Overview page: total products, total orders, total revenue, pending orders.
- Categories: list, add, edit, hide/show, delete.
- Products: list, search, filter by category, add, edit, upload image, set price, stock, Popular, New, hide/show, delete.
- Orders: list, filter by status, view details, change order status.

**Customer App (existing Flutter app)**
- Real sign up and log in.
- Load categories and products from the database.
- Save orders to the database at checkout.
- Pay by card with Stripe (Test Mode). Keep Cash on Delivery as the second option.
- My Orders reads from the database and shows the status set by the admin.

### 5.2 Out of Scope (not in 3 days, mention as "future work" in the demo)

- Bakong KHQR live integration (waiting for API approval - see Section 8).
- Real money (Stripe Live Mode).
- Refunds from the dashboard.
- Push notifications.
- Discount codes, reviews and ratings.
- Saving cart and favorites in the database. (They are now remembered on the phone itself, per account - see Section 25.6. Syncing them between devices stays future work.)
- Multiple admin permission levels.
- Sales reports beyond the overview numbers and the 7-day revenue chart (Section 25.5).

Writing an Out of Scope list is normal in Business Analysis. It shows the lecturer you made deliberate decisions, not that you forgot things.

---

## 6. Stakeholders and User Roles

### 6.1 Stakeholders

| Stakeholder | Interest |
|---|---|
| Customer | Browse, buy and track orders easily on the phone |
| Shop Admin (owner/staff) | Manage catalogue and orders without a developer |
| Developer (you) | Deliver a working system in 3 days |
| Lecturer (evaluator) | Sees a complete, well-reasoned, working system |
| Payment provider (Stripe) | Handles card data securely |

### 6.2 User Roles in the system

| Role | Where they work | Can do |
|---|---|---|
| Guest | Phone app | Nothing until logged in (current app behaviour) |
| Customer | Phone app | Browse, favorite, cart, checkout, pay, view own orders |
| Admin | Admin web dashboard | Everything a customer can read, plus manage categories, products, orders |

The role is stored in the `profiles` table (`role` column = `customer` or `admin`). Every new sign up becomes `customer`. You make yourself `admin` by changing that one cell in the Supabase Table Editor.

---

## 7. Technology Decisions and Why

### 7.1 Options considered for database and backend

| Option | What you build | Effort in 3 days | PostgreSQL | Verdict |
|---|---|---|---|---|
| A. Supabase | Only tables + rules; API, auth, storage are ready | Low | Yes | **Chosen** |
| B. Own server (Node.js/Express or Laravel) + PostgreSQL | Whole API, login system, file upload, hosting | Very high | Yes | Too much for 3 days as a beginner |
| C. Firebase | Collections + rules | Low | No (NoSQL) | Good, but the project needs PostgreSQL, and SQL is better for orders and reports |
| D. Keep local data only | Nothing | None | No | Does not solve the admin requirement |

**Why Supabase wins:** it is PostgreSQL (a real, professional SQL database), it removes the need to write a backend server, it has an official Flutter package (`supabase_flutter`), and it has a free tier.

### 7.2 Options considered for the Admin Dashboard

| Option | Language to learn | Verdict |
|---|---|---|
| A. Flutter Web, same project, separate entry file | None new (Dart) | **Chosen** |
| B. Separate React / Next.js website | JavaScript, React | New language in 3 days, too risky |
| C. Admin screens hidden inside the phone app | None | Works, but a desk-style dashboard on a laptop looks far better in a demo |
| D. Use Supabase Table Editor as the "admin" | None | Not a real product, weak for grading |

**How option A works (updated):** there is only **one** starting file, `lib/main.dart`. After login, the user's `role` and the platform decide which screens open:

| Where the app runs | Customer logs in | Admin logs in |
|---|---|---|
| Android phone | Shop (MainPage) | Logged out again: "Admin accounts use the web dashboard" |
| Web browser (Chrome) | Shop (MainPage) | Admin Dashboard (AdminShell) |

The check uses Flutter's `kIsWeb` (true in a browser). We dropped the separate `main_admin.dart` because one entry file is simpler and both sides share the same login screen and Supabase connection.

How to run both at the same time (two separate processes, same project):
- **Customer app:** open the project in **Android Studio**, select the real Android phone (USB debugging on), press Run. Same as `flutter run -d <phone>`.
- **Admin dashboard:** in **VS Code**, run `flutter run -d chrome`. No `-t` flag is needed because the default `lib/main.dart` is correct.
- Start one, wait until it is running, then start the other (so they do not run `pub get` at the same moment).

### 7.3 State management

The current app uses global variables and `setState`. We will **keep this style** and add a `services` folder with functions that load data from Supabase. We will not introduce Provider, Riverpod or Bloc in 3 days. This keeps the code readable for you and consistent with what you already wrote.

### 7.4 Final technology stack

| Layer | Technology |
|---|---|
| Customer app | Flutter on a real Android phone, run from Android Studio |
| Admin dashboard | Same Flutter app on the web (Chrome), run from VS Code; admins only |
| Database | PostgreSQL on Supabase |
| Authentication | Supabase Auth (email + password) |
| Image storage | Supabase Storage (bucket `product-images`) |
| Backend logic | Supabase Edge Functions (TypeScript, small) |
| Payment | Stripe Checkout, Test Mode |
| Live updates | Supabase Realtime (tables `orders` and `products`) |
| Flutter packages | `supabase_flutter`, `url_launcher`, `image_picker` |

---

## 8. Payment Decision: Stripe vs Bakong

### 8.1 Comparison

| Factor | Stripe | Bakong (NBC API) |
|---|---|---|
| Can start today | Yes, Test Mode is instant after sign up | No, you are still waiting for API access approval |
| Test/sandbox mode | Yes, with test cards (4242 4242 4242 4242) | Depends on the access you are granted |
| Documentation quality | Very large, many Flutter examples | Smaller, fewer Flutter examples |
| Works on emulator demo | Yes | QR must be scanned by a real Bakong-enabled bank app |
| Local relevance in Cambodia | Low. Stripe does not offer live accounts for businesses registered in Cambodia | High. KHQR is the national standard |
| Risk for a 3-day deadline | Low | High (blocked on approval) |

Important note on Stripe and Cambodia: when you sign up, Stripe asks for a business country, and Cambodia is not a supported country for live payments. For a **school demo in Test Mode** this does not matter: Test Mode works without activating the account. Be honest about this in your presentation: "Stripe is used in Test Mode for the demo. For a real Cambodian launch, the plan is to switch to Bakong KHQR."

### 8.2 Recommendation

**Use Stripe (Test Mode) as the one payment method for this project.** Present Bakong KHQR as the planned production payment in your "Future Work" slide. This gives you a working demo now and shows the lecturer you understand the local market.

If Bakong access is approved before Day 3 and Stripe is already done, it can be added, but the project does not depend on it.

### 8.3 How the Stripe payment will work (Stripe Checkout)

We use **Stripe Checkout**: Stripe hosts the payment page, the app opens it, the customer types the test card, Stripe takes care of everything sensitive.

```
Customer taps "Pay with Card"
        |
        v
[1] App saves the order in the database
    payment_status = unpaid
        |
        v
[2] App calls Edge Function "create-checkout" with the order id
        |
        v
[3] Edge Function reads the order total FROM THE DATABASE
    (never trust a price sent from the phone),
    asks Stripe to create a Checkout Session using the SECRET key,
    saves the session id on the order, returns the payment page URL
        |
        v
[4] App opens the Stripe payment page in the browser
        |
        v
[5] Customer pays with test card 4242 4242 4242 4242
        |
        v
[6] Customer returns to the app, app calls Edge Function "verify-payment"
        |
        v
[7] Edge Function asks Stripe "is this session paid?"
    If yes: payment_status = paid, order_status = processing
        |
        v
[8] App shows Order Success. Admin dashboard shows the order as Paid.
```

Why this design:
- The Stripe secret key stays in the Edge Function, never in the app.
- The price comes from the database, so a hacker cannot pay $1 for a $4,999 laptop.
- Stripe Checkout needs much less Android setup than the in-app payment sheet, and it works in the emulator and in Chrome.

Practical details decided on Day 3:
- **Stripe stays inside the app (step 4-6):** on the phone the Stripe page is shown in an in-app WebView (`stripe_checkout_page.dart`, package `webview_flutter`), not in Chrome. Stripe's `success_url` / `cancel_url` point to our `payment-done` function; the app watches for that address, closes the Stripe screen by itself, and calls `verify-payment`. The customer then sees either Order Success (Paid) or "Payment Not Successful" with Try again / Pay later. In a web browser (no WebView) Stripe opens in a new tab and the customer taps "Check payment".
- **Currency:** product prices are in US dollars, so the Checkout Session charges in `usd`. The Stripe sandbox account is registered in Singapore (balance shown in SGD); Stripe converts automatically, and in Test Mode no real money moves.
- **Secret key location:** `STRIPE_SECRET_KEY` is stored in Supabase > Edge Functions > Secrets. It never appears in `lib/` or in git.

**Stripe webhook (built 31 Oct):** Stripe also calls our `stripe-webhook` Edge Function by itself when a payment succeeds, so the order is marked Paid even if the customer closes the app before step 6. The function only accepts messages signed with the webhook signing secret (`STRIPE_WEBHOOK_SECRET`, `whsec_...`), so nobody can fake a "paid" message. `verify-payment` and the webhook are two safety nets: whichever runs first marks the order paid, the other changes nothing.

```
Customer pays on Stripe ---> Stripe ---> stripe-webhook  (automatic, server to server)
          |                                    |
          v                                    v
  App calls verify-payment  ------------>  order: paid / processing
```

---

## 9. System Architecture

```
+---------------------------+         +---------------------------+
|   CUSTOMER APP (Flutter)  |         |  ADMIN DASHBOARD (Flutter |
|   Android phone/emulator  |         |  Web, runs in Chrome)     |
|                           |         |                           |
|  - Browse products        |         |  - Manage categories      |
|  - Cart, checkout         |         |  - Manage products+images |
|  - Pay, My Orders         |         |  - Manage orders          |
+-------------+-------------+         +-------------+-------------+
              |  supabase_flutter (anon key + user login)  |
              +---------------------+----------------------+
                                    |
                                    v
+-----------------------------------------------------------------+
|                         SUPABASE PROJECT                         |
|                                                                  |
|  Auth --------> who is logged in, and their role (profiles)      |
|                                                                  |
|  PostgreSQL --> categories, products, orders, order_items,       |
|                 profiles   (protected by RLS rules)              |
|                                                                  |
|  Storage -----> product-images bucket (public read)              |
|                                                                  |
|  Realtime ----> pushes order and stock changes to the app and    |
|                 dashboard the moment they happen (follows RLS)   |
|                                                                  |
|  Edge Functions -> create-checkout, verify-payment,              |
|                    payment-done, stripe-webhook                  |
|                    (hold the Stripe SECRET key)                  |
+--------------------------------+--------------------------------+
                                 |
                                 v
                    +-------------------------+
                    |   STRIPE (Test Mode)    |
                    |   Hosted Checkout page  |
                    |   + webhook to Supabase |
                    +-------------------------+
```

---

## 10. Data Model (Database Design)

### 10.1 Entity Relationship Diagram

```
 auth.users (managed by Supabase)
      | 1
      | 1
 profiles ----------------------+
  id (PK, = auth user id)       | 1
  full_name                     |
  email                         |
  role  (customer | admin)      |
                                | many
 categories                   orders
  id (PK)                       id (PK)
  name                          order_code (e.g. SP1001)
  icon_name                     user_id (FK -> profiles.id)
  sort_order                    customer_name, phone, address
  is_active                     total
      | 1                       payment_method (cod | card)
      |                         payment_status (unpaid | paid | failed)
      | many                    order_status (pending | processing |
 products                                     shipped | delivered | cancelled)
  id (PK)                       stripe_session_id
  category_id (FK)              created_at
  name, brand                          | 1
  price                                |
  stock                                | many
  image_url                     order_items
  specs (text[])                  id (PK)
  description                     order_id (FK -> orders.id)
  is_popular, is_new              product_id (FK -> products.id)
  is_active                       product_name   (copy at time of order)
  created_at       1 ------ many  unit_price     (copy at time of order)
                                  qty
```

### 10.2 Table definitions

**profiles** - one row per user account

| Column | Type | Rule | Notes |
|---|---|---|---|
| id | uuid | PK, = `auth.users.id` | Created automatically on sign up (database trigger) |
| full_name | text | | Shown in the app (replaces `userName`) |
| email | text | | |
| role | text | default `customer` | `customer` or `admin` |
| created_at | timestamptz | default now() | |

**categories**

| Column | Type | Rule | Notes |
|---|---|---|---|
| id | bigint | PK, auto | |
| name | text | required, unique | e.g. "Gaming Laptop" |
| icon_name | text | | e.g. `laptop_mac`. The app maps the text to a Flutter icon |
| sort_order | int | default 0 | Order shown on Home |
| is_active | boolean | default true | Hidden from the app when false |
| created_at | timestamptz | default now() | |

**products**

| Column | Type | Rule | Notes |
|---|---|---|---|
| id | bigint | PK, auto | |
| category_id | bigint | FK -> categories.id | |
| name | text | required | |
| brand | text | | |
| price | numeric(10,2) | required, >= 0 | Money is never stored as float in a database |
| stock | int | default 0, >= 0 | |
| image_url | text | | Full URL from Storage, or old `assets/...` path |
| specs | text[] | | List of spec lines, same as today |
| description | text | | |
| is_popular | boolean | default false | Shows in "Popular" on Home |
| is_new | boolean | default false | Shows in "New" on Home |
| is_active | boolean | default true | "Hide" instead of delete, so old orders stay valid |
| created_at | timestamptz | default now() | |

**orders**

| Column | Type | Rule | Notes |
|---|---|---|---|
| id | bigint | PK, auto | |
| order_code | text | unique | Friendly code like `SP1001` (same style as today) |
| user_id | uuid | FK -> profiles.id | Owner of the order |
| customer_name | text | required | |
| phone | text | required | |
| address | text | required | |
| total | numeric(10,2) | required | Calculated from order_items |
| payment_method | text | `cod` or `card` | |
| payment_status | text | default `unpaid` | `unpaid`, `paid`, `failed` |
| order_status | text | default `pending` | `pending`, `processing`, `shipped`, `delivered`, `cancelled` |
| stripe_session_id | text | | Filled for card payments |
| created_at | timestamptz | default now() | |

**order_items**

| Column | Type | Rule | Notes |
|---|---|---|---|
| id | bigint | PK, auto | |
| order_id | bigint | FK -> orders.id, delete with order | |
| product_id | bigint | FK -> products.id | |
| product_name | text | | Copied at order time |
| unit_price | numeric(10,2) | | Copied at order time |
| qty | int | > 0 | |

Why copy `product_name` and `unit_price` into `order_items`? If the admin changes the price of a laptop next week, the old receipt must still show what the customer actually paid. This is a standard e-commerce rule and a good point to explain to your lecturer.

### 10.3 Mapping old app fields to new database columns

| Old key in `app_data.dart` | New database column |
|---|---|
| `id` | `products.id` |
| `name` | `products.name` |
| `brand` | `products.brand` |
| `category` (text) | `products.category_id` (number, linked to `categories`) |
| `image` | `products.image_url` |
| `price` | `products.price` |
| `specs` | `products.specs` |
| `description` | `products.description` |
| `isPopular` | `products.is_popular` |
| `isNew` | `products.is_new` |
| (new) | `stock`, `is_active` |

The service layer will convert database rows back into the same map keys the screens already use (`isPopular`, `image`, `category`), so **most screen files will barely change**.

### 10.4 Order status lifecycle

```
                    (card paid via Stripe)
 pending  ----------------------------------->  processing
    |                                               |
    | (admin confirms COD order)                    | (admin ships)
    +---------------------------------------------> |
                                                    v
                                                 shipped
                                                    |
                                                    | (admin marks delivered)
                                                    v
                                                delivered

 pending or processing --(admin or failed payment)--> cancelled
```

### 10.5 Stock rules (`supabase/04_stock.sql`)

| When | What the database does |
|---|---|
| Customer places an order | `place_order()` saves the order **and** all its items in one transaction. Each item checks the stock and lowers it. |
| An item has too little stock | The whole order is refused with a clear message ("Only 2 left of ..."). Nothing is saved, no half-finished order. |
| Two customers buy the last item at the same moment | The product row is locked (`for update`) while it is checked, so only one of them gets it. |
| Product is hidden | The order is refused ("... is no longer available"). |
| Admin sets an order to `cancelled` | Its items go back into stock automatically. |
| Admin re-opens a cancelled order | The stock is taken again, or the change is refused if there is not enough. |

The app also checks the stock (Out of stock tag, + button stops at the stock), but that is only for a nicer experience. The database is the real guard, because the app can be modified.

Note: an unpaid card order keeps its stock reserved. If the customer never pays, the admin cancels it and the stock comes back.

---

## 11. Security Rules (RLS) in Plain Language

| Table | Read | Create | Update | Delete |
|---|---|---|---|---|
| categories | Everyone (active only in app) | Admin | Admin | Admin |
| products | Everyone (active only in app) | Admin | Admin (stock also changed by the order triggers) | Admin |
| profiles | Own row; admin reads all | Automatic on sign up | Own name only; admin all | No one |
| orders | Own orders; admin reads all | Logged-in customer, for themself (through `place_order()`) | Admin only (status). Customer may only cancel their own pending + unpaid order, through `cancel_my_order()`. Payment status only by Edge Function | No one |
| order_items | Items of own orders; admin all | Logged-in customer, for own order | No one | No one |
| Storage `product-images` | Everyone | Admin | Admin | Admin |

The Edge Functions use the secret service role key, which bypasses RLS. That is why only they can mark an order as `paid`. A customer cannot fake a payment from the app.

Orders are created through the database function `place_order()` (only logged-in users may call it). It runs as the customer, so all the rules above still apply. The stock is lowered by a trigger inside the database, so a customer can never change stock directly.

---

## 12. Functional Requirements

Priority: **M** = Must have (needed for the demo), **S** = Should have, **C** = Could have (only if time remains).

### 12.1 Authentication

| ID | Requirement | Priority |
|---|---|---|
| FR-AUTH-01 | Customer can sign up with full name, email, password | M |
| FR-AUTH-02 | Customer can log in and log out | M |
| FR-AUTH-03 | App remembers the login after restart | S |
| FR-AUTH-04 | Admin dashboard only allows users whose role is `admin` | M |
| FR-AUTH-06 | Logged-in user can change their password (current password checked first) | C (done) |
| FR-AUTH-07 | Forgot password: a 6-digit code by email, then a new password in the app | C (done) |
| FR-AUTH-05 | A non-admin who logs in on the web never reaches the dashboard: they get the shop (MainPage). An admin who logs in on the phone is logged out with "Admin accounts use the web dashboard". (Changed from "Access denied" because there is now one shared login, Section 7.2.) | M |

### 12.2 Admin - Overview

| ID | Requirement | Priority |
|---|---|---|
| FR-ADM-01 | Show total products, total categories, total orders | M |
| FR-ADM-02 | Show total revenue (sum of paid orders) | S |
| FR-ADM-03 | Show count of orders waiting (pending) | S |
| FR-ADM-04 | Show the 5 latest orders | C |
| FR-ADM-05 | Low-stock alert: a "Low stock" card with the number of shown products with stock 3 or less, and a "Running low" list. Clicking opens Products filtered to low stock | C (done) |
| FR-ADM-06 | Overview numbers update live (no Refresh) when orders or stock change | C (done) |
| FR-ADM-08 | Customers page: all accounts with role, join date, orders, money spent, last order; customer detail with their orders; "Send password reset email" (the admin never sees or sets a password) | C (done) |
| FR-ADM-07 | Revenue chart on the Overview: paid revenue per day for the last 7 days, with the 7-day total | C (done) |

### 12.3 Admin - Categories

| ID | Requirement | Priority |
|---|---|---|
| FR-CAT-01 | List all categories with product count | M |
| FR-CAT-02 | Add a category (name, icon from a fixed list, sort order) | M |
| FR-CAT-03 | Edit a category | M |
| FR-CAT-04 | Hide/show a category | S |
| FR-CAT-05 | Delete a category only if it has no products (show a message otherwise) | S |

### 12.4 Admin - Products

| ID | Requirement | Priority |
|---|---|---|
| FR-PRD-01 | List products in a table: image, name, category, price, stock, status | M |
| FR-PRD-02 | Search products by name | S |
| FR-PRD-03 | Filter products by category | S |
| FR-PRD-04 | Add a product: name, brand, category, price, stock, specs, description, Popular, New | M |
| FR-PRD-05 | Upload a product image from the computer | M |
| FR-PRD-06 | Edit any product field and replace its image | M |
| FR-PRD-07 | Hide/show a product (hidden products disappear from the app) | M |
| FR-PRD-08 | Delete a product (with confirmation) | S |
| FR-PRD-09 | Form validation: name required, price is a positive number | M |

### 12.5 Admin - Orders

| ID | Requirement | Priority |
|---|---|---|
| FR-ORD-01 | List orders: code, date, customer, total, payment method, payment status, order status | M |
| FR-ORD-02 | Filter orders by order status | S |
| FR-ORD-03 | View order detail with all items | M |
| FR-ORD-04 | Change order status (pending, processing, shipped, delivered, cancelled) | M |
| FR-ORD-05 | New orders and payments appear in the Orders table live. A green pop-up "New order SP... from ..." and a red count badge on the Orders menu tell the admin, on any page | C (done) |

### 12.6 Customer App

| ID | Requirement | Priority |
|---|---|---|
| FR-APP-01 | Home and Products load categories and products from the database | M |
| FR-APP-02 | Only active categories and products are shown | M |
| FR-APP-03 | Show a loading indicator while data loads, and an error message with Retry if offline | M |
| FR-APP-04 | Pull down to refresh products | S |
| FR-APP-05 | Checkout saves the order and its items to the database | M |
| FR-APP-06 | Customer can choose Cash on Delivery or Card (Stripe) | M |
| FR-APP-07 | Card payment opens Stripe Checkout and marks the order Paid on success | M |
| FR-APP-08 | My Orders lists the customer's own orders with live status from the database | M |
| FR-APP-09 | Profile shows the real name and email of the logged-in user | S |
| FR-APP-10 | Cannot add more than the available stock to cart. Out of stock products show a tag and cannot be bought. Stock goes down when an order is placed and back up when the admin cancels it | C (done) |
| FR-APP-11 | A card payment is marked Paid even if the customer closes the app on the Stripe page (Stripe webhook) | C (done) |
| FR-APP-12 | My Orders updates live when the admin changes a status, with a message like "Order SP1023 is now Shipped" | C (done) |
| FR-APP-13 | Cart and favorites are remembered after the app is closed (saved on the phone, per account) | C (done) |
| FR-APP-14 | Customer can cancel their own order while it is pending and unpaid; the stock goes back automatically | C (done) |

---

## 13. Non-Functional Requirements

| ID | Requirement |
|---|---|
| NFR-01 Security | No secret key in the Flutter code. All tables protected by RLS. |
| NFR-02 Data integrity | Prices stored as `numeric`. Order price is calculated on the server for Stripe. |
| NFR-03 Performance | Product list loads in under 3 seconds on normal Wi-Fi. Images compressed to under 300 KB. |
| NFR-04 Usability | Admin dashboard usable on a laptop screen (min width 1024 px). Clear success/error messages after every save. |
| NFR-05 Reliability | App does not crash when offline. It shows a message instead. |
| NFR-06 Maintainability | All database calls live in `lib/services/`. Screens do not call Supabase directly. |
| NFR-07 Consistency | Same red theme and font style as the current app, in both app and dashboard. |

---

## 14. User Stories and Acceptance Criteria

Format: As a [role], I want [goal], so that [reason]. Acceptance criteria use Given / When / Then.

**US-01 Add product (Admin)**
As an admin, I want to add a new product with a picture, so that customers can buy it without a new app release.
- Given I am logged in to the dashboard, when I fill the product form with a valid name, category, price and image and press Save, then the product appears in the products table and a "Product saved" message shows.
- Given the product is active, when a customer opens or refreshes the Products page on the phone, then the new product is visible with its image.
- Given I leave the name empty or enter a negative price, when I press Save, then I see a validation message and nothing is saved.

**US-02 Hide product (Admin)**
As an admin, I want to hide a product that is out of stock, so that customers do not order it.
- Given a product is active, when I switch it to hidden, then it disappears from the phone app after refresh, but still appears in old orders.

**US-03 Manage category (Admin)**
As an admin, I want to add a category such as "Gaming Chair", so that I can expand the shop.
- Given I add a category with an icon, when the customer refreshes Home, then the new category appears in the category row.

**US-04 Update order status (Admin)**
As an admin, I want to change an order's status, so that the customer knows the progress.
- Given an order is `processing`, when I change it to `shipped`, then the customer sees `Shipped` in My Orders after refresh.

**US-05 Sign up (Customer)**
As a new customer, I want to create an account, so that my orders are saved to me.
- Given I enter name, valid email and a password of 6+ characters, when I tap Sign Up, then I am logged in and see the Home page.

**US-06 Pay by card (Customer)**
As a customer, I want to pay by card, so that my order is confirmed immediately.
- Given my cart has items, when I choose Card and pay on Stripe with test card 4242 4242 4242 4242, then I see Order Success, and the order is `paid` in the dashboard.
- Given I cancel on the Stripe page, then the order stays `unpaid` and I see a message that payment was not completed.

**US-07 Cash on Delivery (Customer)**
As a customer, I want to pay cash on delivery.
- Given I choose Cash on Delivery, when I place the order, then the order is saved as `pending` / `unpaid` and appears in the dashboard.

**US-08 Track orders (Customer)**
As a customer, I want to see all my past orders and their status.
- Given I have placed orders, when I open My Orders, then I only see my own orders, newest first, with status.

**US-09 Stock (Customer and Admin)**
As a shop owner, I want the app to stop selling what I do not have, so that I never accept an order I cannot deliver.
- Given a product has stock 0, when a customer opens it, then it shows "Out of stock" and cannot be added to the cart.
- Given a product has stock 3, when the customer tries to add a 4th, then they see "Only 3 in stock" and the cart stays at 3.
- Given another customer bought the last items first, when I place my order, then I see "Only N left of ..." and nothing is saved.
- Given an order is placed, then the stock in the dashboard goes down; when the admin cancels the order, the stock goes back up.

**US-10 Payment safety net (Customer)**
As a customer, I want my payment to count even if I close the app on the Stripe page.
- Given I paid on Stripe and closed the app before returning, when the admin opens Orders, then my order is already Paid (set by the Stripe webhook).

---

## 15. Business Process Workflows

### 15.1 Workflow A - Admin adds a new product

```
Admin                        Dashboard                      Supabase
  |  open Products page          |                              |
  |----------------------------->| load products -------------->|
  |  click "Add Product"         |                              |
  |----------------------------->| show empty form              |
  |  fill fields, pick image     |                              |
  |----------------------------->| validate form                |
  |                              |   invalid -> show errors     |
  |  click Save                  |                              |
  |----------------------------->| upload image --------------->| Storage
  |                              |<---------- image URL --------|
  |                              | insert product row --------->| products
  |                              |<---------- ok ---------------|
  |<---- "Product saved" --------| refresh table                |
```

### 15.2 Workflow B - Customer buys a product (end to end)

```
1. Customer logs in
2. Browses Home / Products (data from database)
3. Opens product detail, taps Add to Cart (cart stays on phone, limited to the stock)
4. Opens Cart, taps Checkout
5. Fills name, phone, address
6. Database checks the stock (place_order):
     not enough -> "Only N left of ...", nothing saved, cart kept
     enough     -> order + items saved, stock lowered (payment unpaid, status pending)
7. Chooses payment:
     a) Cash on Delivery
          -> Order Success page
     b) Card (Stripe)
          -> Stripe Checkout opens
          -> success: verify (or webhook) -> payment paid, status processing -> Order Success
          -> cancel:  order stays unpaid -> message "Payment not completed"
7. Cart is cleared after the order is saved (also the copy saved on the phone)
8. Customer can see the order in My Orders (updates live)
9. While the order is still pending and unpaid, the customer may cancel it -> stock goes back
```

### 15.3 Workflow C - Order fulfillment (Admin)

```
New order arrives (pending or processing)
        |
        v
Admin opens Orders page, filters "pending"/"processing"
        |
        v
Admin opens order detail, checks items and address
        |
        +-- COD order: set status -> processing (confirmed)
        |
        v
Admin packs and ships -> set status "shipped"
        |
        v
Delivered -> set status "delivered"
        |
        v
Customer sees each status change in My Orders
```

---

## 16. Admin Dashboard Screen Specification

### 16.1 Layout

```
+----------------------------------------------------------------+
| 2YN Specter Admin                               admin@...  [Logout] |
+--------------+-------------------------------------------------+
|  Overview    |                                                 |
|  Categories  |            (selected page content)              |
|  Products    |                                                 |
|  Orders      |                                                 |
+--------------+-------------------------------------------------+
```
Left side menu (`NavigationRail`), page content on the right. Same red color seed as the phone app.

### 16.2 Screens

| Screen | Content | Actions |
|---|---|---|
| Admin Login | Email, password, Login button | Login; reject non-admin |
| Overview | 4 number cards: Products, Categories, Orders, Revenue. Latest orders list | Click a card to go to its page |
| Categories | Table: icon, name, product count, sort order, active switch | Add, Edit (dialog), Delete |
| Products | Search box, category dropdown, table: image, name, category, price, stock, popular, new, active | Add, Edit, Delete, toggle active |
| Product Form | Image preview + Upload button, name, brand, category dropdown, price, stock, specs (one per line), description, Popular/New/Active switches | Save, Cancel |
| Orders | Status filter chips, table: code, date, customer, total, method, payment, status | Open detail |
| Order Detail | Customer info, item list with qty and price, total, payment info, status dropdown | Update status |

---

## 17. Changes to the App (file by file)

The first table is the original plan (all done). The second lists what was added for Stripe on Day 3 and after the plan.

| File | Change |
|---|---|
| `pubspec.yaml` | Add `supabase_flutter`, `url_launcher`, `image_picker` (later also `webview_flutter`, `shared_preferences`) |
| `lib/main.dart` | Initialise Supabase before `runApp`. Open Home if already logged in |
| `lib/data/app_data.dart` | Remove hard-coded products/categories. Keep cart, favorites and helper functions. Products and categories become lists filled from the database |
| `lib/views/login_page.dart` | Use Supabase Auth. Add link to Sign Up |
| `lib/views/signup_page.dart` | New screen |
| `lib/views/home_page.dart`, `product_page.dart` | Load data with a loading spinner and error/Retry |
| `lib/widgets/product_card.dart`, `detail_page.dart` | Show image from network URL, fall back to asset for old products |
| `lib/views/checkout_page.dart` | Save order to database; Card option starts Stripe flow |
| `lib/views/my_orders_page.dart` | Read orders from database, show status badge |
| `lib/views/profile_page.dart` | Real name/email, real logout |

**Added on Day 3 (Stripe) and after the plan (Section 25):**

| File | Change |
|---|---|
| `lib/services/order_service.dart` | Orders saved through `place_order()` (one transaction, stock checked); `cancelMyOrder()`; readable stock error messages; `createdAt` for the chart |
| `lib/services/realtime_service.dart` (new) | `watchTable`, `watchMyOrders`, `watchNewOrders`, `stopWatching` |
| `lib/services/local_storage_service.dart` (new) | Saves cart and favorite ids on the phone, per account |
| `lib/services/payment_service.dart` (new) | Calls the Stripe Edge Functions; the app never talks to Stripe directly |
| `lib/data/app_data.dart` | `canStillAdd`, `qtyInCart`, `lowStockLimit`, save / restore cart, fresh products after every load |
| `lib/services/auth_service.dart` | Remembers `userId`; logout empties the shop lists so the next user's cart is restored |
| `lib/views/detail_page.dart`, `widgets/product_card.dart`, `views/cart_page.dart` | Stock labels, + button limited by stock, "Out of stock" tag, cart saved after each change |
| `lib/views/checkout_page.dart` | Shows "Only N left of ..." from the database, reloads stock, opens the payment page for card orders |
| `lib/views/payment_page.dart`, `stripe_checkout_page.dart` (new) | Stripe page inside the app (WebView), verify on return, Try again / Pay later |
| `lib/views/my_orders_page.dart` | Live status with messages, Pay now, Cancel order |
| `lib/admin/admin_shell.dart` | New-order pop-up and badge, opens Products with the low-stock filter |
| `lib/admin/overview_page.dart` | Live numbers, 7-day revenue chart, low-stock card and "Running low" list |
| `lib/admin/products_page.dart`, `orders_page.dart` | Live updates; stock badges and "Low stock only" filter |
| `lib/admin/order_detail_page.dart` | "Its items are back in stock" message on cancel |
| `lib/admin/admin_widgets.dart` | `buildStockBadge`, `isLowStock` |

Image strategy: the 38 existing products keep their `assets/...` paths at first (they still work because the images are inside the app). New products added by the admin use a Storage URL. The image widget checks: if the path starts with `http`, load from the network, otherwise load from assets. Later we can upload the old images too.

---

## 18. Folder and File Structure (final)

```
su35_ecommerce_app_v1/
  README.md                     project overview + setup (start here)
  assets/icon/                  app icon source (app_icon.png + adaptive foreground)
  android/app/build.gradle.kts  application id + release signing
  android/key.properties        signing passwords - NOT in git (each developer creates it)
  docs/
    PROJECT_PLAN.md             <- this document
  supabase/                     run the SQL files in this order
    01_schema.sql               tables, trigger for profiles, price + total triggers
    02_policies.sql             RLS rules and storage rules
    03_seed.sql                 7 categories + 38 products
    04_stock.sql                place_order(), stock check + decrease, restock on cancel
    05_realtime.sql             switch on Realtime for orders and products
    06_customer_cancel.sql      cancel_my_order(): customer cancels own pending + unpaid order
    functions/                  Edge Functions (all deployed with Verify JWT OFF)
      create-checkout/index.ts  Stripe: create payment page (price from the database)
      verify-payment/index.ts   Stripe: confirm payment when the customer returns
      payment-done/index.ts     "Go back to the app" page after Stripe
      stripe-webhook/index.ts   Stripe calls this by itself when a payment succeeds
  lib/
    main.dart                   the only start file (phone = shop, web + admin = dashboard)
    core/
      supabase_config.dart      project URL + publishable key (public)
      app_icons.dart            text name -> Flutter icon map
    data/
      app_data.dart             shared state: products, cart, favorites, stock helpers
    services/                   ALL database calls (screens never call Supabase directly)
      auth_service.dart         sign up, login, logout, profile + role
      category_service.dart     categories (admin: add, edit, hide, delete)
      product_service.dart      products (admin: add, edit, hide, delete)
      storage_service.dart      product image upload
      order_service.dart        place_order, my orders, cancel, admin order status
      payment_service.dart      Stripe through the Edge Functions
      realtime_service.dart     live updates: watchTable, watchMyOrders, watchNewOrders
      local_storage_service.dart  remembers cart + favorites on the phone
      customer_service.dart     admin: list of all accounts (profiles)
    views/                      customer screens
      login_page.dart           one login for customers and admins
      signup_page.dart
      main_page.dart            bottom tabs: Home, Products, Favorite, Profile
      home_page.dart
      product_page.dart
      detail_page.dart
      favorite_page.dart
      cart_page.dart
      checkout_page.dart
      payment_page.dart         card payment: open Stripe, check the result
      stripe_checkout_page.dart Stripe page inside the app (WebView)
      order_success_page.dart
      my_orders_page.dart       live status, Pay now, Cancel order
      profile_page.dart         includes Change Password
      change_password_page.dart
      forgot_password_page.dart 6-digit code from the email, then a new password
    widgets/
      product_card.dart         card with Out of stock tag
      product_image.dart        network-or-asset image
      status_badge.dart         coloured order/payment status label
    admin/                      admin dashboard (web)
      admin_shell.dart          side menu, new-order pop-up and badge
      admin_widgets.dart        shared widgets: header, card, errors, stock badge
      overview_page.dart        numbers, revenue chart, latest orders, low stock
      categories_page.dart
      products_page.dart        table, search, filters, stock badges
      product_form_page.dart    add / edit with image upload
      orders_page.dart          live order table with status filter
      order_detail_page.dart    items, customer, change status, mark paid
      customers_page.dart       all accounts, orders, money spent, password reset email
      customer_detail_page.dart one customer + their orders
```

---

## 19. 3-Day Implementation Plan

Working assumption: about 8 focused hours per day. Each day ends with a **checkpoint**. Do not move to the next day's work until the checkpoint passes. If a day runs late, cut items marked S or C, never M.

Work is split into two kinds of tasks:
- **Setup / test:** create the accounts, configure Supabase and Stripe, run the app on the devices, test and note every error exactly.
- **Code:** write the SQL, Dart and TypeScript, comment each file, and fix the errors found in testing.

### Day 0 - Today (1 to 2 hours): Preparation

| # | Task | Owner | Done when |
|---|---|---|---|
| 0.1 | Back up the project folder (copy it, or `git init` and first commit) | Setup | A copy exists |
| 0.2 | Create a Supabase account and a new project (region: Singapore) | Setup | Project dashboard opens |
| 0.3 | Save the database password somewhere safe | Setup | Written down |
| 0.4 | Create a Stripe account, stay in Test Mode | Setup | Test API keys visible |
| 0.5 | Confirm `flutter run` and `flutter run -d chrome` both work | Setup | Both start |
| 0.6 | Read Sections 3, 8 and 10 of this document | Setup | Questions noted |

### Day 1: Database and connecting the customer app

| # | Task | Time | Output |
|---|---|---|---|
| 1.1 | Run `01_schema.sql` in Supabase SQL Editor | 0.5 h | Tables visible in Table Editor |
| 1.2 | Run `02_policies.sql` (RLS + storage bucket) | 0.5 h | RLS enabled on all tables |
| 1.3 | Run `03_seed.sql` (existing 7 categories, 38 products) | 0.5 h | Data visible in Table Editor |
| 1.4 | Add Flutter packages, create `supabase_config.dart`, init in `main.dart` | 0.5 h | App starts without error |
| 1.5 | Write `category_service.dart` and `product_service.dart` | 1 h | Functions return data |
| 1.6 | Update Home, Products, Detail, Product Card to use database data + loading/error | 2 h | App looks the same as before, but data comes from Supabase |
| 1.7 | Sign up / Login / Logout with Supabase Auth, `profiles` trigger | 1.5 h | New user can sign up and log in |
| 1.8 | Make your own account `admin` in Table Editor | 5 min | role = admin |
| 1.9 | Learning review: walk through the code | 0.5 h | The data flow can be explained |

**Checkpoint Day 1:** change a product price in the Supabase Table Editor, pull to refresh on the phone, the new price appears. A new user can sign up.

### Day 2: Admin Dashboard and real orders

| # | Task | Time | Output |
|---|---|---|---|
| 2.1 | Role check in `main.dart` / `login_page.dart` (admin + web = dashboard), `admin_shell.dart` side menu | 1 h | Dashboard opens in Chrome, admin blocked on phone |
| 2.2 | Categories page: list, add, edit, hide, delete | 1.5 h | FR-CAT done |
| 2.3 | Products page: table, search, filter | 1 h | FR-PRD-01..03 |
| 2.4 | Product form with image upload to Storage | 2 h | FR-PRD-04..09 |
| 2.5 | Checkout saves order + order_items to the database (COD) | 1 h | Order rows appear |
| 2.6 | My Orders reads from the database | 0.5 h | Customer sees own orders |
| 2.7 | Orders page + Order detail + status update; Overview cards | 1 h | FR-ORD, FR-ADM |

**Checkpoint Day 2:** add a product with an image in the dashboard, it appears on the phone. Place a COD order on the phone, it appears in the dashboard. Change it to Shipped, the phone shows Shipped.

### Day 3: Stripe payment, testing, demo preparation

| # | Task | Time | Output |
|---|---|---|---|
| 3.1 | Save Stripe secret key as a Supabase secret | 15 min | Secret stored, not in code |
| 3.2 | Create and deploy `create-checkout` Edge Function | 1 h | Returns a Stripe URL |
| 3.3 | Create and deploy `verify-payment` Edge Function | 45 min | Marks order paid |
| 3.4 | Checkout "Card" option: open Stripe, verify on return, handle cancel | 1.5 h | US-06 passes |
| 3.5 | Run the full test plan (Section 20), fix bugs | 2 h | All M tests pass |
| 3.6 | Prepare demo data: clean test orders, nice product images | 0.5 h | Clean dashboard |
| 3.7 | Rehearse the demo script twice, record a backup video | 1 h | Video saved |
| 3.8 | Optional: Stripe webhook, stock check, overview chart | if time | C items |

**Checkpoint Day 3:** full demo script runs from start to finish twice without errors. Backup video recorded.

### 19.1 Current status and step by step (final, 3 November 2026)

Done: everything in Day 1, Day 2 and the Stripe card payment. On 31 October the two remaining "Could have" items were also built: stock control (FR-APP-10) and the Stripe webhook (FR-APP-11). On 3 November live updates (Supabase Realtime) and the low-stock alert were added (FR-ADM-05, FR-ADM-06, FR-ORD-05, FR-APP-12). Later on 3 November three optional extras were added: revenue chart (FR-ADM-07), remembered cart (FR-APP-13) and customer cancel (FR-APP-14). All extras are explained in Section 25. All code is committed and pushed (last commit `34488a2`). Remaining: step H, demo preparation.

| Step | Type | What | Done when |
|---|---|---|---|
| A | Setup | Fix git on the new laptop (`git config --global --add safe.directory ...`) and commit | Done |
| B | Setup | Stripe sandbox: copy the **secret** key (`sk_test_...`) | Done |
| C | Setup | Supabase > Edge Functions > Secrets: add `STRIPE_SECRET_KEY` | Done (30 Oct) |
| D | Code | Write `create-checkout`, `verify-payment` and `payment-done` (in `supabase/functions/`) | Done |
| E | Setup | Supabase > Edge Functions > Deploy new function > Via Editor: paste each file, turn **Verify JWT OFF**, deploy | Done |
| F | Code | Add `url_launcher`, `payment_service.dart`, `payment_page.dart`, card flow in checkout, "Pay now" in My Orders | Done, `flutter analyze` clean |
| G | Setup | Run on phone + dashboard; card payment tested | Done (31 Oct) |
| I | Code | Stock control: `04_stock.sql`, stock in product card / detail / cart, error messages at checkout, restock on cancel | Done, `flutter analyze` clean, SQL tested on a local PostgreSQL (16 checks passed) |
| J | Code | `stripe-webhook` Edge Function with Stripe signature check | Done, signature check tested (6 checks passed) |
| K | Setup | Supabase > SQL Editor: paste and run `supabase/04_stock.sql` (once) | Done |
| L | Setup | Deploy `stripe-webhook` (Verify JWT **OFF**). Stripe > Developers > Webhooks > Add endpoint: URL `https://<project>.supabase.co/functions/v1/stripe-webhook`, events `checkout.session.completed` and `checkout.session.async_payment_succeeded`. Copy the **Signing secret** (`whsec_...`) into Supabase secret `STRIPE_WEBHOOK_SECRET` | Done |
| M | Code | Live updates: `realtime_service.dart`, live Orders / Overview / Products / My Orders, new-order pop-up and badge | Done, `flutter analyze` clean |
| N | Code | Low-stock alert: Overview card + "Running low" list, stock badges and "Low stock only" filter in Products | Done, `flutter analyze` clean |
| O | Setup | Supabase > SQL Editor: paste and run `supabase/05_realtime.sql` (once). Check: Database > Publications > `supabase_realtime` lists `orders` and `products` | Done |
| P | Code | Revenue chart, remembered cart (`local_storage_service.dart`), customer cancel (`06_customer_cancel.sql`, button in My Orders) | Done, `flutter analyze` clean, cancel SQL tested (9 checks), cart memory tested (3 tests) |
| Q | Setup | Supabase > SQL Editor: paste and run `supabase/06_customer_cancel.sql` (once). Then `flutter pub get` (new package `shared_preferences`) and a full restart of the app | Done |
| R | Code | App icon (`icons_launcher`), app name "2YN Specter", application id `com.twoyn.specter`, release signing in `build.gradle.kts` | Done, release APK builds |
| S | Setup | Create the upload keystore and `android/key.properties` (Section 25.11) | Done, APK signer is the project key (checked with `apksigner`) |
| H | Test | Full test plan (Section 20, incl. T-18 to T-31), clean demo data, rehearse, record backup video | Checkpoint passes |

### Cut list if you fall behind (cut from the top)

1. Overview chart / latest orders (C) - built
2. Stock limit in cart (C) - built
3. Stripe webhook (C) - built
4. Category delete protection (S) - built
5. Product search and filter (S) - built
6. Remember login after restart (S) - built

Never cut: database, admin product add with image, orders saved and status updated, Stripe test payment.

---

## 20. Testing Plan

| ID | Test | Steps | Expected result |
|---|---|---|---|
| T-01 | Sign up | Sign up with new email | Logged in, Home shows, profile row created with role customer |
| T-02 | Wrong password | Log in with wrong password | Error message, stays on login |
| T-03 | Products load | Open Home and Products | 38 seeded products and 7 categories appear |
| T-04 | Offline | Turn off Wi-Fi, open app | Error message with Retry, no crash |
| T-05 | Admin access | (a) Log in on the web (Chrome) as a customer. (b) Log in on the phone as admin | (a) Shop opens, never the dashboard. (b) Logged out with "Admin accounts use the web dashboard" |
| T-06 | Add category | Add "Gaming Chair" | Appears in dashboard and on phone Home |
| T-07 | Add product with image | Add product, upload image | Appears on phone with image |
| T-08 | Validation | Save product with empty name / price -5 | Error shown, nothing saved |
| T-09 | Hide product | Toggle a product hidden | Disappears from phone after refresh |
| T-10 | Edit price | Change price in dashboard | Phone shows new price; old orders keep old price |
| T-11 | COD order | Checkout with Cash on Delivery | Order in dashboard, pending/unpaid |
| T-12 | Card success | Pay with 4242 4242 4242 4242, any future date, any CVC | Order paid/processing; payment visible in Stripe dashboard |
| T-13 | Card declined | Pay with 4000 0000 0000 0002 | Stripe shows decline, order stays unpaid |
| T-14 | Card cancel | Press back on Stripe page | Order unpaid, message shown |
| T-15 | Status update | Admin sets Shipped | Customer sees Shipped |
| T-16 | Privacy | Customer B opens My Orders | Does not see Customer A's orders |
| T-17 | Security | Search the Flutter code for `sk_test` | Not found anywhere in `lib/` |
| T-18 | Out of stock | Admin sets a product's stock to 0, phone refreshes | Card shows "Out of stock" tag; detail shows "Out of Stock" grey button; cannot add to cart |
| T-19 | Stock limit | Product with stock 3: add 3, then press + again (detail and cart) | Message "Only 3 in stock", quantity stays 3 |
| T-20 | Stock goes down | Note a product's stock in the dashboard, order 2 of it on the phone | Dashboard stock is 2 lower |
| T-21 | Sold while in cart | Put 2 in the cart, then admin sets stock to 1, then Place Order | "Only 1 left of ... Please lower the quantity", no order saved, cart shows the warning |
| T-22 | Cancel restocks | Admin sets that order to Cancelled | Message "Its items are back in stock"; dashboard stock back up by 2 |
| T-23 | Webhook | Pay by card, then close the app on the Stripe success page (before it returns) | Order already Paid / Processing in the dashboard; Stripe > Webhooks shows the event with 200 OK |
| T-24 | Live new order | Dashboard open on Overview (do not touch it). Place a COD order on the phone | Within about 1 second: green pop-up "New order SP... from ...", red badge on Orders, Orders and Pending numbers go up, order at the top of Latest orders |
| T-25 | Live status | Phone open on My Orders. Admin changes that order to Shipped | Within about 1 second the phone shows Shipped and the message "Order SP... is now Shipped" |
| T-26 | Live stock | Dashboard open on Products. Order 1 item on the phone | That product's stock goes down by 1 without pressing Refresh |
| T-27 | Low stock | Admin sets a product's stock to 2 | Overview: Low stock card counts it, "Running low" lists it with an orange "Low (2)" badge. Click the card: Products opens with "Low stock only" on. Stock 0 shows a red "Out (0)" badge |
| T-28 | Revenue chart | Dashboard on Overview. Pay a card order on the phone (or Mark as paid on a COD order) | Today's bar (strong red, right side) grows by itself and the 7-day total goes up. Days without paid orders show "-" and a thin line |
| T-29 | Remember cart | Add 2 products to the cart and 1 to favorites. Close the app completely (swipe it away), open it again | Same cart (same quantities) and favorites are back. Log out and in as another customer: their own cart, not the first one |
| T-30 | Customer cancel | Place a COD order of 2 items, note the stock. In My Orders tap "Cancel order", confirm | Status Cancelled, message "Order ... cancelled", stock back up by 2 in the dashboard (live). The button is not shown for processing, shipped or paid orders |
| T-32 | Change password | Profile > Change Password: wrong current password, then a correct one with a new password typed twice | Wrong: "Your current password is not correct." Correct: "Password changed"; log out and in with the new password works, the old one does not |
| T-33 | Forgot password | Login > Forgot password? > email > Send Code. Type the code from the email and a new password | "Password changed. Please log in with your new password." Login with the new password works. A wrong code shows "The code is wrong or has expired" |
| T-34 | Customers page | Dashboard > Customers | All accounts listed with role, joined date, order count, money spent (paid only), last order; search works; clicking a row shows that customer's orders |
| T-35 | Admin password help | Customers > a customer > Send password reset email > Send email | "Reset email sent to ..."; the customer receives a code and continues as in T-33 |
| T-36 | Release APK | `flutter build apk --release --split-per-abi`, install `app-arm64-v8a-release.apk` on the phone | Home screen shows "2YN Specter" with the app icon; login, products, cart, COD and card payment, live status and forgot password all work |
| T-37 | Release signature | `apksigner verify --print-certs` on the APK | The signer is the project key, not `CN=Android Debug` |
| T-31 | Cancel refused | Open My Orders on the phone, then the admin sets that order to Processing, then (before the screen updates) tap Cancel | Message "This order is already processing and cannot be cancelled."; status shows Processing |

---

## 21. Demo Script for the Lecturer (about 7 minutes)

Setup before the demo: laptop with Chrome (dashboard, started from VS Code) on one side, the real Android phone (started from Android Studio, screen mirrored) on the other side. Both logged in. Supabase project opened once in the morning (free projects pause after a period of no activity). Backup video ready.

| Time | Show | Say (key message) |
|---|---|---|
| 0:00 | Title slide / architecture diagram (Section 9) | "2YN Specter is a mobile shop with a separate admin dashboard, both connected to one PostgreSQL database on Supabase." |
| 0:45 | Phone: sign up a new customer, browse Home | "Accounts are real, managed by Supabase Auth. Products come from the database." |
| 1:45 | Dashboard: log in as admin, Overview | "Only users with the admin role can open this dashboard. This is enforced in the database itself with Row Level Security." |
| 2:30 | Dashboard: add a new product with an image | "The image goes to Supabase Storage, the product to PostgreSQL." |
| 3:15 | Phone: refresh, new product appears, open it | "No app update was needed. This is the main business value." |
| 3:45 | Phone: add to cart, checkout, choose Card | "We use Stripe in Test Mode. The app never sees the card number." |
| 4:30 | Stripe page: pay with 4242 card, return to app | "The price is calculated on the server, so the customer cannot change it." |
| 5:15 | Dashboard (untouched): the "New order" pop-up has already appeared, order shows Paid, stock went down. Change status to Shipped | "Nobody pressed Refresh. The database pushes changes to the dashboard live with Supabase Realtime." |
| 5:45 | Phone: My Orders switches to Shipped by itself, with a message | "Customer and admin are always in sync, in real time." |
| 6:00 | Dashboard Overview: revenue chart (today's bar just grew), Low stock card and Running low list | "The owner sees today's sales and which products need new stock at a glance." |
| 6:15 | Supabase Table Editor and Stripe dashboard (quick) | "Here is the real data and the real test payment." |
| 6:45 | Future work slide | "Next: Bakong KHQR for the Cambodian market, push notifications, sales reports." |

Likely lecturer questions and short answers:

| Question | Answer |
|---|---|
| Why Supabase and not your own backend? | It is real PostgreSQL with auto-generated API, auth and storage, so I could focus on features and security rules in a short timeline. |
| How is the admin protected? | A `role` column in `profiles` and RLS policies in the database. Even if someone edits the app, the database refuses non-admin writes. |
| Can a user change the price before paying? | No. The Edge Function reads the total from the database and creates the Stripe session on the server. |
| Why Stripe and not Bakong? | Bakong API access was still pending. Stripe Test Mode let me build and prove the payment flow. The payment code is isolated in `payment_service.dart` and the Edge Functions, so Bakong can replace it later. |
| What happens if the product price changes after an order? | `order_items` stores the name and price at the time of the order, so history is correct. |
| Why hide instead of delete products? | Old orders reference the product. Hiding keeps history safe. |
| What if two people buy the last item at the same time? | The database locks the product row while it checks the stock, so only one order gets it. The other customer sees "Out of stock" and nothing is saved for them. |
| Can a customer cancel an order they already paid? | No. The database function `cancel_my_order()` only allows pending and unpaid orders of that customer. A paid order needs a refund, so only the shop can cancel it. |
| Where is the cart saved? | On the phone (shared_preferences), one copy per account. Only product ids and quantities are saved; price and stock are always loaded fresh from the database, so an old saved price can never be used. |
| How does the dashboard update without refresh? | Supabase Realtime: the database sends every change of the `orders` and `products` tables to the open apps over a WebSocket. It follows the same RLS rules, so a customer only receives their own orders. |
| What if the customer closes the app right after paying? | Stripe calls our `stripe-webhook` function directly, so the order is still marked Paid. The webhook checks Stripe's signature, so it cannot be faked. |

---

## 22. Risks and Mitigations

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Learning curve slows Day 1 | Medium | High | Follow the day plan strictly; every file is commented |
| Supabase email confirmation blocks sign up | High | Medium | Turn off "Confirm email" in Supabase Auth settings for the demo |
| Android emulator cannot load images/network | Low | Medium | Check `INTERNET` permission in AndroidManifest; test on Day 1 |
| Stripe sign-up asks for country (Cambodia not listed) | High | Medium | Test Mode works without activation; explain it in the demo |
| Bakong approval never arrives | High | Low | Bakong is out of scope; Future Work only |
| Secret key accidentally in Flutter code | Low | High | Test T-17; keys only in Supabase secrets |
| No internet in the classroom | Medium | High | Phone hotspot + recorded backup video |
| Supabase free project paused before demo | Medium | High | Open the dashboard on the morning of the demo |
| Large images make the app slow | Medium | Low | Resize images to max 800 px before upload |
| Running out of time | Medium | High | Use the cut list in Section 19 |

---

## 23. Prerequisites

1. A backup copy of the project folder (or a git repository).
2. A Supabase project (region: Singapore). The app needs only the Project URL and the **anon / publishable** key (public). The service role key and the database password are never put in the code.
3. A Stripe account in Test Mode. The **secret** test key goes only into Supabase Edge Function secrets. The publishable key is not needed for Stripe Checkout.
4. The demo device chosen (emulator or real Android phone).
5. An email address for the admin account.

---

## 24. Glossary

| Term | Meaning |
|---|---|
| API | A set of URLs an app calls to read or write data |
| Anon key | Public Supabase key used by the app; limited by RLS |
| Auth | The system that handles sign up, login and who is logged in |
| Bucket | A folder in Supabase Storage |
| CRUD | Create, Read, Update, Delete - the four basic data actions |
| Checkout Session | A one-time Stripe payment page created for one order |
| Edge Function | Small server code hosted by Supabase, used for secret work |
| ERD | Entity Relationship Diagram - a picture of tables and their links |
| FK (Foreign Key) | A column that points to a row in another table |
| PK (Primary Key) | The unique id of a row |
| KHQR | Cambodia's national QR payment standard, used by Bakong |
| PostgreSQL | A popular, free, professional SQL database |
| RLS | Row Level Security - database rules for who can see/change which rows |
| Seed data | Starting data loaded into a new database |
| Service role key | Secret Supabase key that bypasses RLS; server only |
| Test Mode | Stripe sandbox using fake cards and no real money |
| Webhook | A URL that another service (Stripe) calls automatically when something happens |
| Realtime | Supabase feature that pushes database changes to open apps the moment they happen |
| RPC / database function | A function stored in the database that the app calls by name (`place_order`, `cancel_my_order`) |
| Trigger | Database code that runs by itself when a row is inserted or updated (e.g. lowering stock) |
| shared_preferences | Flutter package that saves small data on the phone itself |

---

## 25. Features Added After the Original Plan

The original plan (Sections 1-24) was completed on Day 3. These seven extras were added afterwards, between 31 October and 3 November 2026. Each one is small, builds on what was already there, and is protected by the database, not only by the app.

### 25.1 Stock control (31 Oct)

| | |
|---|---|
| What the user sees | "In stock (8)" / "Only 2 left" / "Out of stock" on the product page; an "Out of stock" tag on product cards; the + button stops at the stock; checkout shows "Only N left of ..." if someone else bought it first |
| How it works | The app calls the database function `place_order()`, which saves the order and its items in **one transaction**. A trigger on each item locks the product row, checks the stock and lowers it. If any item is short, the whole order is refused and nothing is saved. When an order is cancelled, another trigger puts the stock back |
| Files | `supabase/04_stock.sql`, `lib/services/order_service.dart`, `lib/data/app_data.dart` (`canStillAdd`, `qtyInCart`), `detail_page.dart`, `product_card.dart`, `cart_page.dart`, `checkout_page.dart` |
| Tests | T-18 to T-22. SQL tested on a local PostgreSQL: 16 checks passed |

### 25.2 Stripe webhook (31 Oct)

| | |
|---|---|
| What the user sees | Nothing new - the order is Paid even if the customer closes the app on the Stripe page |
| How it works | Stripe calls the Edge Function `stripe-webhook` directly after a payment. It only accepts messages signed with `STRIPE_WEBHOOK_SECRET` (HMAC-SHA256 signature, at most 5 minutes old), so a fake "paid" message is refused. It works together with `verify-payment`: whichever runs first marks the order paid |
| Files | `supabase/functions/stripe-webhook/index.ts` |
| Setup | Deploy with Verify JWT OFF. Stripe > Developers > Webhooks > endpoint `.../functions/v1/stripe-webhook`, events `checkout.session.completed` and `checkout.session.async_payment_succeeded`. Signing secret into the Supabase secret `STRIPE_WEBHOOK_SECRET` |
| Tests | T-23. Signature check tested: 6 checks passed |

### 25.3 Live updates with Supabase Realtime (3 Nov)

| | |
|---|---|
| What the user sees | Dashboard: green pop-up "New order SP... from ..." on any page, red count badge on Orders, and Orders / Overview / Products update by themselves. Phone: My Orders changes by itself with "Order SP... is now Shipped" or "Payment received for order SP..." |
| How it works | `05_realtime.sql` adds `orders` and `products` to the `supabase_realtime` publication. Pages subscribe with `watchTable()` and reload quietly (no spinner) when a change arrives. One order causes several events, so events within 0.5 s are grouped into one reload. Realtime follows the RLS rules: a customer only receives their own orders |
| Files | `supabase/05_realtime.sql`, `lib/services/realtime_service.dart`, `admin_shell.dart`, `orders_page.dart`, `overview_page.dart`, `products_page.dart`, `my_orders_page.dart` |
| Tests | T-24 to T-26 |

### 25.4 Low-stock alert (3 Nov)

| | |
|---|---|
| What the user sees | Overview: a "Low stock" card with a count and a "Running low" list (picture, category, badge). Products: orange "Low (2)" / red "Out (0)" badges and a "Low stock only" filter. Clicking the card opens Products with the filter on |
| How it works | One shared limit, `lowStockLimit = 3` in `app_data.dart`, also used by the phone's "Only N left". Hidden products are not counted |
| Files | `lib/data/app_data.dart`, `lib/admin/admin_widgets.dart` (`buildStockBadge`, `isLowStock`), `overview_page.dart`, `products_page.dart`, `admin_shell.dart` |
| Tests | T-27 |

### 25.5 Revenue chart (3 Nov)

| | |
|---|---|
| What the user sees | Overview: a bar chart "Revenue - last 7 days" with the 7-day total. Today's bar is strong red; each bar shows a short amount ($850, $5.0k), the weekday and the date |
| How it works | Paid orders are grouped by their order date (in the device's time zone). Built from plain Flutter `AnimatedContainer`s, so no chart package is needed. When a payment arrives live, today's bar grows smoothly |
| Files | `lib/admin/overview_page.dart` (`revenueLast7Days`, `buildRevenueChart`), `order_service.dart` (`createdAt`) |
| Tests | T-28 |

### 25.6 Remember the cart after restart (3 Nov)

| | |
|---|---|
| What the user sees | Cart and favorites are still there after closing and reopening the app. Each account on the same phone has its own |
| How it works | After every change (add, +, -, remove, heart, order placed) the app saves only product ids and quantities with `shared_preferences`. At the next app start or login, once the products are loaded, they are put back using the **fresh** products, so price and stock are always current; hidden products are left out. Saves run one after another, so the newest cart always wins. On logout the saved copy stays and comes back at the next login |
| Files | `lib/services/local_storage_service.dart`, `lib/data/app_data.dart` (`saveCartAndFavorites`, `restoreCartAndFavorites`, `refreshCartProducts`), `auth_service.dart`, `cart_page.dart`, `checkout_page.dart`, `pubspec.yaml` (`shared_preferences`) |
| Tests | T-29. Unit-tested: restore with fresh stock, separate carts per account, 20 quick changes in a row, broken saved data (3 tests passed) |

### 25.7 Customer cancels their own order (3 Nov)

| | |
|---|---|
| What the user sees | My Orders: a red "Cancel order" button on orders that are pending and not paid, with an "Are you sure?" dialog |
| How it works | Customers may not update orders (RLS). The database function `cancel_my_order()` checks that the order belongs to the caller, is not paid and is still pending, then sets it to `cancelled`, which fires the restock trigger from 25.1. Paid orders need a refund, so only the shop can cancel those. The admin sees the cancel live |
| Files | `supabase/06_customer_cancel.sql`, `lib/services/order_service.dart` (`cancelMyOrder`), `lib/views/my_orders_page.dart` |
| Tests | T-30, T-31. SQL tested: 9 checks passed (owner only, not anonymous, not paid, not processing, no double restock) |

### 25.8 Full setup checklist (new Supabase project from zero)

1. SQL Editor, in this order: `01_schema.sql`, `02_policies.sql`, `03_seed.sql`, `04_stock.sql`, `05_realtime.sql`, `06_customer_cancel.sql`. Files 04-06 are safe to run again.
2. Auth settings: turn off "Confirm email". Make your account `admin` in `profiles`.
3. Edge Functions (all with Verify JWT **OFF**): `create-checkout`, `verify-payment`, `payment-done`, `stripe-webhook`.
4. Edge Function secrets: `STRIPE_SECRET_KEY` (`sk_test_...`) and `STRIPE_WEBHOOK_SECRET` (`whsec_...`).
5. Stripe webhook endpoint as in 25.2.
6. App: `flutter pub get`, then run on the phone (Android Studio) and in Chrome (`flutter run -d chrome`).

### 25.9 Known limits (honest answers for the lecturer)

- An unpaid card order keeps its stock reserved until it is paid or cancelled (by the customer or the admin).
- If a customer cancels a card order and then still pays on an old Stripe page they kept open, the order shows Cancelled + Paid, and the admin refunds it in Stripe. Normal use cannot reach this, because the app closes the Stripe screen and hides "Pay now" for cancelled orders.
- The cart is remembered per phone, not synced between devices.
- The revenue chart groups by order date, not by payment date.

### 25.10 Password help and Customers page (7 Nov)

| | |
|---|---|
| What the user sees | Phone: "Change Password" in Profile; "Forgot password?" on Login (email -> 6-digit code -> new password). Dashboard: a "Customers" menu with every account, their orders and money spent, and a "Send password reset email" button |
| How it works | Passwords live in Supabase Auth (encrypted), not in our tables, so no SQL was needed. Change password checks the current password first, then `updateUser()`. Forgot password uses `resetPasswordForEmail()` and `verifyOTP(type: recovery)`; a code is used instead of a link, so no deep-link setup is needed on Android. The admin **never sees or sets** a password: the admin only triggers the reset email and the customer chooses the new password. The Customers list reads `profiles` (RLS: admin reads all) and groups orders by `user_id` |
| Why not "admin sets the password" | Anyone could ask the shop to reset someone else's password (account takeover); the admin would know the password; it would need the secret service role key. Real shops never do it |
| Setup | Supabase > Authentication > Emails > **Reset Password** template: the email must contain `{{ .Token }}` (the code). Supabase's built-in email only delivers to members of your Supabase team and only a few emails per hour; for real customers add your own SMTP (Authentication > SMTP) |
| Files | `lib/services/auth_service.dart`, `lib/services/customer_service.dart`, `lib/views/change_password_page.dart`, `lib/views/forgot_password_page.dart`, `login_page.dart`, `profile_page.dart`, `lib/admin/customers_page.dart`, `lib/admin/customer_detail_page.dart`, `admin_shell.dart` |
| Tests | T-32 to T-35 |

### 25.11 Release build: app icon, name and signed APK (7 Nov)

| | |
|---|---|
| What the user sees | The home screen shows **2YN Specter** with the project's own icon instead of the Flutter logo. The release app is fast and about 23 MB (the debug build is over 100 MB) |
| App icon | Source: `assets/icon/app_icon.png` (512 x 512 PNG). `icons_launcher` (dev dependency, only used when building) creates every Android size in `android/app/src/main/res/mipmap-*`. Android 8+ uses an adaptive icon: `app_icon_foreground.png` (the logo in the middle 60% on navy) over the background colour `#303751`, so the logo is never cut off by the phone's icon shape. Regenerate after changing the picture: `dart run icons_launcher:create` |
| App name and id | `android:label="2YN Specter"` in `AndroidManifest.xml`. `applicationId = "com.twoyn.specter"` in `build.gradle.kts` (the `com.example` placeholder is refused by Google Play). `namespace` is unchanged, it only names the Kotlin package |
| Signing | Every APK must be signed. `build.gradle.kts` reads `android/key.properties`; if it exists, release builds are signed with the project's upload key, otherwise with the debug key (so the project still builds on any computer). The keystore (`.jks`) is stored outside the project and backed up; `key.properties` and `*.jks` are excluded by `.gitignore` |
| Version | `version: 1.0.0+1` in `pubspec.yaml` (`1.0.0` = name shown to users, `+1` = build number, raise it for every update) |
| Tests | T-36, T-37 |

**Create the upload key (once per project):**

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\keys"
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v -keystore "$env:USERPROFILE\keys\2yn-specter-upload.jks" -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Then create `android/key.properties` (never commit it):

```properties
storePassword=<keystore password>
keyPassword=<keystore password>
keyAlias=upload
storeFile=C:/Users/<user>/keys/2yn-specter-upload.jks
```

**Build, check and install:**

```powershell
flutter build apk --release --split-per-abi
# check the signer (must not be "CN=Android Debug")
& "$env:LOCALAPPDATA\Android\Sdk\build-tools\<version>\apksigner.bat" verify --print-certs build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
# install on a phone connected by USB
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
```

| APK file | For |
|---|---|
| `app-arm64-v8a-release.apk` | Almost all modern Android phones (use this one) |
| `app-armeabi-v7a-release.apk` | Old 32-bit phones |
| `app-x86_64-release.apk` | The Android emulator |

Notes: the release app has a new application id, so it installs as a separate app (uninstall the old debug app first). If the keystore is lost, updates can no longer be published under the same app, which is why it is backed up. `keytool -printcert` shows nothing for modern APKs (they use APK Signature v2); use `apksigner` to check.
