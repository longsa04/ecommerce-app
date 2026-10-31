import 'package:su35_ecommerce_app/core/supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// All Stripe payment work lives here.
// The app never talks to Stripe directly and never sees the card number:
// it only calls our two Edge Functions (see supabase/functions/).

// short name for the Supabase connection (private to this file)
SupabaseClient get _supabase => Supabase.instance.client;

// Stripe sends the customer to this address after paying or cancelling
// (set in create-checkout). The app watches for it to know Stripe is done.
const String paymentDoneUrl = '$supabaseUrl/functions/v1/payment-done';

// Ask the server for a Stripe payment page for this order.
// Returns the page URL, or null if the order is already paid.
Future<String?> createPaymentPage(int orderId) async {
  final response = await _supabase.functions.invoke(
    'create-checkout',
    body: {'order_id': orderId},
  );
  final data = response.data;
  if (data['paid'] == true) return null;
  return data['url'];
}

// Ask the server whether the order is paid. Returns 'paid' or 'unpaid'.
// The server asks Stripe and updates the order, so the phone cannot fake it.
Future<String> checkPayment(int orderId) async {
  final response = await _supabase.functions.invoke(
    'verify-payment',
    body: {'order_id': orderId},
  );
  return response.data['payment_status'];
}

// Turn errors into a short message a customer understands.
String paymentErrorMessage(Object error) {
  if (error is FunctionException) {
    final details = error.details;
    if (details is Map && details['error'] != null) return '${details['error']}';
  }
  return 'Could not reach the payment service. Please check your internet.';
}
