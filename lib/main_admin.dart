import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/admin/admin_login_page.dart';
import 'package:su35_ecommerce_app/admin/admin_shell.dart';
import 'package:su35_ecommerce_app/core/supabase_config.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// =====================================================
// ADMIN DASHBOARD - start file.
// Run it in Chrome with:
//   flutter run -d chrome -t lib/main_admin.dart
// (-t means "start from this file instead of main.dart")
// =====================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );

  // Still logged in from last time? Load the role to check admin.
  if (isLoggedIn()) {
    try {
      await loadProfile();
    } catch (e) {
      // no internet: the login page will show
    }
  }

  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '2YN Specter Admin',
      theme: ThemeData(
        colorSchemeSeed: Colors.red,
        scaffoldBackgroundColor: Colors.grey.shade100,
        appBarTheme: AppBarTheme(backgroundColor: Colors.white),
      ),
      // Only an admin goes straight to the dashboard
      home: isLoggedIn() && userRole == 'admin' ? AdminShell() : AdminLoginPage(),
    );
  }
}
