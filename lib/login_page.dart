import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'admin_screen.dart'; // ← Update this with correct path
import 'user_screen.dart';  // ← Update this with correct path

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final isAdmin = ValueNotifier<bool>(false);

  void login() async {
    try {
      final auth = FirebaseAuth.instance;
      final userCredential = await auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      if (userCredential.user != null) {
        if (isAdmin.value) {
          Navigator.pushReplacementNamed(context, '/admin_screen');
        } else {
          Navigator.pushReplacementNamed(context, '/user_screen');
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          TextField(controller: emailController, decoration: const InputDecoration(labelText: "Email")),
          TextField(controller: passwordController, obscureText: true, decoration: const InputDecoration(labelText: "Password")),
          ValueListenableBuilder(
            valueListenable: isAdmin,
            builder: (context, value, _) => CheckboxListTile(
              title: const Text("Login as Admin"),
              value: value,
              onChanged: (val) => isAdmin.value = val ?? false,
            ),
          ),
          ElevatedButton(onPressed: login, child: const Text("Login")),
        ]),
      ),
    );
  }
}
