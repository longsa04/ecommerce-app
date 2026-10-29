import 'package:supabase_flutter/supabase_flutter.dart';

// All database work for orders lives here.
// Screens never talk to Supabase directly.

// short name for the Supabase connection (private to this file)
SupabaseClient get _supabase => Supabase.instance.client;

// Save a new order and its items. Returns the saved order.
//
// We only send product id + qty for each item. The database itself
// copies the real name and price and calculates the total
// (see the triggers in supabase/01_schema.sql), so the phone
// cannot change the price.
Future<Map> placeOrder({
  required String name,
  required String phone,
  required String address,
  required String paymentMethod, // 'cod' or 'card'
  required List cart,
}) async {
  // 1. Save the order row. user_id is filled by the database (auth.uid()).
  final order = await _supabase
      .from('orders')
      .insert({
        'customer_name': name,
        'phone': phone,
        'address': address,
        'payment_method': paymentMethod,
      })
      .select('id')
      .single();
  final orderId = order['id'];

  // 2. Save all items in one request.
  var items = [];
  for (var item in cart) {
    items.add({
      'order_id': orderId,
      'product_id': item['product']['id'],
      'qty': item['qty'],
    });
  }
  await _supabase.from('order_items').insert(items);

  // 3. Read the order back, now with the total the database calculated.
  final row = await _supabase
      .from('orders')
      .select('*, order_items(*)')
      .eq('id', orderId)
      .single();
  return orderFromRow(row);
}

// Load the logged-in customer's orders, newest first.
Future<List> fetchMyOrders() async {
  final user = _supabase.auth.currentUser;
  if (user == null) return [];

  final rows = await _supabase
      .from('orders')
      .select('*, order_items(*)')
      .eq('user_id', user.id) // an admin can read all orders, so filter to "mine"
      .order('created_at', ascending: false);

  var result = [];
  for (var row in rows) {
    result.add(orderFromRow(row));
  }
  return result;
}

// Turn one database row into the map shape the screens use.
Map orderFromRow(Map row) {
  var items = [];
  for (var item in row['order_items'] ?? []) {
    items.add({
      'name': item['product_name'],
      'price': (item['unit_price'] as num).toDouble(),
      'qty': item['qty'],
    });
  }

  return {
    'dbId': row['id'], // database number, used by the admin later
    'id': row['order_code'], // e.g. SP1001, shown to the customer
    'date': formatDate(row['created_at']),
    'items': items,
    'total': (row['total'] as num).toDouble(),
    'name': row['customer_name'],
    'phone': row['phone'],
    'address': row['address'],
    'payment': paymentLabel(row['payment_method']),
    'paymentStatus': row['payment_status'],
    'status': row['order_status'],
  };
}

// '2026-10-28T09:37:51Z' -> '28/10/2026 16:37' (in the phone's time zone)
String formatDate(String isoDate) {
  DateTime d = DateTime.parse(isoDate).toLocal();
  return '${d.day}/${d.month}/${d.year} ${d.hour}:${d.minute.toString().padLeft(2, '0')}';
}

// 'cod' -> 'Cash on Delivery'
String paymentLabel(String method) {
  if (method == 'card') return 'Credit / Debit Card';
  return 'Cash on Delivery';
}

// =====================================================
// ADMIN ONLY
// The database rules (RLS) refuse these for normal customers.
// =====================================================

// Every order from every customer, newest first.
Future<List> fetchAllOrders() async {
  final rows = await _supabase
      .from('orders')
      .select('*, order_items(*)')
      .order('created_at', ascending: false);

  var result = [];
  for (var row in rows) {
    result.add(orderFromRow(row));
  }
  return result;
}

// Change the delivery status, e.g. 'pending' -> 'shipped'.
Future<void> updateOrderStatus(int orderId, String status) async {
  await _supabase.from('orders').update({'order_status': status}).eq('id', orderId);
}

// For Cash on Delivery: the admin marks the order paid when cash is received.
Future<void> markOrderPaid(int orderId) async {
  await _supabase.from('orders').update({'payment_status': 'paid'}).eq('id', orderId);
}
