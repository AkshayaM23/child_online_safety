import 'package:child_online_safety_app/sendfeedback.dart';
import 'package:child_online_safety_app/view_children.dart';
import 'package:child_online_safety_app/view_reply.dart';
import 'package:child_online_safety_app/view_tips.dart';
import 'package:flutter/material.dart';
import 'Drawer.dart';
import 'activity_logs_page.dart';
import 'change_password.dart';
import 'chat.dart';

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  State<Home> createState() => HomeState();
}

class HomeState extends State<Home> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const Drawerclass(),
      backgroundColor: const Color(0xFF0F172A), // Midnight Navy
      appBar: AppBar(
        title: const Text("PARENT DASHBOARD",
            style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.cyanAccent,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- WELCOME HEADER ---
            Padding(
              padding: const EdgeInsets.all(25.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Hello, Parent",
                      style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text("Keep track of your child's safety and progress.",
                      style: TextStyle(color: Colors.cyanAccent.withOpacity(0.7), fontSize: 14)),
                ],
              ),
            ),

            // --- PRIMARY ACTIONS (Grid) ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 15,
                crossAxisSpacing: 15,
                childAspectRatio: 1.3,
                children: [
                  _actionCard("Manage Children", Icons.child_care, Colors.cyanAccent, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ViewChildrenPage()),
                    );
                  }),
                  _actionCard("View History", Icons.history_toggle_off, Colors.blueAccent, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ActivityLogsPage()),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // --- LIST SERVICES ---
            Container(
              padding: const EdgeInsets.all(25),
              decoration: const BoxDecoration(
                color: Color(0xFF1E293B), // Slate Navy
                borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("COMMUNICATION & TOOLS",
                      style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
                  const SizedBox(height: 20),
                  _listTile("Chat with Admin", Icons.chat_bubble_outline, Colors.greenAccent, () {
                    // MyChatPage
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const MyChatPage(title: '',)),
                    );
                  }),
                  _listTile("Send Complaint", Icons.report_problem_outlined, Colors.redAccent, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ViewComplaints()),
                    );
                  }),
                  _listTile("View Tips", Icons.lightbulb_outline, Colors.amberAccent, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ViewTipsPage()),
                    );
                  }),
                  _listTile("Feedback", Icons.thumb_up_alt_outlined, Colors.purpleAccent, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SendFeedbackPage()),
                    );
                  }),
                  _listTile("Change Password", Icons.lock_reset, Colors.blueGrey, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ChangePasswordPage()),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 35),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _listTile(String title, IconData icon, Color color, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 16),
    );
  }
}