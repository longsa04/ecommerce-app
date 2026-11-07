import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/services/auth_service.dart';

// Profile > Change Password.
// The customer types the current password once and the new one twice.
class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final currentController = TextEditingController();
  final newController = TextEditingController();
  final confirmController = TextEditingController();

  bool isObscure = true;
  bool isSaving = false;

  Future<void> save() async {
    String current = currentController.text;
    String newPassword = newController.text;

    // simple checks first, so we do not call Supabase for nothing
    if (current.isEmpty || newPassword.isEmpty || confirmController.text.isEmpty) {
      showMessage('Please fill in all fields');
      return;
    }
    if (newPassword.length < 6) {
      showMessage('The new password needs at least 6 characters');
      return;
    }
    if (newPassword != confirmController.text) {
      showMessage('The two new passwords are not the same');
      return;
    }

    setState(() {
      isSaving = true;
    });
    try {
      await changePassword(current, newPassword);
      if (!mounted) return;
      showMessage('Password changed');
      Navigator.pop(context);
      return;
    } catch (e) {
      showMessage(authErrorMessage(e));
    }
    if (!mounted) return;
    setState(() {
      isSaving = false;
    });
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Change Password', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          buildPasswordField(currentController, 'Current password', Icons.lock_outline),
          SizedBox(height: 15),
          buildPasswordField(newController, 'New password (at least 6 characters)', Icons.lock),
          SizedBox(height: 15),
          buildPasswordField(confirmController, 'Type the new password again', Icons.lock),
          SizedBox(height: 25),
          GestureDetector(
            // do nothing while saving, so it is not sent twice
            onTap: isSaving ? null : save,
            child: Container(
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              child: isSaving
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                    )
                  : Text('Save New Password',
                      style: TextStyle(fontSize: 17, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  // One password box. The eye button shows / hides all three.
  Widget buildPasswordField(TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      obscureText: isObscure,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(),
        suffixIcon: IconButton(
          onPressed: () {
            setState(() {
              isObscure = !isObscure;
            });
          },
          icon: Icon(isObscure ? Icons.visibility_off : Icons.remove_red_eye),
        ),
      ),
    );
  }
}
