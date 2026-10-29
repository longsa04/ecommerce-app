import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/admin/categories_page.dart';
import 'package:su35_ecommerce_app/admin/orders_page.dart';
import 'package:su35_ecommerce_app/admin/overview_page.dart';
import 'package:su35_ecommerce_app/admin/products_page.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/auth_service.dart';
import 'package:su35_ecommerce_app/views/login_page.dart';

// The dashboard frame: top bar + side menu on the left + the selected page.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int index = 0; // which menu item is selected

  // Change page from inside a page (e.g. Overview "View all orders")
  void openPage(int newIndex) {
    setState(() {
      index = newIndex;
    });
  }

  Widget buildPage() {
    if (index == 1) return CategoriesPage();
    if (index == 2) return ProductsPage();
    if (index == 3) return OrdersPage();
    return OverviewPage(onOpenPage: openPage);
  }

  Future<void> logout() async {
    await signOut(); // also switches back to the phone frame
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
              NavigationRailDestination(icon: Icon(Icons.receipt_long), label: Text('Orders')),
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
