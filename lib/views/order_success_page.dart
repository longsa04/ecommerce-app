import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/views/main_page.dart';

class OrderSuccessPage extends StatelessWidget {
  final dynamic order;

  const OrderSuccessPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // no back arrow
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 100, color: Colors.green),
            SizedBox(height: 15),
            Text('Order Placed!', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            SizedBox(height: 5),
            Text('Thank you for shopping at 2YN Specter',
                style: TextStyle(fontSize: 15, color: Colors.grey)),
            SizedBox(height: 25),

            // ---------- ORDER INFO ----------
            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  buildInfoRow('Order ID', '${order['id']}'),
                  buildInfoRow('Date', '${order['date']}'),
                  buildInfoRow('Payment', '${order['payment']}'),
                  if (order['paymentStatus'] == 'paid') buildInfoRow('Payment status', 'Paid'),
                  buildInfoRow('Total', formatPrice(order['total'])),
                ],
              ),
            ),
            SizedBox(height: 30),

            // ---------- BACK TO HOME ----------
            GestureDetector(
              onTap: () {
                // go to MainPage and remove all old pages
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => MainPage()),
                  (route) => false,
                );
              },
              child: Container(
                width: double.infinity,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('Back to Home',
                    style: TextStyle(fontSize: 17, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade700)),
          Spacer(),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
