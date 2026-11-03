import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

// Live updates with Supabase Realtime.
// The database tells the app "a row changed" the moment it happens,
// so pages can reload without the user pressing Refresh.
//
// The tables must be switched on for Realtime once
// (see supabase/05_realtime.sql).
// The RLS rules still apply: a customer only hears about their own orders.

// short name for the Supabase connection (private to this file)
SupabaseClient get _supabase => Supabase.instance.client;

// Every channel gets its own number (admin-orders-1, admin-orders-2, ...).
// When a page is closed and opened again quickly, the old channel is still
// leaving; a different name makes sure that does not close the new one.
int _channelNumber = 0;
String _uniqueName(String name) {
  _channelNumber++;
  return '$name-$_channelNumber';
}

// Call onChange whenever a row in this table is added, changed or deleted.
// userId: only listen to rows of this user (for the customer's own orders).
//
// One order causes a few events close together (insert, then the total
// update by the database), so we wait half a second and reload only once.
RealtimeChannel watchTable(String channelName, String table, void Function() onChange, {String? userId}) {
  Timer? wait;
  return _supabase
      .channel(_uniqueName(channelName))
      .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        filter: userId == null
            ? null
            : PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'user_id', value: userId),
        callback: (payload) {
          wait?.cancel();
          wait = Timer(Duration(milliseconds: 500), onChange);
        },
      )
      .subscribe();
}

// Customer: call onChange when one of MY orders changes (status, payment).
RealtimeChannel watchMyOrders(void Function() onChange) {
  final userId = _supabase.auth.currentUser?.id;
  return watchTable('my-orders', 'orders', onChange, userId: userId);
}

// Admin only: call onNew with the new order row (order_code, customer_name, ...)
// each time a customer places an order.
RealtimeChannel watchNewOrders(String channelName, void Function(Map order) onNew) {
  return _supabase
      .channel(_uniqueName(channelName))
      .onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'orders',
        callback: (payload) => onNew(payload.newRecord),
      )
      .subscribe();
}

// Stop listening. Call this in dispose(), when the page closes.
void stopWatching(RealtimeChannel channel) {
  _supabase.removeChannel(channel);
}
