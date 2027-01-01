import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddChildPage extends StatefulWidget {
  const AddChildPage({super.key});

  @override
  State<AddChildPage> createState() => _AddChildPageState();
}

class _AddChildPageState extends State<AddChildPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();

  String _selectedGender = 'Male';
  File? _selectedImage;
  bool _isUploading = false;

  // Theme Colors
  final Color bgDark = const Color(0xFF0F172A);
  final Color cardDark = const Color(0xFF1E293B);
  final Color accentCyan = const Color(0xFF22D3EE);

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _selectedImage = File(pickedFile.path));
    }
  }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(primary: accentCyan, onPrimary: bgDark, surface: cardDark),
            dialogBackgroundColor: bgDark,
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => dobController.text = DateFormat('yyyy-MM-dd').format(picked));
    }
  }

  Future<void> _uploadChildData() async {
    if (!_formKey.currentState!.validate() || _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields and select a photo")),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      final sh = await SharedPreferences.getInstance();
      String url = sh.getString("url") ?? "";
      String lid = sh.getString("lid") ?? "";

      // Creating Multipart Request
      var request = http.MultipartRequest('POST', Uri.parse("${url}add_child/"));

      request.fields['lid'] = lid;
      request.fields['name'] = nameController.text;
      request.fields['gender'] = _selectedGender;
      request.fields['dob'] = dobController.text;

      request.files.add(await http.MultipartFile.fromPath('photo', _selectedImage!.path));

      var response = await request.send();

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Child Registered Successfully"), backgroundColor: Colors.green),
        );
        Navigator.pop(context); // Go back to the list
      }
    } catch (e) {
      debugPrint("Upload error: $e");
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.close, color: accentCyan), onPressed: () => Navigator.pop(context)),
        title: const Text("REGISTER CHILD", style: TextStyle(letterSpacing: 2, fontSize: 12, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),

              // --- PHOTO PICKER ---
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: accentCyan.withOpacity(0.5), width: 2),
                      ),
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: cardDark,
                        backgroundImage: _selectedImage != null ? FileImage(_selectedImage!) : null,
                        child: _selectedImage == null
                            ? Icon(Icons.camera_alt_outlined, size: 40, color: accentCyan)
                            : null,
                      ),
                    ),
                    Positioned(
                      bottom: 5,
                      right: 5,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: accentCyan,
                        child: Icon(Icons.add, color: bgDark, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // --- NAME INPUT ---
              _buildModernInput(
                controller: nameController,
                label: "FULL NAME",
                icon: Icons.person_outline,
                validator: (v) => v!.isEmpty ? "Enter child's name" : null,
              ),
              const SizedBox(height: 20),

              // --- DOB PICKER ---
              GestureDetector(
                onTap: _selectDate,
                child: AbsorbPointer(
                  child: _buildModernInput(
                    controller: dobController,
                    label: "DATE OF BIRTH",
                    icon: Icons.cake_outlined,
                    validator: (v) => v!.isEmpty ? "Select birth date" : null,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // --- GENDER DROPDOWN ---
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                decoration: BoxDecoration(
                  color: cardDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white10),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButtonFormField<String>(
                    value: _selectedGender,
                    dropdownColor: cardDark,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: "GENDER",
                      labelStyle: TextStyle(color: accentCyan, fontSize: 10, fontWeight: FontWeight.bold),
                      border: InputBorder.none,
                    ),
                    items: ['Male', 'Female', 'Other'].map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (newValue) => setState(() => _selectedGender = newValue!),
                  ),
                ),
              ),

              const SizedBox(height: 50),

              // --- SUBMIT BUTTON ---
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _isUploading ? null : _uploadChildData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentCyan,
                    foregroundColor: bgDark,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isUploading
                      ? const CircularProgressIndicator(color: Color(0xFF0F172A))
                      : const Text("CREATE PROFILE", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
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
    required IconData icon,
    String? Function(String?)? validator,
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
        validator: validator,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: accentCyan, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
          prefixIcon: Icon(icon, color: Colors.white24, size: 20),
          border: InputBorder.none,
        ),
      ),
    );
  }
}