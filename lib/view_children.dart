import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'add_children.dart'; // Create this file for adding new children

class ViewChildrenPage extends StatefulWidget {
  const ViewChildrenPage({super.key});

  @override
  State<ViewChildrenPage> createState() => _ViewChildrenPageState();
}

class _ViewChildrenPageState extends State<ViewChildrenPage> {
  List<dynamic> childrenList = [];
  bool _isLoading = true;

  // Theme Colors
  final Color bgDark = const Color(0xFF0F172A);
  final Color cardDark = const Color(0xFF1E293B);
  final Color accentCyan = const Color(0xFF22D3EE);

  @override
  void initState() {
    super.initState();
    _fetchChildren();
  }

  Future<void> _fetchChildren() async {
    setState(() => _isLoading = true);
    try {
      final sh = await SharedPreferences.getInstance();
      String url = sh.getString("url") ?? "";
      String lid = sh.getString("lid") ?? "";

      final response = await http.post(
        Uri.parse("${url}view_children/"),
        body: {'lid': lid},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['status'] == "ok") {
          setState(() {
            childrenList = jsonData['data'];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching children: $e");
      setState(() => _isLoading = false);
    }
  }

  // Helper to calculate age from DOB string
  String _calculateAge(String dob) {
    try {
      DateTime birthDate = DateTime.parse(dob);
      DateTime today = DateTime.now();
      int age = today.year - birthDate.year;
      if (today.month < birthDate.month || (today.month == birthDate.month && today.day < birthDate.day)) {
        age--;
      }
      return "$age Years Old";
    } catch (e) {
      return dob;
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
          icon: Icon(Icons.arrow_back_ios, color: accentCyan),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("FAMILY ACCOUNTS",
            style: TextStyle(letterSpacing: 2, fontSize: 13, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("My Children",
                    style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text("Manage monitoring profiles for your household.",
                    style: TextStyle(color: accentCyan.withOpacity(0.7), fontSize: 14)),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(color: accentCyan))
                : childrenList.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: childrenList.length,
              itemBuilder: (context, index) {
                final child = childrenList[index];
                return _buildChildCard(child);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: accentCyan,
        onPressed: () {
          // Navigate to your Add Child Page
          Navigator.push(context, MaterialPageRoute(builder: (context) => const AddChildPage()))
              .then((_) => _fetchChildren()); // Refresh list when coming back
        },
        icon: const Icon(Icons.add, color: Color(0xFF0F172A)),
        label: const Text("ADD CHILD",
            style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, letterSpacing: 1)),
      ),
    );
  }

  Widget _buildChildCard(dynamic child) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardDark,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Row(
        children: [
          // Circular Photo with Neon Border
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: accentCyan.withOpacity(0.5), width: 2),
            ),
            child: CircleAvatar(
              radius: 35,
              backgroundColor: bgDark,
              backgroundImage: NetworkImage(child['photo']),
            ),
          ),
          const SizedBox(width: 20),
          // Info Section
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  child['name'].toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(child['gender'].toString().toLowerCase() == 'male' ? Icons.male : Icons.female,
                        color: accentCyan, size: 14),
                    const SizedBox(width: 5),
                    Text(
                      child['gender'],
                      style: TextStyle(color: accentCyan.withOpacity(0.8), fontSize: 12),
                    ),
                    const SizedBox(width: 15),
                    const Icon(Icons.cake_outlined, color: Colors.white38, size: 14),
                    const SizedBox(width: 5),
                    Text(
                      _calculateAge(child['dob']),
                      style: const TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Action Arrow
          Icon(Icons.arrow_forward_ios, color: Colors.white10, size: 16),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.child_care_outlined, size: 80, color: Colors.white10),
          const SizedBox(height: 20),
          const Text("No children profiles found", style: TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }
}