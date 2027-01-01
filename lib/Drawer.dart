import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'change_password.dart';

class Drawerclass extends StatelessWidget {
  const Drawerclass({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF0F172A),
      child: Column(
        children: [
          // Custom Sleek Header
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF0F172A), Color(0xFF1E293B)]),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.cyanAccent,
                  child: Icon(Icons.verified_user, color: Color(0xFF0F172A), size: 30),
                ),
                const SizedBox(width: 15),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text("Child Safety", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
                    Text("Parent Account", style: TextStyle(color: Colors.cyanAccent, fontSize: 12)),
                  ],
                )
              ],
            ),
          ),

          // Menu Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                const Divider(color: Colors.white10),
                _navItem(context, "Change Password", Icons.password_rounded, () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ChangePasswordPage()),
                  );
                }),
              ],
            ),
          ),

          // Logout
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: _navItem(context, "Logout", Icons.logout, () => _showLogoutDialog(context), isLogout: true),
          ),
        ],
      ),
    );
  }

  Widget _navItem(BuildContext context, String title, IconData icon, VoidCallback onTap, {bool isLogout = false}) {
    return ListTile(
      leading: Icon(icon, color: isLogout ? Colors.redAccent : Colors.cyanAccent),
      title: Text(title, style: TextStyle(color: isLogout ? Colors.redAccent : Colors.white, fontWeight: FontWeight.w500)),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("Exit App", style: TextStyle(color: Colors.white)),
        content: const Text("Do you want to logout?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () => Platform.isAndroid ? SystemNavigator.pop() : exit(0),
            child: const Text("Logout", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}