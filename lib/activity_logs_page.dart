import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

import 'BlockedSitesPage.dart';

class ActivityLogsPage extends StatefulWidget {
  const ActivityLogsPage({super.key});

  @override
  State<ActivityLogsPage> createState() => _ActivityLogsPageState();
}

class _ActivityLogsPageState extends State<ActivityLogsPage> {
  final List<dynamic> _logs = [];
  int _currentPage = 1;
  bool _isLoading = false;
  bool _hasMore = true;
  String _errorMessage = '';
  int? _expandedIndex;

  DateTime? _selectedDate;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchPage(_currentPage);
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        if (!_isLoading && _hasMore) {
          _fetchPage(_currentPage);
        }
      }
    });
  }

  Future<void> _fetchPage(int page) async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final sh = await SharedPreferences.getInstance();
      String baseUrl = sh.getString("url") ?? "";
      if (baseUrl.isEmpty) throw Exception("Server URL not configured");
      if (!baseUrl.endsWith('/')) baseUrl += '/';

      String urlString = "${baseUrl}get_activity_logs/?page=$page";
      if (_selectedDate != null) {
        String formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate!);
        urlString += "&date=$formattedDate";
      }

      final response = await http.get(Uri.parse(urlString));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> newItems = data['logs'];
        final bool hasMoreServer = data['has_more'] ?? false;

        setState(() {
          _currentPage++;
          _logs.addAll(newItems);
          _hasMore = hasMoreServer;
          _isLoading = false;
        });
      } else {
        throw Exception("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _refreshLogs() async {
    setState(() {
      _logs.clear();
      _currentPage = 1;
      _hasMore = true;
      _expandedIndex = null;
    });
    await _fetchPage(_currentPage);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.blueAccent,
              onPrimary: Colors.white,
              surface: Colors.grey,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _refreshLogs();
    }
  }

  String _formatTimestamp(String isoDate) {
    try {
      DateTime dt = DateTime.parse(isoDate);
      return DateFormat('MMM d, yyyy • hh:mm a').format(dt);
    } catch (e) {
      return isoDate;
    }
  }

  bool _isAfter10PM(String isoDate) {
    try {
      DateTime dt = DateTime.parse(isoDate);
      return dt.hour >= 22 || dt.hour < 5;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Column(
          children: [
            const Text("Activity Logs", style: TextStyle(color: Colors.white, fontSize: 18)),
            if (_selectedDate != null)
              Text(
                DateFormat('yyyy-MM-dd').format(_selectedDate!),
                style: const TextStyle(color: Colors.blueAccent, fontSize: 12),
              ),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.grey[900],
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (_selectedDate != null)
            IconButton(
              icon: const Icon(Icons.close, color: Colors.redAccent),
              onPressed: () {
                setState(() => _selectedDate = null);
                _refreshLogs();
              },
            ),
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () => _selectDate(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshLogs,
        child: _logs.isEmpty && !_isLoading
            ? _buildNoDataWidget()
            : _logs.isEmpty && _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : _errorMessage.isNotEmpty && _logs.isEmpty
            ? _buildErrorWidget()
            : _buildLogList(),
      ),
      // --- ADDED FLOATING ACTION BUTTON ---
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const BlockedSitesPage()),
          );
        },
        child: const Icon(Icons.analytics_outlined, color: Colors.white),
      ),
    );
  }

  Widget _buildLogList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 10),
      itemCount: _logs.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _logs.length) {
          return const Padding(
            padding: EdgeInsets.all(20.0),
            child: Center(child: CircularProgressIndicator(color: Colors.white)),
          );
        }

        final log = _logs[index];
        final details = log['details'] as Map<String, dynamic>;
        final String appName = details['application']?.toString() ?? 'Unknown App';
        final String eventType = log['event']?.toString().replaceAll('_', ' ') ?? 'Unknown Event';
        final String timestamp = log['timestamp'];
        final bool isExpanded = _expandedIndex == index;
        final bool isLateNight = _isAfter10PM(timestamp);

        return Card(
          elevation: 4,
          color: isLateNight ? const Color(0xFF4B0000) : Colors.grey[900],
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: isLateNight ? const BorderSide(color: Colors.redAccent, width: 1) : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _expandedIndex = isExpanded ? null : index),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: isLateNight ? Colors.redAccent : Colors.blueAccent,
                        child: Icon(isLateNight ? Icons.nightlight_round : Icons.apps, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(appName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                            Text(_formatTimestamp(timestamp), style: TextStyle(color: isLateNight ? Colors.white70 : Colors.white54, fontSize: 12)),
                          ],
                        ),
                      ),
                      Icon(isExpanded ? Icons.expand_less : Icons.expand_more, color: Colors.white54),
                    ],
                  ),
                  AnimatedCrossFade(
                    firstChild: const SizedBox.shrink(),
                    secondChild: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(color: Colors.white24, height: 20),
                        _detailRow("Event Type", eventType),
                        const SizedBox(height: 8),
                        _detailRow("Window Title", details['window_title']),
                        const SizedBox(height: 8),
                        _detailRow("Category", details['category']?.toString().toUpperCase()),
                        if (isLateNight) ...[
                          const SizedBox(height: 8),
                          const Text("⚠️ Late Night Activity", style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                        ]
                      ],
                    ),
                    crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 200),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String? value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.blueAccent, fontSize: 11, fontWeight: FontWeight.bold)),
        Text(value ?? 'N/A', style: const TextStyle(color: Colors.white, fontSize: 14)),
      ],
    );
  }

  Widget _buildNoDataWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, color: Colors.white24, size: 64),
          const SizedBox(height: 16),
          const Text("No logs found for this date", style: TextStyle(color: Colors.white54)),
          TextButton(onPressed: () { setState(() => _selectedDate = null); _refreshLogs(); }, child: const Text("Clear Filter")),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off, color: Colors.redAccent, size: 64),
          const SizedBox(height: 16),
          Text(_errorMessage, style: const TextStyle(color: Colors.white)),
          ElevatedButton(onPressed: _refreshLogs, child: const Text("Retry")),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}