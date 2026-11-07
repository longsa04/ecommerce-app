import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/admin/admin_shell.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/auth_service.dart';
import 'package:su35_ecommerce_app/views/forgot_password_page.dart';
import 'package:su35_ecommerce_app/views/main_page.dart';
import 'package:su35_ecommerce_app/views/signup_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  bool isObscure = true;
  bool isLoading = false; // true while we wait for Supabase
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> login() async {
    String email = emailController.text.trim();
    String password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      showMessage('Please enter email and password');
      return;
    }

    setState(() {
      isLoading = true;
    });
    try {
      await signIn(email, password);
      if (!mounted) return;

      // The role from the profiles table decides where we go.
      // kIsWeb is true when the app runs in a browser (Chrome / Edge).
      Widget nextPage = MainPage();
      if (userRole == 'admin') {
        if (!kIsWeb) {
          // The phone app is for customers only. Admins manage the shop on the web.
          await signOut();
          showMessage('Admin accounts use the web dashboard. Please open it in a browser.');
          setState(() {
            isLoading = false;
          });
          return;
        }
        nextPage = AdminShell();
      }
      // go there and remove the Login page from history
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => nextPage), (Route<dynamic> route) => false, );
    } catch (e) {
      showMessage(authErrorMessage(e));
    }
    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        // ListView (not Column) so the page can scroll when the keyboard opens
        child: ListView(
          children: [
            Icon(Icons.sports_esports, size: 100, color: Colors.red),
            Text(
              '2YN Specter',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            Text(
              'Laptops & Gaming Gear',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            SizedBox(height: 30,),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: 'Email',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder()
              ),
            ),
            SizedBox(height: 20,),
            TextField(
              controller: passwordController,
              obscureText: isObscure,
              decoration: InputDecoration(
                  hintText: 'Password',
                  prefixIcon: Icon(Icons.lock),
                  suffixIcon: IconButton(
                      onPressed: (){
                        setState(() {
                          isObscure = !isObscure;
                        });
                      },
                      icon: Icon(isObscure? Icons.visibility_off: Icons.remove_red_eye)),
                  border: OutlineInputBorder()
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  // pass the email if it was already typed
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ForgotPasswordPage(email: emailController.text.trim()),
                    ),
                  );
                },
                child: Text('Forgot password?', style: TextStyle(color: Colors.red)),
              ),
            ),
            GestureDetector(
              // do nothing while loading, so the user cannot tap twice
              onTap: isLoading ? null : login,
              child: Container(
                width: double.infinity,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  color: Colors.red,
                ),
                child: isLoading
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                      )
                    : Text(
                        'Login',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
              ),
            ),
            SizedBox(height: 10,),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Don't have an account?"),
                TextButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => SignupPage()));
                  },
                  child: Text('Sign up', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                ),
              ],
            ),

          ],
        ),
      ),
    );
  }
}
