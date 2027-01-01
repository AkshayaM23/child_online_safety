import 'dart:convert';
import 'package:child_online_safety_app/view_reply.dart'; // Ensure this points to your view_complaints.dart
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Complaint extends StatefulWidget {
  const Complaint({super.key});

  @override
  State<Complaint> createState() => _ComplaintState();
}

class _ComplaintState extends State<Complaint> {
  final TextEditingController complaintController = TextEditingController();
  bool _isSending = false;

  // Theme Colors consistent with your UI
  final Color bgDark = const Color(0xFF0F172A);
  final Color cardDark = const Color(0xFF1E293B);
  final Color accentCyan = const Color(0xFF22D3EE);

  Future<void> _submitData() async {
    String complaint = complaintController.text.trim();
    if (complaint.isEmpty) {
      Fluttertoast.showToast(msg: "Please describe the issue", backgroundColor: Colors.redAccent);
      return;
    }

    setState(() => _isSending = true);

    try {
      final sh = await SharedPreferences.getInstance();
      String url = sh.getString("url") ?? "";
      String lid = sh.getString("lid") ?? "";

      var response = await http.post(
        Uri.parse("${url}send_complaint/"),
        body: {
          'complaint': complaint,
          "lid": lid,
        },
      );

      var jsondata = json.decode(response.body);
      if (jsondata['status'] == "ok") {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Ticket Successfully Logged"), backgroundColor: Colors.green),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const ViewComplaints()),
          );
        }
      } else {
        Fluttertoast.showToast(msg: "Submission Failed");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Connection Error");
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: accentCyan),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("NEW TICKET",
            style: TextStyle(letterSpacing: 2, fontSize: 14, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            const Text("Report an Issue",
                style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("Your concern will be reviewed by our administrators.",
                style: TextStyle(color: accentCyan.withOpacity(0.7), fontSize: 14)),

            const SizedBox(height: 50),

            // Complaint Input Container
            Container(
              decoration: BoxDecoration(
                color: cardDark,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white10),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 10))
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.edit_note_rounded, color: accentCyan),
                      const SizedBox(width: 10),
                      const Text("ISSUE DESCRIPTION",
                          style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                  const Divider(color: Colors.white10, height: 30),
                  TextFormField(
                    controller: complaintController,
                    maxLines: 8,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    decoration: InputDecoration(
                      hintText: "Type your complaint here...",
                      hintStyle: TextStyle(color: Colors.white24),
                      border: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Submit Button
            InkWell(
              onTap: _isSending ? null : _submitData,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 60,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _isSending
                        ? [Colors.grey, Colors.grey.shade700]
                        : [const Color(0xFF06B6D4), const Color(0xFF3B82F6)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.cyan.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))
                  ],
                ),
                child: Center(
                  child: _isSending
                      ? const SizedBox(height: 25, width: 25, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text(
                    "SUBMIT TICKET",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // View History Link
            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const ViewComplaints()));
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("VIEW TICKET HISTORY", style: TextStyle(color: accentCyan, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
                    const SizedBox(width: 5),
                    Icon(Icons.arrow_forward_ios, color: accentCyan, size: 10),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}