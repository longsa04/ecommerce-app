import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/services/auth_service.dart';

// Login > Forgot password?
// Step 1: type your email -> Supabase emails a 6-digit code.
// Step 2: type the code and a new password -> log in with the new password.
// We use a code (not a link), so it works on any phone without extra setup.
class ForgotPasswordPage extends StatefulWidget {
  final String email; // filled from the login page, if typed there

  const ForgotPasswordPage({super.key, this.email = ''});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  late final emailController = TextEditingController(text: widget.email);
  final codeController = TextEditingController();
  final newController = TextEditingController();
  final confirmController = TextEditingController();

  bool codeSent = false; // false = step 1, true = step 2
  bool isLoading = false;
  bool isObscure = true;

  // ---------- STEP 1 ----------
  Future<void> sendCode() async {
    String email = emailController.text.trim();
    if (!email.contains('@')) {
      showMessage('Please enter a valid email');
      return;
    }
    setState(() {
      isLoading = true;
    });
    try {
      await sendPasswordResetCode(email);
      codeSent = true;
      showMessage('If an account uses this email, a code was sent to it.');
    } catch (e) {
      showMessage(authErrorMessage(e));
    }
    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  // ---------- STEP 2 ----------
  Future<void> resetPassword() async {
    String code = codeController.text.trim();
    String newPassword = newController.text;

    // Supabase codes are digits only (6 by default)
    if (code.length < 6 || int.tryParse(code) == null) {
      showMessage('Please enter the code from the email');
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
      isLoading = true;
    });
    try {
      await resetPasswordWithCode(emailController.text.trim(), code, newPassword);
      if (!mounted) return;
      showMessage('Password changed. Please log in with your new password.');
      Navigator.pop(context); // back to Login
      return;
    } catch (e) {
      showMessage(authErrorMessage(e));
    }
    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  void showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Forgot Password', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          Icon(Icons.lock_reset, size: 80, color: Colors.red),
          SizedBox(height: 10),
          Text(
            codeSent
                ? 'Check your email for the code, then choose a new password.'
                : 'Enter your email. We will send you a code to reset your password.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
          ),
          SizedBox(height: 25),
          TextField(
            controller: emailController,
            enabled: !codeSent, // locked in step 2
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email),
              border: OutlineInputBorder(),
            ),
          ),

          // ---------- STEP 2 FIELDS ----------
          if (codeSent) ...[
            SizedBox(height: 15),
            TextField(
              controller: codeController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Code from the email',
                prefixIcon: Icon(Icons.pin),
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 15),
            buildPasswordField(newController, 'New password (at least 6 characters)'),
            SizedBox(height: 15),
            buildPasswordField(confirmController, 'Type the new password again'),
          ],

          SizedBox(height: 25),
          GestureDetector(
            onTap: isLoading ? null : (codeSent ? resetPassword : sendCode),
            child: Container(
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              child: isLoading
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                    )
                  : Text(codeSent ? 'Set New Password' : 'Send Code',
                      style: TextStyle(fontSize: 17, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),

          // wrong email, or the code did not arrive
          if (codeSent)
            TextButton(
              onPressed: isLoading
                  ? null
                  : () {
                      setState(() {
                        codeSent = false;
                        codeController.clear();
                      });
                    },
              child: Text('Use another email or send a new code', style: TextStyle(color: Colors.red)),
            ),
        ],
      ),
    );
  }

  Widget buildPasswordField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      obscureText: isObscure,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(Icons.lock),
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
