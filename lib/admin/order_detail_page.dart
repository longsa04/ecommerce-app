import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/admin/admin_widgets.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/order_service.dart';
import 'package:su35_ecommerce_app/widgets/status_badge.dart';

// One order: customer info, items, and buttons to change its status.
class OrderDetailPage extends StatefulWidget {
  final Map order;

  const OrderDetailPage({super.key, required this.order});

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  late String selectedStatus;
  bool isSaving = false;
  bool changed = false; // tells the Orders page to reload when we go back

  Map get order => widget.order;

  @override
  void initState() {
    super.initState();
    selectedStatus = order['status'];
  }

  Future<void> saveStatus() async {
    setState(() {
      isSaving = true;
    });
    try {
      await updateOrderStatus(order['dbId'], selectedStatus);
      order['status'] = selectedStatus;
      changed = true;
      // the database puts the stock back when an order is cancelled (04_stock.sql)
      String message = 'Status changed to ${capitalize(selectedStatus)}';
      if (selectedStatus == 'cancelled') message = 'Order cancelled. Its items are back in stock.';
      if (mounted) showSnack(context, message);
    } catch (e) {
      if (mounted) showSnack(context, dbErrorMessage(e));
    }
    if (!mounted) return;
    setState(() {
      isSaving = false;
    });
  }

  // For Cash on Delivery: cash was received
  Future<void> markPaid() async {
    bool ok = await confirmDialog(context, 'Mark as paid',
        'Confirm you received ${formatPrice(order['total'])} for order ${order['id']}?', 'Mark paid');
    if (!ok) return;
    try {
      await markOrderPaid(order['dbId']);
      changed = true;
      setState(() {
        order['paymentStatus'] = 'paid';
      });
    } catch (e) {
      if (mounted) showSnack(context, dbErrorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = order['items'] as List;

    // PopScope sends "changed" back to the Orders page when going back
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) Navigator.pop(context, changed);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Order ${order['id']}', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        body: ListView(
          padding: EdgeInsets.symmetric(vertical: 10),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 900),
                child: Column(
                  children: [
                    buildStatusCard(),
                    buildCustomerCard(),
                    buildItemsCard(items),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- STATUS + PAYMENT ----------
  Widget buildStatusCard() {
    return buildCard(
      child: Wrap(
        spacing: 20,
        runSpacing: 15,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Order status: ', style: TextStyle(fontWeight: FontWeight.bold)),
              DropdownButton<String>(
                value: selectedStatus,
                items: [
                  for (var status in orderStatuses)
                    DropdownMenuItem(value: status, child: StatusBadge(status)),
                ],
                onChanged: isSaving
                    ? null
                    : (value) {
                        setState(() {
                          selectedStatus = value!;
                        });
                      },
              ),
              SizedBox(width: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                // only active when a different status is chosen
                onPressed: isSaving || selectedStatus == order['status'] ? null : saveStatus,
                child: Text(isSaving ? 'Saving...' : 'Update status'),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Payment: ', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('${order['payment']}  '),
              StatusBadge('${order['paymentStatus']}'),
              if (order['paymentStatus'] != 'paid') ...[
                SizedBox(width: 10),
                OutlinedButton(onPressed: markPaid, child: Text('Mark as paid')),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ---------- CUSTOMER ----------
  Widget buildCustomerCard() {
    return buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Customer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          buildInfoRow(Icons.person, 'Name', '${order['name']}'),
          buildInfoRow(Icons.phone, 'Phone', '${order['phone']}'),
          buildInfoRow(Icons.location_on, 'Address', '${order['address']}'),
          buildInfoRow(Icons.calendar_today, 'Ordered', '${order['date']}'),
        ],
      ),
    );
  }

  Widget buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          SizedBox(width: 8),
          SizedBox(width: 80, child: Text(label, style: TextStyle(color: Colors.grey.shade700))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  // ---------- ITEMS ----------
  Widget buildItemsCard(List items) {
    return buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          SizedBox(height: 5),
          for (var item in items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${item['name']}'),
              subtitle: Text('${formatPrice(item['price'])} x ${item['qty']}'),
              trailing: Text(formatPrice(item['price'] * item['qty']),
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          Divider(),
          Row(
            children: [
              Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Spacer(),
              Text(formatPrice(order['total']),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
            ],
          ),
        ],
      ),
    );
  }
}
