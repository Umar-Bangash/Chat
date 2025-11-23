import 'package:demo_chat/services/chat/auth/auth_service.dart';
import 'package:demo_chat/components/my_button.dart';
import 'package:demo_chat/components/my_textfield.dart';
import 'package:flutter/material.dart';

class RegisterPage extends StatelessWidget {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  // Tap to goto sign in page ....
  final void Function()? onTap;

  RegisterPage({required this.onTap, super.key});

  // Register Method
  void register(BuildContext context) {
    // get auth service
    final authService = AuthService();
    // password match -> create user
    if (passwordController.text == confirmPasswordController.text) {
      try {
        authService.signUpWithEmailPassword(
          emailController.text,
          passwordController.text,
        );
      } catch (e) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(title: Text(e.toString())),
        );
      }
    }
    // password dont match -> tell user to fix
    else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(title: Text('Passwords dont match')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.message, size: 50),
            const SizedBox(height: 50),
            Text(
              "Let's create an account for you!",
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 50),
            MyTextfield(
              hintText: 'Email',
              obscureText: false,
              controller: emailController,
            ),
            SizedBox(height: 20),
            MyTextfield(
              hintText: 'Password',
              obscureText: true,
              controller: passwordController,
            ),
            SizedBox(height: 20),
            MyTextfield(
              hintText: 'Confirm Password',
              obscureText: true,
              controller: confirmPasswordController,
            ),
            const SizedBox(height: 20),
            MyButton(buttonName: 'Register', onTap: () => register(context)),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Already have an account? '),
                GestureDetector(
                  onTap: onTap,
                  child: Text(
                    'Sign in',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
