import 'package:supabase_flutter/supabase_flutter.dart';

// All database work for products lives here.
// Screens never talk to Supabase directly.

// Load active products together with their category name.
// 'categories(name)' asks Supabase to join the categories table for us.
Future<List> fetchProducts() async {
  final rows = await Supabase.instance.client
      .from('products')
      .select('*, categories(name)')
      .order('id');

  var result = [];
  for (var row in rows) {
    // If the admin hid the category, Supabase returns null here.
    // Then we also hide its products.
    if (row['categories'] == null) continue;
    result.add(productFromRow(row));
  }
  return result;
}

// Turn one database row into the map shape the screens already use.
// Database columns use snake_case (is_popular), the app uses camelCase (isPopular).
Map productFromRow(Map row) {
  return {
    'id': row['id'],
    'name': row['name'],
    'brand': row['brand'] ?? '',
    'category': row['categories']['name'],
    'image': row['image_url'] ?? '',
    'price': (row['price'] as num).toDouble(),
    'stock': row['stock'],
    'specs': List<String>.from(row['specs'] ?? []),
    'description': row['description'] ?? '',
    'isPopular': row['is_popular'],
    'isNew': row['is_new'],
  };
}

// =====================================================
// ADMIN ONLY
// The database rules (RLS) refuse these for normal customers.
// The admin pages use the database column names directly
// (is_active, image_url, ...), so no conversion is needed.
// =====================================================

// All products (also hidden ones), newest first.
Future<List> fetchAllProductsAdmin() async {
  return await Supabase.instance.client
      .from('products')
      .select('*, categories(name)')
      .order('id', ascending: false);
}

// Add a new product (id == null) or update an existing one.
// data uses the database column names, e.g. {'name': ..., 'price': ...}
Future<void> saveProduct(int? id, Map<String, dynamic> data) async {
  final table = Supabase.instance.client.from('products');
  if (id == null) {
    await table.insert(data);
  } else {
    await table.update(data).eq('id', id);
  }
}

// Hide or show a product in the app.
Future<void> setProductActive(int id, bool isActive) async {
  await Supabase.instance.client
      .from('products')
      .update({'is_active': isActive})
      .eq('id', id);
}

// Delete a product. The database refuses if it is part of an order.
Future<void> deleteProduct(int id) async {
  await Supabase.instance.client.from('products').delete().eq('id', id);
}
