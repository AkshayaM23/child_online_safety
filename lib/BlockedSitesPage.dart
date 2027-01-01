import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'Add_to_blocklist.dart'; // Ensure this matches your filename

class BlockedSitesPage extends StatefulWidget {
  const BlockedSitesPage({super.key});

  @override
  State<BlockedSitesPage> createState() => _BlockedSitesPageState();
}

class _BlockedSitesPageState extends State<BlockedSitesPage> {
  Future<List<dynamic>>? _blockedSitesFuture;

  @override
  void initState() {
    super.initState();
    _refreshList();
  }

  // Helper to trigger list reload
  void _refreshList() {
    setState(() {
      _blockedSitesFuture = fetchBlockedSites();
    });
  }

  Future<List<dynamic>> fetchBlockedSites() async {
    final sh = await SharedPreferences.getInstance();
    String baseUrl = sh.getString("url") ?? "";
    if (!baseUrl.endsWith('/')) baseUrl += '/';

    final response = await http.get(Uri.parse("${baseUrl}get_blocked_sites/"));

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Failed to load blocked sites");
    }
  }

  // API Call to remove site from CSV
  Future<void> _removeSiteFromServer(String siteUrl) async {
    try {
      final sh = await SharedPreferences.getInstance();
      String baseUrl = sh.getString("url") ?? "";
      if (!baseUrl.endsWith('/')) baseUrl += '/';

      final response = await http.post(
        Uri.parse("${baseUrl}remove_blocked_site/"),
        body: {'site_url': siteUrl},
      );

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        if (result['status'] == 'ok') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Site unblocked successfully")),
          );
          _refreshList(); // Refresh the list UI
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error removing site: $e")),
      );
    }
  }

  // Show Confirmation Dialog
  void _confirmDelete(String siteUrl) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Confirm Unblock", style: TextStyle(color: Colors.white)),
        content: Text("Do you want to remove $siteUrl from the blocked list?",
            style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("CANCEL", style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.pop(context);
              _removeSiteFromServer(siteUrl);
            },
            child: const Text("REMOVE", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Blocked Websites", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.grey[900],
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _blockedSitesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.redAccent));
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.white)));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("No blocked sites found", style: TextStyle(color: Colors.white54)),
            );
          }

          final sites = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: sites.length,
            itemBuilder: (context, index) {
              final site = sites[index];
              final String displayUrl = site['site'] ?? 'Unknown';

              return Card(
                color: Colors.grey[900],
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Colors.redAccent, width: 0.5),
                ),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.redAccent,
                    child: Icon(Icons.block, color: Colors.white),
                  ),
                  title: Text(
                    displayUrl,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    "Status: Restricted",
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
                    onPressed: () => _confirmDelete(displayUrl),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.redAccent,
        onPressed: () async {
          // Wait for the Add page to close
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddBlockedSitePage()),
          );
          // Refresh the list when coming back
          _refreshList();
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}