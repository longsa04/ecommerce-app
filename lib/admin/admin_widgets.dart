import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Small pieces used by every admin page, so we only write them once.

// Title at the top of a page, with buttons on the right.
Widget buildPageHeader(String title, String subtitle, List<Widget> actions) {
  return Padding(
    padding: EdgeInsets.fromLTRB(25, 20, 25, 10),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              Text(subtitle, style: TextStyle(color: Colors.grey.shade700)),
            ],
          ),
        ),
        ...actions,
      ],
    ),
  );
}

// White box with rounded corners and a soft shadow.
Widget buildCard({required Widget child, EdgeInsets? padding}) {
  return Container(
    width: double.infinity,
    margin: EdgeInsets.symmetric(horizontal: 25, vertical: 8),
    padding: padding ?? EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 6)],
    ),
    child: child,
  );
}

// Spinner, or error message with Retry, while a page loads.
Widget buildLoadingOrError(bool isLoading, String errorMessage, VoidCallback onRetry) {
  if (isLoading) {
    return Center(child: CircularProgressIndicator());
  }
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.wifi_off, size: 60, color: Colors.grey),
        SizedBox(height: 10),
        Text(errorMessage, style: TextStyle(color: Colors.grey)),
        SizedBox(height: 10),
        ElevatedButton(onPressed: onRetry, child: Text('Retry')),
      ],
    ),
  );
}

// Turn database errors into messages the admin understands.
// The codes come from PostgreSQL.
String dbErrorMessage(Object error) {
  if (error is PostgrestException) {
    if (error.code == '23503') {
      // foreign key: something else still uses this row
      return 'Cannot delete: it is still used by other records. Hide it instead.';
    }
    if (error.code == '23505') {
      return 'This name already exists. Please use another name.';
    }
    if (error.code == '42501') {
      return 'Not allowed. Only admins can do this.';
    }
    return error.message;
  }
  if (error is StorageException) {
    return 'Image upload failed: ${error.message}';
  }
  return 'Something went wrong. Please check your internet.';
}

void showSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

// Ask "Are you sure?" and return true if the admin pressed the red button.
Future<bool> confirmDialog(BuildContext context, String title, String message, String buttonText) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(buttonText, style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );
  return result ?? false;
}
