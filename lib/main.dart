import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/admin/admin_shell.dart';
import 'package:su35_ecommerce_app/core/supabase_config.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/auth_service.dart';
import 'package:su35_ecommerce_app/views/login_page.dart';
import 'package:su35_ecommerce_app/views/main_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ONE app, two ways to use it:
//   phone (Android)  -> customers only: the shop
//   web (Chrome/Edge) -> admin login opens the admin dashboard
//                        (a customer login on the web opens the shop)

// main is async because we must connect to Supabase before the app starts.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );

  // Already logged in from last time? Load the name and role.
  if (isLoggedIn()) {
    try {
      await loadProfile();
    } catch (e) {
      // no internet: the email from the saved session is still shown
    }
    // An admin session on the phone is not allowed: log out (see login_page.dart)
    if (userRole == 'admin' && !kIsWeb) {
      await signOut();
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // First page: Login, or skip it if the user is still logged in
  Widget firstPage() {
    if (!isLoggedIn()) return LoginPage();
    if (userRole == 'admin') return AdminShell();
    return MainPage();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '2YN Specter',
      theme: ThemeData(
        colorSchemeSeed: Colors.red,
        scaffoldBackgroundColor: Colors.grey.shade50,
        appBarTheme: AppBarTheme(backgroundColor: Colors.white),
      ),
      home: firstPage(),
    );
  }
}
