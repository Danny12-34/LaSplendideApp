import 'package:flutter/material.dart';
import '../dashboards/admin_dashboard.dart';
import '../dashboards/manager_dashboard.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key}); // Added const constructor

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  void login() {
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    // Logic for Admin and Manager
    if (email == "ikazethouse@gmail.com" && password == "Ikaze1234") {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) =>  AdminDashboard()));
    } else if (email == "manager@gmail.com" && password == "Manager1234") {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => ManagerDashboard()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid credentials'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], // Grey Background
      body: Center(
        child: SingleChildScrollView( // Added to prevent overflow on keyboard popup
          child: Container(
            padding: const EdgeInsets.all(30),
            width: 380,
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 20,
                      spreadRadius: 5)
                ]),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.apartment_rounded, size: 80, color: Color(0xFF0D47A1)), // Blue[900]
                const SizedBox(height: 10),
                const Text("LaSplendide",
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0D47A1))), // Blue
                const Text("Apartment Management",
                    style: TextStyle(fontSize: 14, color: Colors.grey)),
                const SizedBox(height: 30),
                TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      labelText: "Email",
                      prefixIcon: const Icon(Icons.email_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    )),
                const SizedBox(height: 15),
                TextField(
                    controller: passwordController,
                    decoration: InputDecoration(
                      labelText: "Password",
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    obscureText: true),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                      onPressed: login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange[800], // Orange
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text("LOGIN", 
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}