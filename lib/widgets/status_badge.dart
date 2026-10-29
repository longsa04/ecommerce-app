import 'package:flutter/material.dart';

// Small coloured label for an order status, e.g. 'shipped' -> purple "Shipped".
// Used by My Orders (customer app) and the Orders pages (admin).
class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    MaterialColor color = statusColor(status);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.shade100,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        capitalize(status),
        style: TextStyle(fontSize: 12, color: color.shade900, fontWeight: FontWeight.bold),
      ),
    );
  }
}

// Each status (and payment status) has its own colour.
MaterialColor statusColor(String status) {
  if (status == 'pending' || status == 'unpaid') return Colors.orange;
  if (status == 'processing') return Colors.blue;
  if (status == 'shipped') return Colors.purple;
  if (status == 'delivered' || status == 'paid') return Colors.green;
  if (status == 'failed') return Colors.red;
  return Colors.grey; // cancelled
}

// 'shipped' -> 'Shipped'
String capitalize(String text) {
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1);
}

// All order statuses, in the order they happen.
const List<String> orderStatuses = ['pending', 'processing', 'shipped', 'delivered', 'cancelled'];
