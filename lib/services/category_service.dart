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
