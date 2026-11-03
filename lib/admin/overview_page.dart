import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/admin/admin_widgets.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/category_service.dart';
import 'package:su35_ecommerce_app/services/order_service.dart';
import 'package:su35_ecommerce_app/services/product_service.dart';
import 'package:su35_ecommerce_app/services/realtime_service.dart';
import 'package:su35_ecommerce_app/widgets/product_image.dart';
import 'package:su35_ecommerce_app/widgets/status_badge.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// First page of the dashboard: the shop's numbers at a glance.
class OverviewPage extends StatefulWidget {
  // lets a card open another menu page (1 = Categories, 2 = Products, 3 = Orders)
  final void Function(int index) onOpenPage;

  // opens Products with the "Low stock only" filter on
  final VoidCallback onOpenLowStock;

  const OverviewPage({super.key, required this.onOpenPage, required this.onOpenLowStock});

  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> {
  bool isLoading = true;
  String errorMessage = '';

  List allProducts = [];
  int categoryCount = 0;
  List allOrders = [];

  late RealtimeChannel liveOrders;
  late RealtimeChannel liveProducts;

  @override
  void initState() {
    super.initState();
    loadData();
    // the numbers update by themselves when orders or stock change
    liveOrders = watchTable('overview-orders', 'orders', () => loadData(quiet: true));
    liveProducts = watchTable('overview-products', 'products', () => loadData(quiet: true));
  }

  @override
  void dispose() {
    stopWatching(liveOrders);
    stopWatching(liveProducts);
    super.dispose();
  }

  // quiet = live update in the background: no spinner, keep what is on screen
  Future<void> loadData({bool quiet = false}) async {
    if (!quiet) {
      setState(() {
        isLoading = true;
        errorMessage = '';
      });
    }
    try {
      // load all three at the same time
      final results = await Future.wait([
        fetchAllProductsAdmin(),
        fetchAllCategoriesAdmin(),
        fetchAllOrders(),
      ]);
      allProducts = results[0];
      categoryCount = results[1].length;
      allOrders = results[2];
    } catch (e) {
      // a failed background update keeps the old numbers on screen
      if (!quiet) errorMessage = dbErrorMessage(e);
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

  // Paid money per day for the last 7 days, oldest first (for the chart).
  // Each item: {'day': DateTime (midnight), 'amount': 1234.0}
  List revenueLast7Days() {
    final now = DateTime.now();
    var days = [];
    for (int i = 6; i >= 0; i--) {
      days.add({'day': DateTime(now.year, now.month, now.day - i), 'amount': 0.0});
    }
    for (var order in allOrders) {
      if (order['paymentStatus'] != 'paid') continue;
      final created = order['createdAt'] as DateTime;
      final orderDay = DateTime(created.year, created.month, created.day);
      for (var day in days) {
        if (day['day'] == orderDay) day['amount'] = day['amount'] + order['total'];
      }
    }
    return days;
  }

  // Products shown in the app with stock at or below lowStockLimit, lowest first
  List lowStockProducts() {
    var result = [];
    for (var product in allProducts) {
      if (isLowStock(product)) result.add(product);
    }
    result.sort((a, b) => (a['stock'] as int).compareTo(b['stock'] as int));
    return result;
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
    final lowStock = lowStockProducts();

    return ListView(
      children: [
        buildPageHeader('Overview', 'Welcome back, $userName  -  updates live', [
          IconButton(onPressed: loadData, icon: Icon(Icons.refresh), tooltip: 'Refresh'),
        ]),

        // ---------- NUMBER CARDS ----------
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 25),
          child: Wrap(
            spacing: 15,
            runSpacing: 15,
            children: [
              buildStatCard('Products', '${allProducts.length}', Icons.inventory_2, Colors.red,
                  () => widget.onOpenPage(2)),
              buildStatCard('Categories', '$categoryCount', Icons.category, Colors.blue,
                  () => widget.onOpenPage(1)),
              buildStatCard('Orders', '${allOrders.length}', Icons.receipt_long, Colors.purple,
                  () => widget.onOpenPage(3)),
              buildStatCard('Pending orders', '${pendingCount()}', Icons.hourglass_top, Colors.orange,
                  () => widget.onOpenPage(3)),
              buildStatCard('Revenue (paid)', formatPrice(revenue()), Icons.payments, Colors.green,
                  () => widget.onOpenPage(3)),
              buildStatCard('Low stock', '${lowStock.length}', Icons.warning_amber,
                  lowStock.isEmpty ? Colors.grey : Colors.deepOrange, widget.onOpenLowStock),
            ],
          ),
        ),
        SizedBox(height: 15),

        // ---------- REVENUE CHART ----------
        buildRevenueChart(),

        // ---------- LOW STOCK ALERT (only when something is running low) ----------
        if (lowStock.isNotEmpty) buildLowStockCard(lowStock),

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

  // Bar chart: one bar per day, the tallest day fills the height.
  // Built from plain Containers, so no chart package is needed.
  // AnimatedContainer: when a payment arrives (live update), the bar grows smoothly.
  Widget buildRevenueChart() {
    final days = revenueLast7Days();
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const maxBarHeight = 130.0;

    double highest = 0;
    double weekTotal = 0;
    for (var day in days) {
      if (day['amount'] > highest) highest = day['amount'];
      weekTotal = weekTotal + day['amount'];
    }

    return buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bar_chart, color: Colors.red),
              SizedBox(width: 8),
              Text('Revenue - last 7 days', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Spacer(),
              Text(formatPrice(weekTotal),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green.shade700)),
            ],
          ),
          Text('Paid orders, by order date', style: TextStyle(color: Colors.grey.shade700)),
          SizedBox(height: 15),
          SizedBox(
            height: 200,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var day in days)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(shortMoney(day['amount']),
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                        SizedBox(height: 4),
                        AnimatedContainer(
                          duration: Duration(milliseconds: 500),
                          // empty days get a thin line, so every day is visible
                          height: highest == 0 ? 2 : (maxBarHeight * day['amount'] / highest).clamp(2.0, maxBarHeight),
                          margin: EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            // today in strong red, other days lighter
                            color: day == days.last ? Colors.red : Colors.red.shade200,
                            borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(weekdays[(day['day'] as DateTime).weekday - 1],
                            style: TextStyle(fontWeight: day == days.last ? FontWeight.bold : null)),
                        Text('${day['day'].day}/${day['day'].month}',
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Short money for the chart labels: 0 -> '-', 850 -> '$850', 4999 -> '$5.0k'
  String shortMoney(double amount) {
    if (amount == 0) return '-';
    if (amount < 1000) return '\$${amount.round()}';
    return '\$${(amount / 1000).toStringAsFixed(1)}k';
  }

  // Products that need new stock soon. Shows at most 5, the button opens the full list.
  Widget buildLowStockCard(List lowStock) {
    return buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber, color: Colors.deepOrange),
              SizedBox(width: 8),
              Text('Running low (${lowStock.length})',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Spacer(),
              TextButton(
                onPressed: widget.onOpenLowStock,
                child: Text('View all', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
          Text('Products shown in the app with $lowStockLimit or fewer left. Edit a product to add stock.',
              style: TextStyle(color: Colors.grey.shade700)),
          SizedBox(height: 5),
          for (var product in lowStock.take(5))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ProductImage('${product['image_url'] ?? ''}', width: 40, height: 40),
              title: Text('${product['name']}', maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text('${product['categories']?['name'] ?? '-'}'),
              trailing: buildStockBadge(product['stock']),
            ),
        ],
      ),
    );
  }

  // One number card. Clicking it opens the related page.
  Widget buildStatCard(String label, String value, IconData icon, MaterialColor color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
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
