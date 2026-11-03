import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// All login / sign up / logout work lives here.
// Screens never talk to Supabase Auth directly.

// short name for the Supabase connection (private to this file)
SupabaseClient get _supabase => Supabase.instance.client;

// Is someone logged in on this phone? (Supabase remembers it after restart)
bool isLoggedIn() {
  return _supabase.auth.currentUser != null;
}

// Create a new account. full_name is saved by our database trigger
// into the profiles table.
Future<void> signUp(String name, String email, String password) async {
  final response = await _supabase.auth.signUp(
    email: email,
    password: password,
    data: {'full_name': name},
  );
  // No session means Supabase wants the user to confirm the email first.
  // (We turned this off in Supabase, so it should not happen.)
  if (response.session == null) {
    throw AuthException('Please confirm your email, then log in.');
  }
  await loadProfile();
}

// Log in with email and password.
Future<void> signIn(String email, String password) async {
  await _supabase.auth.signInWithPassword(email: email, password: password);
  await loadProfile();
}

// Log out and forget everything that belonged to this user.
// The saved cart stays on the phone and comes back at the next login.
Future<void> signOut() async {
  await _supabase.auth.signOut();
  userId = '';
  userName = '';
  userEmail = '';
  userRole = 'customer';
  cartItems.clear();
  favoriteItems.clear();
  orders.clear();
  // empty the shop lists, so Home loads again after the next login
  // and puts back that user's saved cart
  products = [];
  listCategory = [];
  savedCartRestored = false;
}

// Read the logged-in user's name and role from the profiles table
// and save them in app_data.dart so every page can use them.
Future<void> loadProfile() async {
  final user = _supabase.auth.currentUser;
  if (user == null) return;
  userId = user.id; // set first: also works offline (the saved cart needs it)

  // fallback values, in case the profile has no name
  userEmail = user.email ?? '';
  userName = userEmail.split('@')[0];

  final profile = await _supabase
      .from('profiles')
      .select('full_name, role')
      .eq('id', user.id)
      .maybeSingle();

  if (profile != null) {
    final fullName = profile['full_name'];
    if (fullName != null && '$fullName'.isNotEmpty) {
      userName = fullName;
    }
    userRole = profile['role'] ?? 'customer';
  }
}

// Turn Supabase errors into short messages a customer understands.
String authErrorMessage(Object error) {
  if (error is AuthRetryableFetchException) {
    return 'No internet connection. Please try again.';
  }
  if (error is AuthException) {
    final message = error.message.toLowerCase();
    // Supabase gives the same error for "wrong password" and "no account",
    // so attackers cannot find out which emails are registered.
    if (message.contains('invalid login credentials')) {
      return 'Wrong email or password. New here? Tap Sign up.';
    }
    if (message.contains('already registered')) {
      return 'This email already has an account. Please log in.';
    }
    if (message.contains('password')) {
      return 'Password is too weak. Use at least 6 characters.';
    }
    if (message.contains('email')) {
      return 'Please enter a valid email';
    }
    return error.message;
  }
  return 'Something went wrong. Please check your internet.';
}
