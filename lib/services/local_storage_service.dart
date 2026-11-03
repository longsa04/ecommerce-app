import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

// Saves the cart and favorites ON THE PHONE (not in the database),
// so they are still there after the app is closed and opened again.
//
// We only save product ids (and qty), not whole products:
// after a restart the fresh product (newest price and stock)
// is taken from the database again.
//
// Each account has its own key, so two people using the same phone
// do not see each other's cart.

String _key(String userId) => 'cart_and_favorites_$userId';

// The save that is running now. Each new save waits for the one before,
// so quick taps (add, add, heart) are written in the right order
// and the newest cart always wins.
Future<void> _lastSave = Future.value();

// Save. cart: [{'id': 3, 'qty': 2}, ...]  favoriteIds: [3, 7, ...]
Future<void> saveCartAndFavoriteIds(String userId, List cart, List favoriteIds) {
  final text = jsonEncode({'cart': cart, 'favorites': favoriteIds}); // take a copy now
  _lastSave = _lastSave.then((_) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key(userId), text);
    } catch (e) {
      // could not save (very rare): the cart still works until the app closes
    }
  });
  return _lastSave;
}

// Load what was saved last time. Returns {'cart': [...], 'favorites': [...]},
// or empty lists if nothing was saved yet.
Future<Map> loadCartAndFavoriteIds(String userId) async {
  final prefs = await SharedPreferences.getInstance();
  final text = prefs.getString(_key(userId));
  if (text == null) return {'cart': [], 'favorites': []};
  return jsonDecode(text);
}
