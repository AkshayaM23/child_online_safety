import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'login.dart';

class ParentRegisterPage extends StatefulWidget {
  const ParentRegisterPage({super.key});

  @override
  _ParentRegisterPageState createState() => _ParentRegisterPageState();
}

class _ParentRegisterPageState extends State<ParentRegisterPage> {
  final picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Controllers
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final genderCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final dobCtrl = TextEditingController();
  final districtCtrl = TextEditingController();
  final placeCtrl = TextEditingController();
  final pinCtrl = TextEditingController();
  final usernameCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  File? photo;
  File? idProof;

  Future<void> pickImage(bool isPhoto) async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        if (isPhoto) {
          photo = File(picked.path);
        } else {
          idProof = File(picked.path);
        }
      });
    }
  }

  Future<void> registerParent() async {
    if (!_formKey.currentState!.validate()) return;
    if (photo == null || idProof == null) {
      Fluttertoast.showToast(msg: "Please upload both Photo and ID Proof", backgroundColor: Colors.orange);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString("url") ?? "";
      var uri = Uri.parse("${baseUrl}parent_register/");
      var request = http.MultipartRequest("POST", uri);

      // Text fields
      request.fields['name'] = nameCtrl.text;
      request.fields['email'] = emailCtrl.text;
      request.fields['gender'] = genderCtrl.text;
      request.fields['phone'] = phoneCtrl.text;
      request.fields['dob'] = dobCtrl.text;
      request.fields['district'] = districtCtrl.text;
      request.fields['place'] = placeCtrl.text;
      request.fields['pin'] = pinCtrl.text;
      request.fields['username'] = usernameCtrl.text;
      request.fields['password'] = passwordCtrl.text;

      // Files
      request.files.add(await http.MultipartFile.fromPath('photo', photo!.path));
      request.files.add(await http.MultipartFile.fromPath('adproof', idProof!.path));

      var response = await request.send();

      if (response.statusCode == 200) {
        Fluttertoast.showToast(msg: "Registration Successful", backgroundColor: Colors.cyan);
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MyLogin()));
      } else {
        Fluttertoast.showToast(msg: "Registration Failed", backgroundColor: Colors.redAccent);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          Positioned(
            top: -50,
            right: -50,
            child: CircleAvatar(radius: 100, backgroundColor: Colors.cyan.withOpacity(0.05)),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Create\nAccount",
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: -1,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text("Join the safety network.", style: TextStyle(color: Colors.white60, fontSize: 16)),
                    const SizedBox(height: 40),

                    // Input Fields
                    _buildInputCard("Full Name", Icons.person_outline, nameCtrl),
                    _buildInputCard("Email Address", Icons.email_outlined, emailCtrl),
                    _buildInputCard("Gender", Icons.wc_outlined, genderCtrl),
                    _buildInputCard("Phone Number", Icons.phone_android_outlined, phoneCtrl),
                    _buildInputCard("DOB (YYYY-MM-DD)", Icons.calendar_month_outlined, dobCtrl),
                    _buildInputCard("District", Icons.map_outlined, districtCtrl),
                    _buildInputCard("Place", Icons.location_on_outlined, placeCtrl),
                    _buildInputCard("PIN Code", Icons.pin_drop_outlined, pinCtrl),
                    _buildInputCard("Username", Icons.alternate_email_rounded, usernameCtrl),
                    _buildInputCard("Password", Icons.lock_outline_rounded, passwordCtrl, isPassword: true),

                    const SizedBox(height: 20),
                    const Text("Documents", style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),

                    // File Pickers
                    _buildFilePicker("Profile Photo", photo, () => pickImage(true)),
                    _buildFilePicker("ID Proof Document", idProof, () => pickImage(false)),

                    const SizedBox(height: 40),

                    // Register Button
                    GestureDetector(
                      onTap: _isLoading ? null : registerParent,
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
                            "CREATE ACCOUNT",
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.5),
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

  Widget _buildInputCard(String label, IconData icon, TextEditingController ctrl, {bool isPassword = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: TextFormField(
        controller: ctrl,
        obscureText: isPassword,
        style: const TextStyle(color: Colors.white),
        validator: (v) => v!.isEmpty ? "Required" : null,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.cyanAccent, fontSize: 12),
          prefixIcon: Icon(icon, color: Colors.cyanAccent, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        ),
      ),
    );
  }

  Widget _buildFilePicker(String label, File? file, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: file != null ? Colors.cyanAccent.withOpacity(0.5) : Colors.white10),
        ),
        child: Row(
          children: [
            Icon(file != null ? Icons.check_circle : Icons.cloud_upload_outlined,
                color: file != null ? Colors.cyanAccent : Colors.white38),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                file != null ? "File Selected" : label,
                style: TextStyle(color: file != null ? Colors.white : Colors.white38, fontSize: 14),
              ),
            ),
            if (file != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.file(file, width: 30, height: 30, fit: BoxFit.cover),
              )
          ],
        ),
      ),
    );
  }
}