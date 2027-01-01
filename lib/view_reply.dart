import 'dart:convert';
import 'package:child_online_safety_app/parent_home.dart';
import 'package:child_online_safety_app/send_complaint.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// 🌙 DARK THEME COLORS
const Color primaryBlue = Color(0xFF90CAF9);
const Color accentBlue = Color(0xFF64B5F6);
const Color successGreen = Color(0xFF81C784);
const Color pendingOrange = Color(0xFFFFB74D);

const Color backgroundColor = Color(0xFF0F172A); // dark navy
const Color cardColor = Color(0xFF1E293B); // dark card
const Color dividerColor = Color(0xFF334155);
const Color textPrimary = Color(0xFFE5E7EB);
const Color textSecondary = Color(0xFF9CA3AF);

class ViewComplaints extends StatefulWidget {
  const ViewComplaints({Key? key}) : super(key: key);

  @override
  State<ViewComplaints> createState() => _ViewComplaintsState();
}

class _ViewComplaintsState extends State<ViewComplaints> {
  List<Map<String, String>> complaints = [];
  bool isLoading = true;
  String filterStatus = 'all';

  @override
  void initState() {
    super.initState();
    fetchComplaints();
  }

  /// 📡 FETCH COMPLAINTS
  Future<void> fetchComplaints() async {
    setState(() => isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    final baseUrl = prefs.getString("url");
    final lid = prefs.getString("lid");

    if (baseUrl == null || lid == null) {
      showError("Please login again.");
      return;
    }

    try {
      final response = await http.post(
        Uri.parse("${baseUrl}parent_view_complaint/"),
        body: {'lid': lid},
      );

      final data = json.decode(response.body);

      if (data['status'] == 'ok') {
        setState(() {
          complaints = List<Map<String, String>>.from(
            data['data'].map((c) => {
              'id': c['id'].toString(),
              'complaint': c['complaint'].toString(),
              'date': c['date'].toString(),
              'reply': c['reply'].toString(),
            }),
          );
          isLoading = false;
        });
      } else {
        showError("No complaints found");
      }
    } catch (_) {
      showError("Network error");
    }
  }

  /// ❌ ERROR
  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red.shade700,
        content: Text(message),
      ),
    );
    setState(() => isLoading = false);
  }

  /// 🔍 FILTER
  List<Map<String, String>> get filteredComplaints {
    if (filterStatus == 'all') return complaints;
    if (filterStatus == 'resolved') {
      return complaints.where((c) => c['reply'] != 'pending').toList();
    }
    return complaints.where((c) => c['reply'] == 'pending').toList();
  }

  /// 🧾 COMPLAINT CARD (DARK)
  Widget complaintCard(Map<String, String> c) {
    final hasReply = c['reply'] != 'pending';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            children: [
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: hasReply
                      ? successGreen.withOpacity(0.18)
                      : pendingOrange.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    Icon(
                      hasReply ? Icons.check_circle : Icons.schedule,
                      size: 14,
                      color: hasReply ? successGreen : pendingOrange,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      hasReply ? "Resolved" : "Pending",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: hasReply ? successGreen : pendingOrange,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                c['date'] ?? '',
                style: const TextStyle(
                  fontSize: 12,
                  color: textSecondary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          /// COMPLAINT
          const Text(
            "Your Complaint",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            c['complaint'] ?? '',
            style: const TextStyle(
              fontSize: 15,
              height: 1.5,
              fontWeight: FontWeight.w600,
              color: textPrimary,
            ),
          ),

          /// REPLY
          if (hasReply) ...[
            const SizedBox(height: 16),
            Divider(color: dividerColor),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.reply_rounded, color: successGreen, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    c['reply'] ?? '',
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ]
        ],
      ),
    );
  }

  /// 🎛 FILTER CHIP
  Widget filterChip(String label, String value) {
    final selected = filterStatus == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: accentBlue,
      backgroundColor: cardColor,
      labelStyle: TextStyle(
        color: selected ? Colors.black : accentBlue,
        fontWeight: FontWeight.bold,
      ),
      onSelected: (_) => setState(() => filterStatus = value),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "My Complaints",
          style: TextStyle(color: textPrimary),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: textPrimary),
          onPressed: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const Home()),
          ),
        ),
      ),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(color: accentBlue),
      )
          : Column(
        children: [
          const SizedBox(height: 12),

          /// FILTERS
          Wrap(
            spacing: 10,
            children: [
              filterChip("All", "all"),
              filterChip("Resolved", "resolved"),
              filterChip("Pending", "pending"),
            ],
          ),

          const SizedBox(height: 10),

          /// LIST
          Expanded(
            child: filteredComplaints.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.inbox,
                      size: 80, color: textSecondary),
                  SizedBox(height: 12),
                  Text(
                    "No complaints found",
                    style: TextStyle(
                      fontSize: 16,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            )
                : RefreshIndicator(
              color: accentBlue,
              onRefresh: fetchComplaints,
              child: ListView.builder(
                itemCount: filteredComplaints.length,
                itemBuilder: (context, index) =>
                    complaintCard(filteredComplaints[index]),
              ),
            ),
          ),
        ],
      ),

      /// ➕ NEW COMPLAINT
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: accentBlue,
        icon: const Icon(Icons.add, color: Colors.black),
        label: const Text(
          "New Complaint",
          style: TextStyle(color: Colors.black),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const Complaint()),
          ).then((_) => fetchComplaints());
        },
      ),
    );
  }
}
