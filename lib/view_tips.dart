import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ViewTipsPage extends StatefulWidget {
  const ViewTipsPage({super.key});

  @override
  State<ViewTipsPage> createState() => _ViewTipsPageState();
}

class _ViewTipsPageState extends State<ViewTipsPage> {
  List<dynamic> tipsList = [];
  bool _isLoading = true;

  // Theme Colors consistent with your Cyber-Parental UI
  final Color bgDark = const Color(0xFF0F172A);
  final Color cardDark = const Color(0xFF1E293B);
  final Color accentCyan = const Color(0xFF22D3EE);

  @override
  void initState() {
    super.initState();
    _fetchTips();
  }

  Future<void> _fetchTips() async {
    setState(() => _isLoading = true);
    try {
      final sh = await SharedPreferences.getInstance();
      String url = sh.getString("url") ?? "";

      final response = await http.post(
        Uri.parse("${url}parent_view_tips/"),
        // Note: No lid required based on your Django function, but added for consistency
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['status'] == "ok") {
          setState(() {
            tipsList = jsonData['data'];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching tips: $e");
      setState(() => _isLoading = false);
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
        title: const Text("SAFETY KNOWLEDGE",
            style: TextStyle(letterSpacing: 2, fontSize: 12, fontWeight: FontWeight.bold)),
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
                const Text("Digital Tips",
                    style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text("Expert advice on keeping your child's online experience secure.",
                    style: TextStyle(color: accentCyan.withOpacity(0.7), fontSize: 14)),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(color: accentCyan))
                : tipsList.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: tipsList.length,
              itemBuilder: (context, index) {
                return _buildTipCard(tipsList[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard(dynamic tip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: accentCyan,
          collapsedIconColor: Colors.white24,
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accentCyan.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.shield_outlined, color: accentCyan, size: 24),
          ),
          title: Text(
            tip['tip'],
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          subtitle: Text(
            tip['date'],
            style: const TextStyle(color: Colors.white38, fontSize: 11),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(color: Colors.white10),
                  const SizedBox(height: 10),
                  const Text(
                    "DETAILED GUIDANCE",
                    style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tip['details'],
                    style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lightbulb_outline, size: 80, color: Colors.white10),
          const SizedBox(height: 20),
          const Text("No safety tips available yet.", style: TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }
}