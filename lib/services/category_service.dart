import 'package:su35_ecommerce_app/core/app_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// All database work for categories lives here.
// Screens never talk to Supabase directly.

// Load active categories, in the order the admin chose (sort_order).
// Each category is turned into the same map shape the screens already use:
// {'id': 1, 'name': 'Laptop', 'icon': Icons.laptop_mac}
Future<List> fetchCategories() async {
  final rows = await Supabase.instance.client
      .from('categories')
      .select()
      .order('sort_order');

  var result = [];
  for (var row in rows) {
    result.add({
      'id': row['id'],
      'name': row['name'],
      'icon': iconFromName(row['icon_name']),
    });
  }
  return result;
}

// =====================================================
// ADMIN ONLY
// The database rules (RLS) refuse these for normal customers.
// =====================================================

// All categories (also hidden ones) with how many products each has.
// 'products(count)' asks Supabase to count the products for us.
Future<List> fetchAllCategoriesAdmin() async {
  final rows = await Supabase.instance.client
      .from('categories')
      .select('*, products(count)')
      .order('sort_order');

  var result = [];
  for (var row in rows) {
    var category = Map.of(row);
    category['product_count'] = row['products'][0]['count'];
    result.add(category);
  }
  return result;
}

// Add a new category (id == null) or update an existing one.
Future<void> saveCategory({
  int? id,
  required String name,
  required String iconName,
  required int sortOrder,
  required bool isActive,
}) async {
  final data = {
    'name': name,
    'icon_name': iconName,
    'sort_order': sortOrder,
    'is_active': isActive,
  };
  final table = Supabase.instance.client.from('categories');
  if (id == null) {
    await table.insert(data);
  } else {
    await table.update(data).eq('id', id);
  }
}

// Hide or show a category in the app.
Future<void> setCategoryActive(int id, bool isActive) async {
  await Supabase.instance.client
      .from('categories')
      .update({'is_active': isActive})
      .eq('id', id);
}

// Delete a category. The database refuses if it still has products.
Future<void> deleteCategory(int id) async {
  await Supabase.instance.client.from('categories').delete().eq('id', id);
}
