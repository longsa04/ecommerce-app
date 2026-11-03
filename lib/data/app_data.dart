import 'package:su35_ecommerce_app/services/category_service.dart';
import 'package:su35_ecommerce_app/services/product_service.dart';

// =====================================================
// 2YN Specter - shared app data.
// Products and categories are loaded from Supabase.
// Cart, favorites and orders still live on the phone for now.
// =====================================================

// ---------- USER ---------
// Filled from the profiles table after login (see auth_service.dart).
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
}

// Products in the cart are copies from the last load.
// Swap them for the fresh ones, so the cart knows the newest stock and price.
void refreshCartProducts() {
  for (var item in cartItems) {
    for (var product in products) {
      if (product['id'] == item['product']['id']) {
        item['product'] = product;
      }
    }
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
}

// Add a product to the cart. If it is already there, just increase qty.
void addToCart(dynamic product, int qty) {
  for (var item in cartItems) {
    if (item['product']['id'] == product['id']) {
      item['qty'] = item['qty'] + qty;
      return;
    }
  }
  cartItems.add({'product': product, 'qty': qty});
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
