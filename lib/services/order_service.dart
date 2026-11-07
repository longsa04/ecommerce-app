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
// cannot change the price. It also checks and lowers the stock
// (see supabase/04_stock.sql).
Future<Map> placeOrder({
  required String name,
  required String phone,
  required String address,
  required String paymentMethod, // 'cod' or 'card'
  required List cart,
}) async {
  var items = [];
  for (var item in cart) {
    items.add({
      'product_id': item['product']['id'],
      'qty': item['qty'],
    });
  }

  // 1. Save the order AND its items in one step (database function place_order).
  //    If one item is out of stock, nothing is saved at all.
  //    user_id is filled by the database (auth.uid()).
  final orderId = await _supabase.rpc('place_order', params: {
    'p_name': name,
    'p_phone': phone,
    'p_address': address,
    'p_payment_method': paymentMethod,
    'p_items': items,
  });

  // 2. Read the order back, now with the total the database calculated.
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

// Customer cancels their own order. The database only allows this for a
// pending, unpaid order of this customer, and then puts the stock back
// (see supabase/06_customer_cancel.sql). dbId = the order's database number.
Future<void> cancelMyOrder(int dbId) async {
  await _supabase.rpc('cancel_my_order', params: {'p_order_id': dbId});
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
    'userId': row['user_id'], // who ordered (admin Customers page)
    'id': row['order_code'], // e.g. SP1001, shown to the customer
    'date': formatDate(row['created_at']),
    'createdAt': DateTime.parse(row['created_at']).toLocal(), // for the revenue chart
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

// Turn order errors into a short message a customer understands.
// P0001 = a message raised by our own database code, e.g. "Only 2 left of ..."
String orderErrorMessage(Object error) {
  if (error is PostgrestException && error.code == 'P0001') return error.message;
  return 'Something went wrong. Please check your internet and try again.';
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
