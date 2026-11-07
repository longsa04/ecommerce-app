# 2YN Specter

A mobile e-commerce app for gaming laptops, laptops, monitors and accessories, with a web admin dashboard, a PostgreSQL database and Stripe card payments.

Final project for **Mobile Application** (Year 4, Semester 1).

- **Customer app:** Flutter on Android
- **Admin dashboard:** the same Flutter app, opened in a web browser
- **Backend:** Supabase (PostgreSQL, Auth, Storage, Realtime, Edge Functions)
- **Payment:** Stripe Checkout in Test Mode

The full project plan, requirements, test plan and demo script are in [docs/PROJECT_PLAN.md](docs/PROJECT_PLAN.md).

---

## Features

### Customer app (Android)

- Sign up, log in and stay logged in after a restart
- Change password (Profile) and forgot password (6-digit code by email)
- Browse categories, popular and new products; search; pull to refresh
- Product details with specifications and live stock ("Only 2 left", "Out of stock")
- Cart and favorites, remembered after the app is closed (separately for each account)
- Checkout with **Cash on Delivery** or **Card (Stripe)**; the Stripe page opens inside the app
- My Orders: status updates live (e.g. "Order SP1023 is now Shipped"), "Pay now" for unpaid card orders, and "Cancel order" while an order is still pending and unpaid

### Admin dashboard (web)

- Same login screen; only accounts with the `admin` role open the dashboard
- **Overview:** product, category, order and pending counts; paid revenue; a 7-day revenue chart; latest orders; a low-stock alert
- **Categories:** add, edit, hide, delete (blocked while the category still has products)
- **Products:** search, filter, add and edit with image upload, hide, delete, stock badges, "Low stock only" filter
- **Orders:** status filter, order details, change status, mark Cash on Delivery orders as paid
- **Customers:** every account with orders and money spent, order history per customer, "Send password reset email"
- **Live updates:** a pop-up and a badge when a customer places an order; tables and numbers update without pressing Refresh

### Rules enforced by the database

| Rule | How |
|---|---|
| Customers see only their own orders | Row Level Security (RLS) |
| Only admins can change products, categories and order status | RLS + `profiles.role` |
| Prices cannot be changed from the app | Triggers copy the price from `products` and calculate the total |
| No overselling | `place_order()` checks and lowers the stock in one transaction, with a row lock |
| Cancelled orders return their stock | Trigger on `orders.order_status` |
| Only the server can mark an order as paid | Edge Functions with the service role key; the Stripe webhook signature is verified |

---

## Tech stack

| Layer | Technology |
|---|---|
| App and dashboard | Flutter (Dart), one code base: `lib/main.dart` |
| Database | PostgreSQL on Supabase, protected by RLS |
| Login | Supabase Auth (email and password) |
| Images | Supabase Storage (`product-images` bucket) |
| Live updates | Supabase Realtime (`orders`, `products`) |
| Server code | Supabase Edge Functions (TypeScript / Deno) |
| Payment | Stripe Checkout, Test Mode, plus a webhook |
| Packages | `supabase_flutter`, `image_picker`, `url_launcher`, `webview_flutter`, `shared_preferences` |

## Architecture

```
  Android app (customers)          Web dashboard (admins)
            \                             /
             \   supabase_flutter        /
              v                         v
   +---------------------------------------------------+
   |                     SUPABASE                       |
   |  Auth      who is logged in + role (profiles)      |
   |  Postgres  categories, products, orders, items     |
   |            RLS rules, triggers, place_order(),     |
   |            cancel_my_order()                       |
   |  Storage   product images                          |
   |  Realtime  pushes order / stock changes live       |
   |  Edge Fn   create-checkout, verify-payment,        |
   |            payment-done, stripe-webhook            |
   +--------------------------+-------------------------+
                              |  secret key stays here
                              v
                     Stripe (Test Mode)
```

---

## Project structure

```
lib/
  main.dart            start file: phone = shop, web + admin = dashboard
  core/                Supabase URL + public key, icon names
  data/app_data.dart   shared app state: cart, favorites, stock helpers
  services/            ALL database calls (screens never call Supabase directly)
  views/               customer screens
  widgets/             product card, image, status badge
  admin/               dashboard screens
supabase/
  01_schema.sql ... 06_customer_cancel.sql   run in this order
  functions/           4 Edge Functions
docs/PROJECT_PLAN.md   plan, requirements, tests, demo script
```

---

## Setup

### 1. Supabase

1. Create a Supabase project.
2. **SQL Editor:** run, in this order:
   `01_schema.sql`, `02_policies.sql`, `03_seed.sql`, `04_stock.sql`, `05_realtime.sql`, `06_customer_cancel.sql`.
   Files 04-06 are safe to run again.
3. **Authentication settings (Email provider):** turn off "Confirm email".
4. **Edge Functions:** deploy `create-checkout`, `verify-payment`, `payment-done` and `stripe-webhook` from `supabase/functions/`, each with **Verify JWT OFF** (each function checks the login or Stripe's signature itself).
5. **Edge Functions > Secrets:** add `STRIPE_SECRET_KEY` (`sk_test_...`) and `STRIPE_WEBHOOK_SECRET` (`whsec_...`).
6. Sign up once in the app, then in **Table Editor > profiles** set your `role` to `admin`.

### 2. Stripe (Test Mode)

**Developers > Webhooks > Add endpoint:**
- URL: `https://<your-project>.supabase.co/functions/v1/stripe-webhook`
- Events: `checkout.session.completed` and `checkout.session.async_payment_succeeded`

Copy the endpoint's signing secret into `STRIPE_WEBHOOK_SECRET`.

### 3. App

Put your project URL and **publishable (anon)** key in `lib/core/supabase_config.dart`. Never put a secret key in the app.

```bash
flutter pub get
flutter run              # customer app on an Android phone or emulator
flutter run -d chrome    # admin dashboard in the browser
```

On Windows, turn on **Developer Mode** (Settings > System > For developers); Flutter needs it for plugins.

### 4. Release APK (Android)

The app id is `com.twoyn.specter`, the name under the icon is **2YN Specter**, and the icon comes from `assets/icon/` (regenerate with `dart run icons_launcher:create`).

**Signing key (once):** release builds are signed with the key described in `android/key.properties`. Without that file they fall back to the debug key, so the project still builds.

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\keys"
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v -keystore "$env:USERPROFILE\keys\2yn-specter-upload.jks" -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Create `android/key.properties` (it is in `.gitignore`, never commit it or the `.jks`):

```properties
storePassword=<keystore password>
keyPassword=<keystore password>
keyAlias=upload
storeFile=C:/Users/<user>/keys/2yn-specter-upload.jks
```

**Build and install:**

```powershell
flutter build apk --release --split-per-abi
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
```

Use `app-arm64-v8a-release.apk` for modern phones and `app-x86_64-release.apk` for the emulator. Keep a backup of the keystore and its password: without it, updates cannot be published under the same app.

### Test cards

| Card | Result |
|---|---|
| `4242 4242 4242 4242` | Payment succeeds |
| `4000 0000 0000 0002` | Card declined |

Use any future expiry date and any CVC.

---

## Security notes

- Only the public Supabase key is in the app. The Stripe secret key and the Supabase service role key live only in Supabase secrets.
- `.gitignore` excludes `.env`, signing keys (`*.jks`, `*.keystore`) and `android/key.properties`.
- Passwords are kept by Supabase Auth (encrypted). The admin can send a password reset email but never sees or sets a password.
- Stripe runs in Test Mode: no real money moves.

## Known limits and future work

- An unpaid card order keeps its stock reserved until it is paid or cancelled.
- The cart is saved on the phone, not synced between devices.
- Future work: Bakong KHQR (the national QR payment in Cambodia), push notifications, refunds from the dashboard, sales reports.

Details: [docs/PROJECT_PLAN.md](docs/PROJECT_PLAN.md), Section 25.
