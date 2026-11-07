import 'package:supabase_flutter/supabase_flutter.dart';

// =====================================================
// ADMIN ONLY: the list of user accounts (Customers page).
// The RLS rule "admin reads all" on profiles allows this;
// a customer only ever gets their own row.
// Passwords are NOT here: Supabase Auth keeps them (encrypted).
// =====================================================

// All accounts, newest first: id, full_name, email, role, created_at
Future<List> fetchAllProfiles() async {
  return await Supabase.instance.client
      .from('profiles')
      .select('id, full_name, email, role, created_at')
      .order('created_at', ascending: false);
}
