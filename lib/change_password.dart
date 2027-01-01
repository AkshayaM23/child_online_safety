import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({Key? key}) : super(key: key);

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  // Theme Colors
  final Color bgDark = const Color(0xFF0F172A);
  final Color cardDark = const Color(0xFF1E293B);
  final Color accentCyan = const Color(0xFF22D3EE);

  // Strength Logic
  double _strength = 0.0;
  String _strengthLabel = "Too Short";
  Color _strengthColor = Colors.white24;

  @override
  void initState() {
    super.initState();
    _newPasswordController.addListener(_updateStrength);
  }

  void _updateStrength() {
    String p = _newPasswordController.text;
    double s = 0.0;
    if (p.length >= 8) s += 0.25;
    if (p.contains(RegExp(r'[A-Z]'))) s += 0.25;
    if (p.contains(RegExp(r'[0-9]'))) s += 0.25;
    if (p.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) s += 0.25;

    setState(() {
      _strength = s;
      if (s <= 0.25) { _strengthLabel = "Weak"; _strengthColor = Colors.redAccent; }
      else if (s <= 0.5) { _strengthLabel = "Fair"; _strengthColor = Colors.orangeAccent; }
      else if (s <= 0.75) { _strengthLabel = "Good"; _strengthColor = Colors.blueAccent; }
      else { _strengthLabel = "Strong"; _strengthColor = accentCyan; }
    });
  }

  Future<void> _handleUpdate() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    // API logic remains the same
    try {
      final sh = await SharedPreferences.getInstance();
      var response = await http.post(
        Uri.parse("${sh.getString("url")}parent_changepassword/"),
        body: {
          "lid": sh.getString("lid"),
          "current_password": _currentPasswordController.text,
          "new_password": _newPasswordController.text,
        },
      );
      final data = json.decode(response.body);
      if (data["status"] == "ok") {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Security Credentials Updated")));
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Current password mismatch")));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Update failed")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios, color: accentCyan), onPressed: () => Navigator.pop(context)),
        title: const Text("SECURITY", style: TextStyle(letterSpacing: 3, fontSize: 14, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 30),
              const Text("Update\nPassword", style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold, height: 1)),
              const SizedBox(height: 10),
              Text("Refresh your access credentials regularly.", style: TextStyle(color: accentCyan.withOpacity(0.6))),
              const SizedBox(height: 40),

              // Inputs
              _buildModernInput(
                controller: _currentPasswordController,
                label: "CURRENT PASSWORD",
                obscure: _obscureCurrent,
                onToggle: () => setState(() => _obscureCurrent = !_obscureCurrent),
              ),
              const SizedBox(height: 25),

              _buildModernInput(
                controller: _newPasswordController,
                label: "NEW PASSWORD",
                obscure: _obscureNew,
                onToggle: () => setState(() => _obscureNew = !_obscureNew),
              ),

              // Strength Meter
              if (_newPasswordController.text.isNotEmpty) ...[
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: _strength,
                        backgroundColor: Colors.white10,
                        color: _strengthColor,
                        minHeight: 2,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Text(_strengthLabel, style: TextStyle(color: _strengthColor, fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],

              const SizedBox(height: 25),
              _buildModernInput(
                controller: _confirmPasswordController,
                label: "CONFIRM PASSWORD",
                obscure: _obscureConfirm,
                onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
              ),

              const SizedBox(height: 50),

              // Action Button
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleUpdate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentCyan,
                    foregroundColor: bgDark,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Color(0xFF0F172A))
                      : const Text("UPDATE CREDENTIALS", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernInput({
    required TextEditingController controller,
    required String label,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(
        color: cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        style: const TextStyle(color: Colors.white, letterSpacing: 2),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: accentCyan, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
          border: InputBorder.none,
          suffixIcon: IconButton(
            icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white24, size: 18),
            onPressed: onToggle,
          ),
        ),
        validator: (v) => v!.isEmpty ? "Required" : null,
      ),
    );
  }
}