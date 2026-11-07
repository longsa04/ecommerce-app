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

// =====================================================
// PASSWORDS
// Passwords are kept (encrypted) by Supabase Auth, not in our tables.
// Nobody - not even the admin - can see or choose a customer's password.
// =====================================================

// Logged-in user changes their own password.
// We check the current password first (by logging in again), so someone
// who picks up an unlocked phone cannot change it.
Future<void> changePassword(String currentPassword, String newPassword) async {
  final email = _supabase.auth.currentUser?.email ?? userEmail;
  try {
    await _supabase.auth.signInWithPassword(email: email, password: currentPassword);
  } on AuthException {
    throw AuthException('Your current password is not correct.');
  }
  await _supabase.auth.updateUser(UserAttributes(password: newPassword));
}

// Forgot password, step 1: Supabase emails a 6-digit code.
// The admin's "Send password reset email" button uses this too.
// For safety Supabase answers "ok" even if no account has this email.
Future<void> sendPasswordResetCode(String email) async {
  await _supabase.auth.resetPasswordForEmail(email);
}

// Forgot password, step 2: check the code, set the new password,
// then log out so the customer logs in with the new password.
Future<void> resetPasswordWithCode(String email, String code, String newPassword) async {
  // a correct code logs the user in for a moment
  await _supabase.auth.verifyOTP(email: email, token: code, type: OtpType.recovery);
  try {
    await _supabase.auth.updateUser(UserAttributes(password: newPassword));
  } finally {
    // never stay logged in halfway through: always log out again
    await signOut();
  }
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
    // password reset and change password (checked first, because
    // these messages also contain the word "password")
    if (message.contains('current password')) {
      return error.message;
    }
    if (message.contains('should be different')) {
      return 'The new password must be different from the old one.';
    }
    if (message.contains('expired') || (message.contains('invalid') && message.contains('token'))) {
      return 'The code is wrong or has expired. Please request a new code.';
    }
    if (message.contains('rate limit') || error.statusCode == '429') {
      return 'Too many emails were sent. Please wait a few minutes and try again.';
    }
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
