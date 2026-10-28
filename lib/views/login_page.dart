import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/views/main_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  bool isObscure = true;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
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
            SizedBox(height: 20,),
            GestureDetector(
              onTap: (){
                String email = emailController.text;
                String password = passwordController.text;
                // demo account is saved in app_data.dart
                if(email == userEmail && password == userPassword){
                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => MainPage()), (Route<dynamic> route) => false, );
                }else{
                  const snackBar = SnackBar(content: Text('Login Failed'));
                  // Find the ScaffoldMessenger in the widget tree
                  // and use it to show a SnackBar.
                  ScaffoldMessenger.of(context).showSnackBar(snackBar);
                }

              },
              child: Container(
                width: double.infinity,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  color: Colors.red,
                ),
                child:
                  Text(
                      'Login',
                      style: TextStyle(fontSize: 18, color: Colors.white),
              
                  ),
              ),
            )

          ],
        ),
      ),
    );
  }
}
