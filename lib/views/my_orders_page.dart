import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/order_service.dart';
import 'package:su35_ecommerce_app/services/realtime_service.dart';
import 'package:su35_ecommerce_app/views/payment_page.dart';
import 'package:su35_ecommerce_app/widgets/status_badge.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// StatefulWidget because the orders are loaded from the database.
class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key});

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  bool isLoading = true;
  String errorMessage = '';

  late RealtimeChannel liveOrders;

  @override
  void initState() {
    super.initState();
    loadOrders();
    // when the admin changes a status, this page updates by itself
    liveOrders = watchMyOrders(reloadAndTell);
  }

  @override
  void dispose() {
    stopWatching(liveOrders);
    super.dispose();
  }

  // Get this customer's orders from the database.
  Future<void> loadOrders() async {
    try {
      orders = await fetchMyOrders();
      errorMessage = '';
    } catch (e) {
      errorMessage = 'Cannot load orders. Please check your internet.';
    }
    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  // Ask "Are you sure?", then cancel. The database puts the stock back.
  Future<void> cancelOrder(Map order) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Cancel order ${order['id']}?'),
        content: Text('The order will be cancelled. This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Keep order'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Cancel order', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await cancelMyOrder(order['dbId']);
      // show it at once (the live update then finds nothing new to announce)
      setState(() {
        order['status'] = 'cancelled';
      });
      showMessage('Order ${order['id']} cancelled');
      // the stock went back up: refresh the shop in the background
      loadShopData().catchError((_) {});
    } catch (e) {
      showMessage(orderErrorMessage(e));
      loadOrders(); // e.g. the admin just started it: show the real status
    }
  }

  void showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Live update: reload, then tell the customer what changed,
  // e.g. "Order SP1023 is now Shipped".
  Future<void> reloadAndTell() async {
    // remember the old status and payment of each order
    var oldStatus = {};
    var oldPayment = {};
    for (var order in orders) {
      oldStatus[order['id']] = order['status'];
      oldPayment[order['id']] = order['paymentStatus'];
    }

    await loadOrders();
    if (!mounted || errorMessage.isNotEmpty) return;

    for (var order in orders) {
      final id = order['id'];
      if (!oldStatus.containsKey(id)) continue; // a brand-new order: nothing to tell

      String text = '';
      if (order['paymentStatus'] == 'paid' && oldPayment[id] != 'paid') {
        text = 'Payment received for order $id';
      } else if (order['status'] != oldStatus[id]) {
        text = 'Order $id is now ${capitalize(order['status'])}';
      }
      if (text.isEmpty) continue;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(text), duration: Duration(seconds: 3)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Orders', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }
    if (errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off, size: 60, color: Colors.grey),
            SizedBox(height: 10),
            Text(errorMessage, style: TextStyle(color: Colors.grey)),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  isLoading = true;
                });
                loadOrders();
              },
              child: Text('Retry'),
            ),
          ],
        ),
      );
    }
    // Pull down to see the latest status set by the admin.
    return RefreshIndicator(
      onRefresh: loadOrders,
      child: orders.isEmpty ? buildEmptyOrders() : buildOrderList(),
    );
  }

  Widget buildEmptyOrders() {
    // ListView (not Column) so pull-to-refresh also works when empty
    return ListView(
      children: [
        SizedBox(height: 150),
        Icon(Icons.receipt_long, size: 80, color: Colors.grey),
        SizedBox(height: 10),
        Text('No orders yet',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: Colors.grey)),
      ],
    );
  }

  Widget buildOrderList() {
    return ListView.builder(
      padding: EdgeInsets.all(10),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        // the list is already newest first (sorted by the database)
        final order = orders[index];
        final items = order['items'] as List;

        return Container(
          margin: EdgeInsets.only(bottom: 10),
          padding: EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 4)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- ORDER ID + STATUS ----------
              Row(
                children: [
                  Text('Order ${order['id']}',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Spacer(),
                  StatusBadge('${order['status']}'),
                ],
              ),
              SizedBox(height: 3),
              Text('${order['date']}', style: TextStyle(color: Colors.grey)),
              Divider(),

              // ---------- ITEMS ----------
              for (var item in items)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 2),
                  child: Text('${item['name']} x ${item['qty']}'),
                ),
              Divider(),

              // ---------- PAYMENT + TOTAL ----------
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${order['payment']} (${order['paymentStatus']})',
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ),
                  Text(formatPrice(order['total']),
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red)),
                ],
              ),

              // ---------- PAY NOW (unpaid card orders only) ----------
              if (order['payment'] == 'Credit / Debit Card' &&
                  order['paymentStatus'] == 'unpaid' &&
                  order['status'] != 'cancelled')
                Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => PaymentPage(order: order)),
                        );
                        loadOrders(); // show the new status when we come back
                      },
                      icon: Icon(Icons.credit_card),
                      label: Text('Pay now'),
                    ),
                  ),
                ),

              // ---------- CANCEL (only while pending and not paid) ----------
              if (order['status'] == 'pending' && order['paymentStatus'] != 'paid')
                Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: BorderSide(color: Colors.red.shade200),
                      ),
                      onPressed: () => cancelOrder(order),
                      icon: Icon(Icons.cancel_outlined),
                      label: Text('Cancel order'),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
