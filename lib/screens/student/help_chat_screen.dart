import 'dart:async';
import 'package:flutter/material.dart';

class HelpChatScreen extends StatefulWidget {
  const HelpChatScreen({super.key});

  @override
  State<HelpChatScreen> createState() => _HelpChatScreenState();
}

class _HelpChatScreenState extends State<HelpChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<_ChatMessage> _messages = [];
  bool _aiTyping = false;

  final List<String> _quickReplies = [
    "How to raise a complaint?",
    "Check complaint status",
    "Login issue",
    "Change password",
    "Profile update",
    "How to logout",
  ];

  /// 📤 SEND MESSAGE
  void sendMessage(String text) {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add(_ChatMessage(text, true));
      _controller.clear();
    });

    _startAITyping(text);
  }

  /// 🤖 AI TYPING EFFECT
  void _startAITyping(String userText) {
    setState(() => _aiTyping = true);

    final reply = _getAIReply(userText.toLowerCase());

    String currentText = "";
    int index = 0;

    Timer.periodic(const Duration(milliseconds: 35), (timer) {
      if (index < reply.length) {
        currentText += reply[index];
        index++;

        setState(() {
          if (_messages.isNotEmpty && !_messages.last.isUser) {
            _messages.removeLast();
          }
          _messages.add(_ChatMessage(currentText, false));
        });
      } else {
        timer.cancel();
        setState(() => _aiTyping = false);
      }
    });
  }

  /// 🧠 SMART AI LOGIC
  String _getAIReply(String msg) {
    if (msg.contains("hello") || msg.contains("hi")) {
      return "Hello 👋 I’m your college help assistant. How can I help you?";
    } else if (msg.contains("complaint")) {
      return "You can raise a complaint from Dashboard → Add Complaint. Admin will review it soon.";
    } else if (msg.contains("status")) {
      return "Open Dashboard → My Complaints to check status.";
    } else if (msg.contains("login")) {
      return "Please verify email & password. You can reset password from Profile.";
    } else if (msg.contains("password")) {
      return "Go to Profile → Change Password.";
    } else if (msg.contains("profile")) {
      return "Profile section lets you update name & photo.";
    } else if (msg.contains("logout")) {
      return "Logout option is available in Profile screen.";
    } else {
      return "I'm here to help 🙂 Please explain your issue.";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Help Assistant"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.indigo,
      ),
      body: Column(
        children: [
          /// 💬 CHAT AREA
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _messages.length + (_aiTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (_aiTyping && index == _messages.length) {
                  return const Padding(
                    padding: EdgeInsets.only(left: 12, top: 8),
                    child: Text(
                      "AI is typing...",
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: Colors.grey,
                      ),
                    ),
                  );
                }

                final msg = _messages[index];
                return Align(
                  alignment:
                  msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    constraints: const BoxConstraints(maxWidth: 280),
                    decoration: BoxDecoration(
                      gradient: msg.isUser
                          ? const LinearGradient(
                        colors: [Color(0xFF3949AB), Color(0xFF1A237E)],
                      )
                          : null,
                      color:
                      msg.isUser ? null : Colors.grey.shade200,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(14),
                        topRight: const Radius.circular(14),
                        bottomLeft: Radius.circular(msg.isUser ? 14 : 0),
                        bottomRight: Radius.circular(msg.isUser ? 0 : 14),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: Offset(1, 2),
                        )
                      ],
                    ),
                    child: Text(
                      msg.text,
                      style: TextStyle(
                        color:
                        msg.isUser ? Colors.white : Colors.black87,
                        fontSize: 14,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          /// ⚡ QUICK RESPONSES
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: _quickReplies.map((text) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ActionChip(
                    label: Text(text),
                    elevation: 2,
                    backgroundColor: Colors.indigo.shade50,
                    labelStyle:
                    const TextStyle(color: Colors.indigo),
                    onPressed: () => sendMessage(text),
                  ),
                );
              }).toList(),
            ),
          ),

          /// ⌨️ INPUT AREA (PREMIUM)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                )
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Ask something...",
                      border: InputBorder.none,
                    ),
                    onSubmitted: sendMessage,
                  ),
                ),
                CircleAvatar(
                  backgroundColor: Colors.indigo,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: () => sendMessage(_controller.text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 💬 MESSAGE MODEL
class _ChatMessage {
  final String text;
  final bool isUser;

  _ChatMessage(this.text, this.isUser);
}
