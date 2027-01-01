import 'dart:convert';
import 'package:child_online_safety_app/parent_reg.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'parent_home.dart'; // Ensure this matches your file name

class MyLogin extends StatelessWidget {
  const MyLogin({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A), // Midnight Navy
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF22D3EE),
          brightness: Brightness.dark,
        ),
      ),
      home: const ParentLoginPage(),
    );
  }
}

class ParentLoginPage extends StatefulWidget {
  const ParentLoginPage({super.key});

  @override
  State<ParentLoginPage> createState() => _ParentLoginPageState();
}

class _ParentLoginPageState extends State<ParentLoginPage> {
  final TextEditingController unameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final sh = await SharedPreferences.getInstance();

    try {
      String uname = unameController.text.trim();
      String passwd = passwordController.text;
      String url = sh.getString("url") ?? "";

      if (url.isEmpty) throw Exception("Server URL not configured");

      var response = await http.post(
        Uri.parse("${url}flutter_login/"),
        body: {'uname': uname, 'psw': passwd},
      );

      var jsonData = json.decode(response.body);
      if (jsonData['status'] == "ok") {
        await sh.setString("lid", jsonData['lid'].toString());

        if (mounted) {
          Fluttertoast.showToast(msg: "Welcome Back!", backgroundColor: Colors.cyan);
          if (jsonData['type'] == 'parent') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const Home()),
            );
          }
        }
      } else {
        Fluttertoast.showToast(msg: "Access Denied: Invalid Credentials", backgroundColor: Colors.redAccent);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Network Error: Check IP settings");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Decorative background elements
          Positioned(
            bottom: -50,
            left: -50,
            child: CircleAvatar(radius: 100, backgroundColor: Colors.blue.withOpacity(0.05)),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 80),
                    // Header Text
                    const Text(
                      "Parent\nPortal",
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: -1,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Monitor and secure your child's journey.",
                      style: TextStyle(color: Colors.white60, fontSize: 16),
                    ),
                    const SizedBox(height: 60),

                    // Username Input Box
                    _buildInputContainer(
                      child: TextFormField(
                        controller: unameController,
                        style: const TextStyle(color: Colors.white),
                        decoration: _inputDecoration("Username", Icons.alternate_email_rounded),
                        validator: (v) => v!.isEmpty ? "Enter username" : null,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Password Input Box
                    _buildInputContainer(
                      child: TextFormField(
                        controller: passwordController,
                        obscureText: _obscurePassword,
                        style: const TextStyle(color: Colors.white),
                        decoration: _inputDecoration("Password", Icons.lock_outline_rounded).copyWith(
                          suffixIcon: IconButton(
                            icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.cyanAccent),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        validator: (v) => v!.isEmpty ? "Enter password" : null,
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Login Button
                    GestureDetector(
                      onTap: _isLoading ? null : _handleLogin,
                      child: Container(
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFF06B6D4), Color(0xFF3B82F6)]),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: Colors.cyan.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))
                          ],
                        ),
                        child: Center(
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text(
                            "SIGN IN",
                            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 16),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Footer Security Badge
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: InkWell(
                          onTap: (){
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => ParentRegisterPage()),
                            );
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                            Icon(Icons.verified_user, color: Colors.cyanAccent, size: 16),
                            SizedBox(width: 8),
                            Text("Signup", style: TextStyle(color: Colors.white38, fontSize: 12)),
                          ],
                        )),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: child,
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.cyanAccent, fontSize: 12),
      prefixIcon: Icon(icon, color: Colors.cyanAccent, size: 20),
      border: InputBorder.none,
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
    );
  }
}