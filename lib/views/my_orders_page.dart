import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';

class MyOrdersPage extends StatelessWidget {
  const MyOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Orders', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: orders.isEmpty ? buildEmptyOrders() : buildOrderList(),
    );
  }

  Widget buildEmptyOrders() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long, size: 80, color: Colors.grey),
          SizedBox(height: 10),
          Text('No orders yet', style: TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget buildOrderList() {
    return ListView.builder(
      padding: EdgeInsets.all(10),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        // newest order first: read the list from the end
        final order = orders[orders.length - 1 - index];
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
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text('Processing',
                        style: TextStyle(fontSize: 12, color: Colors.orange.shade900)),
                  ),
                ],
              ),
              SizedBox(height: 3),
              Text('${order['date']}', style: TextStyle(color: Colors.grey)),
              Divider(),

              // ---------- ITEMS ----------
              for (var item in items)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 2),
                  child: Text('${item['product']['name']} x ${item['qty']}'),
                ),
              Divider(),

              // ---------- PAYMENT + TOTAL ----------
              Row(
                children: [
                  Text('${order['payment']}', style: TextStyle(color: Colors.grey.shade700)),
                  Spacer(),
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
}
