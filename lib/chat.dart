import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyChatPage extends StatefulWidget {
  const MyChatPage({super.key, required this.title});
  final String title;

  @override
  State<MyChatPage> createState() => _MyChatPageState();
}

class ChatMessage {
  String messageContent;
  String messageType;
  ChatMessage({required this.messageContent, required this.messageType});
}

class _MyChatPageState extends State<MyChatPage> {
  final TextEditingController te_message = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<ChatMessage> messages = [];
  Timer? _timer;

  // Theme Colors
  final Color bgDark = const Color(0xFF0F172A);
  final Color cardDark = const Color(0xFF1E293B);
  final Color accentCyan = const Color(0xFF22D3EE);

  @override
  void initState() {
    super.initState();
    // Start polling for new messages every 2 seconds
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      view_message();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    te_message.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> view_message() async {
    try {
      final pref = await SharedPreferences.getInstance();
      String baseUrl = pref.getString('url') ?? "";
      String url = '${baseUrl}user_viewchat';

      var response = await http.post(Uri.parse(url), body: {
        'from_id': pref.getString("lid") ?? "",
        'to_id': pref.getString("clid") ?? "1" // Defaulting to Admin ID if not set
      });

      var jsondata = json.decode(response.body);
      if (jsondata['status'] == "ok") {
        var arr = jsondata["data"];
        List<ChatMessage> tempMessages = [];

        for (var msg in arr) {
          bool isMe = pref.getString("lid") == msg['from'].toString();
          tempMessages.add(ChatMessage(
            messageContent: msg['msg'],
            messageType: isMe ? "sender" : "receiver",
          ));
        }

        if (mounted) {
          setState(() {
            messages = tempMessages;
          });
        }
      }
    } catch (e) {
      debugPrint("Chat View Error: $e");
    }
  }

  Future<void> sendMessage() async {
    String msgText = te_message.text.trim();
    if (msgText.isEmpty) return;

    try {
      final pref = await SharedPreferences.getInstance();
      String baseUrl = pref.getString('url') ?? "";
      String url = '${baseUrl}user_sendchat';

      te_message.clear();

      await http.post(Uri.parse(url), body: {
        'message': msgText,
        'from_id': pref.getString("lid") ?? "",
        'to_id': pref.getString("clid") ?? "1"
      });

      view_message(); // Refresh immediately
    } catch (e) {
      debugPrint("Send Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: cardDark,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: accentCyan, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Text("Online Support", style: TextStyle(fontSize: 10, color: Colors.greenAccent)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: messages.length,
              padding: const EdgeInsets.all(15),
              itemBuilder: (context, index) {
                bool isMe = messages[index].messageType == "sender";
                return _buildChatBubble(messages[index].messageContent, isMe);
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildChatBubble(String text, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isMe ? accentCyan : cardDark,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 5,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isMe ? bgDark : Colors.white,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardDark,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: bgDark,
                borderRadius: BorderRadius.circular(30),
              ),
              child: TextField(
                controller: te_message,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "Type a message...",
                  hintStyle: TextStyle(color: Colors.white24),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          CircleAvatar(
            backgroundColor: accentCyan,
            radius: 25,
            child: IconButton(
              icon: Icon(Icons.send, color: bgDark),
              onPressed: sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}