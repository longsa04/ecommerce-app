import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/admin/admin_widgets.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/category_service.dart';
import 'package:su35_ecommerce_app/services/order_service.dart';
import 'package:su35_ecommerce_app/services/product_service.dart';
import 'package:su35_ecommerce_app/widgets/status_badge.dart';

// First page of the dashboard: the shop's numbers at a glance.
class OverviewPage extends StatefulWidget {
  // lets a card open another menu page (1 = Categories, 2 = Products, 3 = Orders)
  final void Function(int index) onOpenPage;

  const OverviewPage({super.key, required this.onOpenPage});

  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> {
  bool isLoading = true;
  String errorMessage = '';

  int productCount = 0;
  int categoryCount = 0;
  List allOrders = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });
    try {
      // load all three at the same time
      final results = await Future.wait([
        fetchAllProductsAdmin(),
        fetchAllCategoriesAdmin(),
        fetchAllOrders(),
      ]);
      productCount = results[0].length;
      categoryCount = results[1].length;
      allOrders = results[2];
    } catch (e) {
      errorMessage = dbErrorMessage(e);
    }
    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  // Money from paid orders only
  double revenue() {
    double total = 0;
    for (var order in allOrders) {
      if (order['paymentStatus'] == 'paid') {
        total = total + order['total'];
      }
    }
    return total;
  }

  int pendingCount() {
    int count = 0;
    for (var order in allOrders) {
      if (order['status'] == 'pending') count++;
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading || errorMessage.isNotEmpty) {
      return buildLoadingOrError(isLoading, errorMessage, loadData);
    }

    // the 5 newest orders (the list is already newest first)
    final latestOrders = allOrders.take(5).toList();

    return ListView(
      children: [
        buildPageHeader('Overview', 'Welcome back, $userName', [
          IconButton(onPressed: loadData, icon: Icon(Icons.refresh), tooltip: 'Refresh'),
        ]),

        // ---------- NUMBER CARDS ----------
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 25),
          child: Wrap(
            spacing: 15,
            runSpacing: 15,
            children: [
              buildStatCard('Products', '$productCount', Icons.inventory_2, Colors.red, 2),
              buildStatCard('Categories', '$categoryCount', Icons.category, Colors.blue, 1),
              buildStatCard('Orders', '${allOrders.length}', Icons.receipt_long, Colors.purple, 3),
              buildStatCard('Pending orders', '${pendingCount()}', Icons.hourglass_top, Colors.orange, 3),
              buildStatCard('Revenue (paid)', formatPrice(revenue()), Icons.payments, Colors.green, 3),
            ],
          ),
        ),
        SizedBox(height: 15),

        // ---------- LATEST ORDERS ----------
        buildCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Latest orders', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Spacer(),
                  TextButton(
                    onPressed: () => widget.onOpenPage(3),
                    child: Text('View all orders', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
              if (latestOrders.isEmpty)
                Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No orders yet', style: TextStyle(color: Colors.grey)),
                ),
              for (var order in latestOrders)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.receipt, color: Colors.grey),
                  title: Text('${order['id']}  -  ${order['name']}'),
                  subtitle: Text('${order['date']}  |  ${order['payment']}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(formatPrice(order['total']), style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(width: 15),
                      StatusBadge('${order['status']}'),
                    ],
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: 20),
      ],
    );
  }

  // One number card. Clicking it opens the related page.
  Widget buildStatCard(String label, String value, IconData icon, MaterialColor color, int pageIndex) {
    return InkWell(
      onTap: () => widget.onOpenPage(pageIndex),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 210,
        padding: EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 6)],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color.shade50,
              child: Icon(icon, color: color),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(label, style: TextStyle(color: Colors.grey.shade700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
