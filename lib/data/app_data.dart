import 'package:su35_ecommerce_app/services/category_service.dart';
import 'package:su35_ecommerce_app/services/local_storage_service.dart';
import 'package:su35_ecommerce_app/services/product_service.dart';

// =====================================================
// 2YN Specter - shared app data.
// Products and categories are loaded from Supabase.
// Cart and favorites live on the phone and are saved there,
// so they survive closing the app (see local_storage_service.dart).
// =====================================================

// ---------- USER ---------
// Filled from the profiles table after login (see auth_service.dart).
String userId = ''; // the account's id, used to save this user's cart on the phone
String userName = '';
String userEmail = '';
String userRole = 'customer'; // 'customer' or 'admin'

// ---------- CATEGORIES AND PRODUCTS ---------
// These now come from the Supabase database (see lib/services/).
// They start empty and are filled by loadShopData() when Home opens.
var listCategory = []; // each item: {'id': 1, 'name': 'Laptop', 'icon': Icons.laptop_mac}
var products = []; // each item: {'id', 'name', 'brand', 'category', 'image', 'price', ...}

// Download categories and products from the database.
// Both requests run at the same time, then we save the results.
Future<void> loadShopData() async {
  final results = await Future.wait([fetchCategories(), fetchProducts()]);
  listCategory = results[0];
  products = results[1];
  refreshCartProducts();

  // First load after opening the app or logging in:
  // put back the cart and favorites saved last time.
  if (!savedCartRestored) {
    savedCartRestored = true;
    await restoreCartAndFavorites();
  }
}

// Find a product in the loaded list by its id (null if hidden or deleted)
dynamic findProduct(dynamic id) {
  for (var product in products) {
    if (product['id'] == id) return product;
  }
  return null;
}

// Products in the cart and favorites are copies from the last load.
// Swap them for the fresh ones, so they show the newest stock and price.
void refreshCartProducts() {
  for (var item in cartItems) {
    final fresh = findProduct(item['product']['id']);
    if (fresh != null) item['product'] = fresh;
  }
  for (int i = 0; i < favoriteItems.length; i++) {
    final fresh = findProduct(favoriteItems[i]['id']);
    if (fresh != null) favoriteItems[i] = fresh;
  }
}

// ---------- REMEMBER CART AND FAVORITES ---------
// Saved on the phone (see local_storage_service.dart), one copy per account.
bool savedCartRestored = false; // set back to false on logout

// Save the cart and favorites. Call this after every change.
// Runs in the background: the page does not wait for it.
void saveCartAndFavorites() {
  if (userId.isEmpty) return;
  var cart = [];
  for (var item in cartItems) {
    cart.add({'id': item['product']['id'], 'qty': item['qty']});
  }
  var favoriteIds = [];
  for (var product in favoriteItems) {
    favoriteIds.add(product['id']);
  }
  saveCartAndFavoriteIds(userId, cart, favoriteIds).catchError((_) {});
}

// Put back what was saved. Products that were hidden or deleted
// in the meantime are left out.
Future<void> restoreCartAndFavorites() async {
  if (userId.isEmpty) return;
  try {
    final saved = await loadCartAndFavoriteIds(userId);
    for (var item in saved['cart']) {
      final product = findProduct(item['id']);
      if (product != null && qtyInCart(product) == 0) {
        cartItems.add({'product': product, 'qty': item['qty']});
      }
    }
    for (var id in saved['favorites']) {
      final product = findProduct(id);
      if (product != null && !isFavorite(product)) favoriteItems.add(product);
    }
  } catch (e) {
    // saved data could not be read: just start with an empty cart
  }
}

// ---------- CART, FAVORITE, ORDERS ---------
// These lists start empty and change while the app is running.
var cartItems = []; // each item looks like: {'product': product, 'qty': 1}
var favoriteItems = []; // list of products
var orders = []; // list of finished orders

// ---------- HELPER FUNCTIONS ---------

// Show a price like "$ 1759.00"
String formatPrice(dynamic price) {
  return '\$ ${(price as double).toStringAsFixed(2)}';
}

// Is this product in the favorite list?
// We compare by id, because after a refresh the product is a new object.
bool isFavorite(dynamic product) {
  for (var item in favoriteItems) {
    if (item['id'] == product['id']) return true;
  }
  return false;
}

// Add to favorite, or remove if it is already there
void toggleFavorite(dynamic product) {
  if (isFavorite(product)) {
    favoriteItems.removeWhere((item) => item['id'] == product['id']);
  } else {
    favoriteItems.add(product);
  }
  saveCartAndFavorites();
}

// Add a product to the cart. If it is already there, just increase qty.
void addToCart(dynamic product, int qty) {
  for (var item in cartItems) {
    if (item['product']['id'] == product['id']) {
      item['qty'] = item['qty'] + qty;
      saveCartAndFavorites();
      return;
    }
  }
  cartItems.add({'product': product, 'qty': qty});
  saveCartAndFavorites();
}

// Stock at or below this number counts as "low stock"
// ("Only 2 left" in the app, alert in the admin dashboard).
const int lowStockLimit = 3;

// How many of this product are already in the cart
int qtyInCart(dynamic product) {
  for (var item in cartItems) {
    if (item['product']['id'] == product['id']) return item['qty'];
  }
  return 0;
}

// How many more of this product the customer may still add.
// The database checks the stock again when the order is placed.
int canStillAdd(dynamic product) {
  int stock = product['stock'] ?? 0;
  return stock - qtyInCart(product);
}

// Total price of everything in the cart
double cartTotal() {
  double total = 0;
  for (var item in cartItems) {
    total = total + (item['product']['price'] as double) * item['qty'];
  }
  return total;
}

// Total number of items in the cart (for the badge)
int cartCount() {
  int count = 0;
  for (var item in cartItems) {
    count = count + (item['qty'] as int);
  }
  return count;
}

// Products marked as popular (for the Home page)
List getPopularProducts() {
  var result = [];
  for (var product in products) {
    if (product['isPopular'] == true) {
      result.add(product);
    }
  }
  return result;
}

// Products marked as new (for the Home page)
List getNewProducts() {
  var result = [];
  for (var product in products) {
    if (product['isNew'] == true) {
      result.add(product);
    }
  }
  return result;
}
