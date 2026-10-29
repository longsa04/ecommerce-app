import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/order_service.dart';

// StatefulWidget because the orders are loaded from the database.
class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key});

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadOrders();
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
                  buildStatusBadge('${order['status']}'),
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
            ],
          ),
        );
      },
    );
  }

  // Small coloured label. Each status has its own colour.
  Widget buildStatusBadge(String status) {
    MaterialColor color;
    if (status == 'pending') {
      color = Colors.orange;
    } else if (status == 'processing') {
      color = Colors.blue;
    } else if (status == 'shipped') {
      color = Colors.purple;
    } else if (status == 'delivered') {
      color = Colors.green;
    } else {
      color = Colors.grey; // cancelled
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.shade100,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        // 'shipped' -> 'Shipped'
        status[0].toUpperCase() + status.substring(1),
        style: TextStyle(fontSize: 12, color: color.shade900, fontWeight: FontWeight.bold),
      ),
    );
  }
}
