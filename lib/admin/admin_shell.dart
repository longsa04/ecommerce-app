import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/admin/categories_page.dart';
import 'package:su35_ecommerce_app/admin/customers_page.dart';
import 'package:su35_ecommerce_app/admin/orders_page.dart';
import 'package:su35_ecommerce_app/admin/overview_page.dart';
import 'package:su35_ecommerce_app/admin/products_page.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/auth_service.dart';
import 'package:su35_ecommerce_app/services/realtime_service.dart';
import 'package:su35_ecommerce_app/views/login_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// The dashboard frame: top bar + side menu on the left + the selected page.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int index = 0; // which menu item is selected
  bool lowStockOnly = false; // open Products with the low stock filter on
  int newOrderCount = 0; // red badge on "Orders" until the admin opens it

  late RealtimeChannel liveNewOrders;

  @override
  void initState() {
    super.initState();
    // whatever page is open: tell the admin when a customer places an order
    liveNewOrders = watchNewOrders('admin-new-orders', showNewOrder);
  }

  @override
  void dispose() {
    stopWatching(liveNewOrders);
    super.dispose();
  }

  void showNewOrder(Map order) {
    if (!mounted) return;
    setState(() {
      if (index != 3) newOrderCount++;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green.shade700,
        duration: Duration(seconds: 5),
        content: Row(
          children: [
            Icon(Icons.notifications_active, color: Colors.white),
            SizedBox(width: 10),
            Text('New order ${order['order_code']} from ${order['customer_name']}'),
          ],
        ),
        action: SnackBarAction(label: 'View', textColor: Colors.white, onPressed: () => openPage(3)),
      ),
    );
  }

  // Change page from inside a page (e.g. Overview "View all orders")
  void openPage(int newIndex) {
    setState(() {
      index = newIndex;
      lowStockOnly = false;
      if (newIndex == 3) newOrderCount = 0;
    });
  }

  // Overview "Low stock" card: Products page with only the low stock products
  void openLowStock() {
    setState(() {
      index = 2;
      lowStockOnly = true;
    });
  }

  Widget buildPage() {
    if (index == 1) return CategoriesPage();
    // the key makes a fresh page when the filter changes
    if (index == 2) return ProductsPage(key: ValueKey(lowStockOnly), lowStockOnly: lowStockOnly);
    if (index == 3) return OrdersPage();
    if (index == 4) return CustomersPage();
    return OverviewPage(onOpenPage: openPage, onOpenLowStock: openLowStock);
  }

  Future<void> logout() async {
    await signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // wide screen (laptop): show labels next to the icons
    bool isWide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.admin_panel_settings, color: Colors.red),
            SizedBox(width: 8),
            Text('2YN Specter Admin', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          if (isWide) Text(userEmail, style: TextStyle(color: Colors.grey.shade700)),
          SizedBox(width: 10),
          TextButton.icon(
            onPressed: logout,
            icon: Icon(Icons.logout, color: Colors.red),
            label: Text('Logout', style: TextStyle(color: Colors.red)),
          ),
          SizedBox(width: 10),
        ],
      ),
      body: Row(
        children: [
          NavigationRail(
            extended: isWide,
            backgroundColor: Colors.white,
            selectedIndex: index,
            onDestinationSelected: openPage,
            selectedIconTheme: IconThemeData(color: Colors.red),
            selectedLabelTextStyle: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            destinations: [
              NavigationRailDestination(icon: Icon(Icons.dashboard), label: Text('Overview')),
              NavigationRailDestination(icon: Icon(Icons.category), label: Text('Categories')),
              NavigationRailDestination(icon: Icon(Icons.inventory_2), label: Text('Products')),
              NavigationRailDestination(
                icon: Badge(
                  isLabelVisible: newOrderCount > 0,
                  label: Text('$newOrderCount'),
                  child: Icon(Icons.receipt_long),
                ),
                label: Text('Orders'),
              ),
              NavigationRailDestination(icon: Icon(Icons.people), label: Text('Customers')),
            ],
          ),
          VerticalDivider(width: 1),
          // the selected page fills the rest of the screen
          Expanded(child: buildPage()),
        ],
      ),
    );
  }
}
