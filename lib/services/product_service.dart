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
