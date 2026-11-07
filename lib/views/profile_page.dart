import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/auth_service.dart';
import 'package:su35_ecommerce_app/services/order_service.dart';
import 'package:su35_ecommerce_app/views/change_password_page.dart';
import 'package:su35_ecommerce_app/views/login_page.dart';
import 'package:su35_ecommerce_app/views/my_orders_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    loadOrderCount();
  }

  // Load the orders so the "My Orders" count is correct.
  Future<void> loadOrderCount() async {
    try {
      orders = await fetchMyOrders();
    } catch (e) {
      // no internet: keep the old count
    }
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        children: [
          // ---------- USER HEADER ----------
          Container(
            margin: EdgeInsets.all(15),
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.red,
                  child: Text(
                    // first letter of the name ('?' if there is no name)
                    userName.isEmpty ? '?' : userName[0].toUpperCase(),
                    style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(width: 15),
                // Expanded + ellipsis so a long email does not overflow
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(userName,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text(userEmail, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ---------- MENU ----------
          buildMenuItem(
            icon: Icons.receipt_long,
            title: 'My Orders',
            trailingText: '${orders.length}',
            onTap: () {
              // when we come back, redraw so the count is up to date
              Navigator.push(context, MaterialPageRoute(builder: (context) => MyOrdersPage()))
                  .then((value) => setState(() {}));
            },
          ),
          buildMenuItem(
            icon: Icons.favorite,
            title: 'My Favorites',
            trailingText: '${favoriteItems.length}',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Open the Favorite tab to see them')),
              );
            },
          ),
          buildMenuItem(
            icon: Icons.lock_reset,
            title: 'Change Password',
            trailingText: '',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => ChangePasswordPage()));
            },
          ),
          buildMenuItem(
            icon: Icons.info_outline,
            title: 'About 2YN Specter',
            trailingText: '',
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('2YN Specter'),
                  content: Text('Your shop for laptops, gaming laptops, monitors and gear.\n\nVersion 1.0'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('OK'),
                    ),
                  ],
                ),
              );
            },
          ),
          buildMenuItem(
            icon: Icons.logout,
            title: 'Logout',
            trailingText: '',
            onTap: confirmLogout,
          ),
        ],
      ),
    );
  }

  // Ask "Are you sure?" before logging out
  void confirmLogout() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Logout'),
        content: Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext), // close dialog only
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              // sign out from Supabase and clear cart, favorites, orders
              await signOut();
              if (!mounted) return;
              // go to Login and remove all old pages
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => LoginPage()),
                (route) => false,
              );
            },
            child: Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // One row in the menu
  Widget buildMenuItem({
    required IconData icon,
    required String title,
    required String trailingText,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 4)],
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.red),
        title: Text(title),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(trailingText, style: TextStyle(color: Colors.grey)),
            Icon(Icons.chevron_right),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
