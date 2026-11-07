import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/admin/admin_widgets.dart';
import 'package:su35_ecommerce_app/admin/order_detail_page.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/auth_service.dart';
import 'package:su35_ecommerce_app/services/order_service.dart';
import 'package:su35_ecommerce_app/widgets/status_badge.dart';

// One customer: account info, numbers, all their orders,
// and the "Send password reset email" button.
class CustomerDetailPage extends StatefulWidget {
  final Map customer; // profiles row
  final List orders; // this customer's orders, newest first

  const CustomerDetailPage({super.key, required this.customer, required this.orders});

  @override
  State<CustomerDetailPage> createState() => _CustomerDetailPageState();
}

class _CustomerDetailPageState extends State<CustomerDetailPage> {
  Map get customer => widget.customer;
  List get orders => widget.orders;

  Future<void> openOrder(Map order) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => OrderDetailPage(order: order)),
    );
    setState(() {}); // the status may have changed
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(customerName(customer), style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(vertical: 10),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 900),
              child: Column(
                children: [
                  buildAccountCard(),
                  buildOrdersCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- ACCOUNT ----------
  Widget buildAccountCard() {
    int paidOrders = 0;
    for (var order in orders) {
      if (order['paymentStatus'] == 'paid') paidOrders++;
    }

    return buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              buildAvatar(customer, radius: 28),
              SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(customerName(customer), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('${customer['email'] ?? ''}', style: TextStyle(color: Colors.grey.shade700)),
                  ],
                ),
              ),
              buildRoleBadge('${customer['role']}'),
            ],
          ),
          SizedBox(height: 15),
          Wrap(
            spacing: 30,
            runSpacing: 10,
            children: [
              buildNumber('Joined', formatDate(customer['created_at']).split(' ')[0]),
              buildNumber('Orders', '${orders.length}'),
              buildNumber('Paid orders', '$paidOrders'),
              buildNumber('Spent (paid)', formatPrice(totalPaid(orders))),
            ],
          ),
          Divider(height: 30),
          // ---------- PASSWORD HELP ----------
          Text('Password help', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text(
            'The shop never sees or sets a customer\'s password. If the customer forgot it, '
            'send a reset email: they get a code and choose a new password in the app '
            '(Login > Forgot password?).',
            style: TextStyle(color: Colors.grey.shade700),
          ),
          SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => sendResetEmail(context, customer),
            icon: Icon(Icons.lock_reset),
            label: Text('Send password reset email'),
          ),
        ],
      ),
    );
  }

  Widget buildNumber(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: Colors.grey.shade700)),
      ],
    );
  }

  // ---------- ORDERS ----------
  Widget buildOrdersCard() {
    return buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Orders (${orders.length})', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          if (orders.isEmpty)
            Padding(
              padding: EdgeInsets.all(20),
              child: Text('No orders yet', style: TextStyle(color: Colors.grey)),
            ),
          for (var order in orders)
            ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: () => openOrder(order),
              leading: Icon(Icons.receipt, color: Colors.grey),
              title: Text('${order['id']}  -  ${(order['items'] as List).length} items'),
              subtitle: Text('${order['date']}  |  ${order['payment']}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(formatPrice(order['total']), style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(width: 10),
                  StatusBadge('${order['paymentStatus']}'),
                  SizedBox(width: 6),
                  StatusBadge('${order['status']}'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// =====================================================
// Small helpers, also used by the Customers list
// =====================================================

// Name, or the start of the email if the account has no name
String customerName(Map customer) {
  final name = '${customer['full_name'] ?? ''}'.trim();
  if (name.isNotEmpty) return name;
  return '${customer['email'] ?? '?'}'.split('@')[0];
}

// Money from paid orders only
double totalPaid(List orders) {
  double total = 0;
  for (var order in orders) {
    if (order['paymentStatus'] == 'paid') total = total + order['total'];
  }
  return total;
}

// Circle with the first letter of the name
Widget buildAvatar(Map customer, {double radius = 16}) {
  final name = customerName(customer);
  return CircleAvatar(
    radius: radius,
    backgroundColor: customer['role'] == 'admin' ? Colors.black : Colors.red,
    child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: radius * 0.9)),
  );
}

// "Customer" (grey) or "Admin" (black)
Widget buildRoleBadge(String role) {
  bool isAdmin = role == 'admin';
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: isAdmin ? Colors.black : Colors.grey.shade200,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(capitalize(role),
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isAdmin ? Colors.white : Colors.black87)),
  );
}

// Ask "Are you sure?", then let Supabase email a reset code to the customer.
Future<void> sendResetEmail(BuildContext context, Map customer) async {
  final email = '${customer['email'] ?? ''}';
  if (email.isEmpty) {
    showSnack(context, 'This account has no email.');
    return;
  }
  bool ok = await confirmDialog(
    context,
    'Send password reset email',
    'Send a password reset code to $email?\n\n'
        'The customer opens the app, taps "Forgot password?" on the login page, '
        'types the code and chooses a new password. You will not see the password.',
    'Send email',
  );
  if (!ok) return;
  try {
    await sendPasswordResetCode(email);
    if (context.mounted) showSnack(context, 'Reset email sent to $email');
  } catch (e) {
    if (context.mounted) showSnack(context, authErrorMessage(e));
  }
}
