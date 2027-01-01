import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login.dart';

void main() {
  runApp(const Myipset());
}

class Myipset extends StatelessWidget {
  const Myipset({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Network Config',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A), // Midnight Navy
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF22D3EE), // Cyan
          brightness: Brightness.dark,
        ),
      ),
      home: const MyipsetPage(),
    );
  }
}

class MyipsetPage extends StatefulWidget {
  const MyipsetPage({super.key});

  @override
  State<MyipsetPage> createState() => _MyipsetPageState();
}

class _MyipsetPageState extends State<MyipsetPage> {
  final TextEditingController ipController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedIP();
  }

  Future<void> _loadSavedIP() async {
    final sh = await SharedPreferences.getInstance();
    String? savedUrl = sh.getString("url");
    if (savedUrl != null) {
      // Regex to pull just the IP out
      final regExp = RegExp(r'\b\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}\b');
      final match = regExp.firstMatch(savedUrl);
      if (match != null) {
        ipController.text = match.group(0)!;
      }
    }
  }

  String? _validateIP(String? value) {
    if (value == null || value.isEmpty) return 'IP is required';
    final ipRegex = RegExp(r'^((25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$');
    return ipRegex.hasMatch(value) ? null : 'Invalid IP format';
  }

  Future<void> _saveAndContinue() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        String ip = ipController.text.trim();
        final sh = await SharedPreferences.getInstance();
        await sh.setString("url", "http://$ip:8000/myapp/");
        await sh.setString("imgurl", "http://$ip:8000/");

        if (mounted) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => MyLogin()));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Decoration
          Positioned(
            top: -100,
            right: -50,
            child: CircleAvatar(radius: 150, backgroundColor: Colors.cyan.withOpacity(0.05)),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 60),
                    // Header Section
                    const Text(
                      "Setup\nConnection",
                      style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, height: 1.1, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 4,
                      width: 40,
                      decoration: BoxDecoration(
                        color: Colors.cyanAccent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 60),

                    // Input Card
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10))
                        ],
                      ),
                      child: TextFormField(
                        controller: ipController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontSize: 18, letterSpacing: 1.5),
                        decoration: InputDecoration(
                          hintText: "0.0.0.0",
                          labelText: "SERVER IP ADDRESS",
                          labelStyle: const TextStyle(color: Colors.cyanAccent, fontSize: 12, fontWeight: FontWeight.bold),
                          prefixIcon: const Icon(Icons.lan_outlined, color: Colors.cyanAccent),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                        ),
                        validator: _validateIP,
                      ),
                    ),

                    const SizedBox(height: 20),
                    const Text(
                      "Your server port is set to 8000 by default.",
                      style: TextStyle(color: Colors.white54, fontSize: 13),
                    ),

                    const Spacer(),

                    // Custom Animated Button
                    GestureDetector(
                      onTap: _isLoading ? null : _saveAndContinue,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: 65,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF06B6D4), Color(0xFF3B82F6)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.cyan.withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            )
                          ],
                        ),
                        child: Center(
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text(
                            "INITIALIZE SYSTEM",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}