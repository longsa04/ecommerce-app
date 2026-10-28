import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/core/supabase_config.dart';
import 'package:su35_ecommerce_app/services/auth_service.dart';
import 'package:su35_ecommerce_app/views/login_page.dart';
import 'package:su35_ecommerce_app/views/main_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// main is async because we must connect to Supabase before the app starts.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );

  // Already logged in from last time? Load the name for the Profile page.
  if (isLoggedIn()) {
    try {
      await loadProfile();
    } catch (e) {
      // no internet: the email from the saved session is still shown
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
      // Skip the Login page if the user is still logged in
      home: isLoggedIn() ? MainPage() : LoginPage(),
    );
  }
}
