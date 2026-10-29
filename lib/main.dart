import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/admin/admin_shell.dart';
import 'package:su35_ecommerce_app/core/supabase_config.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/auth_service.dart';
import 'package:su35_ecommerce_app/views/login_page.dart';
import 'package:su35_ecommerce_app/views/main_page.dart';
import 'package:su35_ecommerce_app/widgets/phone_frame.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ONE app for everyone:
//   customer login -> the shop (inside a phone frame on a laptop browser)
//   admin login    -> the admin dashboard (full browser width)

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
  }
  adminMode.value = isLoggedIn() && userRole == 'admin';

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
      // builder wraps EVERY page. It redraws when adminMode changes:
      // phone frame for customers, full width for the admin dashboard.
      builder: (context, child) {
        return ValueListenableBuilder<bool>(
          valueListenable: adminMode,
          builder: (context, isAdmin, _) => PhoneFrame(enabled: !isAdmin, child: child!),
        );
      },
      home: firstPage(),
    );
  }
}
