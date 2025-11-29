import 'dart:async';
import 'package:flutter/material.dart';

class PersonalAIPage extends StatefulWidget {
  const PersonalAIPage({super.key});

  @override
  State<PersonalAIPage> createState() => _PersonalAIPageState();
}

class _PersonalAIPageState extends State<PersonalAIPage> {
  final List<Map<String, dynamic>> _messages = [];
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();

  bool _isTyping = false;
  bool _hasShownOptions = false;

  final Map<String, dynamic> _qaFlow = {
    "Withdraw": {
      "answer": "💸 Go to 'Withdraw', enter amount, confirm with your PIN.",
    },
    "Check balance": {
      "answer": "📊 Tap 'Account Summary' to view your balance.",
    },
    "Deposit": {
      "answer": "🏦 Use linked bank or cash-in partners via 'Deposit' tab.",
    },
    "Transfer": {
      "answer": "🔄 Select 'Send Money', enter account number, confirm.",
    },
    "Change PIN": {
      "answer": "🔐 Go to 'Settings > Security' to change your PIN.",
    },
  };

  @override
  void initState() {
    super.initState();
    _showGeneralOptions();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _showGeneralOptions() {
    if (_hasShownOptions) return;
    _hasShownOptions = true;

    _messages.add({
      "sender": "bot",
      "text": "Hey 👋 What do you need help with today?",
      "options": _qaFlow.keys.toList(),
    });
    setState(() {});
    _scrollToBottom();
  }

  void _insertMessage(Map<String, dynamic> message) {
    _messages.add(message);
    _listKey.currentState?.insertItem(
      _messages.length - 1,
      duration: const Duration(milliseconds: 300),
    );
  }

  void _sendMessage(String question) {
    _insertMessage({"sender": "user", "text": question});
    _isTyping = true;
    _scrollToBottom();

    Future.delayed(const Duration(milliseconds: 1200), () {
      _isTyping = false;
      final botReply = _qaFlow.containsKey(question)
          ? "${_qaFlow[question]["answer"]}\n\nNeed more? Pick another option below 👇"
          : "ℹ️ Sorry, I don’t have direct info about: $question.\n\nTry another option 👇";

      _insertMessage({"sender": "bot", "text": botReply});
      _insertMessage({"sender": "bot", "options": _qaFlow.keys.toList()});
      _scrollToBottom();
    });
  }

  Widget _buildMessageBubble(String text, bool isUser) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: isUser
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: [
        if (!isUser) ...[
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFF4A6CF7),
            child: const Icon(Icons.android, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 260),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              gradient: isUser
                  ? const LinearGradient(
                      colors: [Color(0xFF4A6CF7), Color(0xFF3352F5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : const LinearGradient(
                      colors: [Color(0xFF1E1E2C), Color(0xFF151521)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white,
                height: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionButton(String text) {
    return GestureDetector(
      onTap: () => _sendMessage(text),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        margin: const EdgeInsets.only(right: 5, bottom: 5),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2C2C3A), Color(0xFF1E1E2C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 11.5,
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildOptions(List<String> options) {
    return Padding(
      padding: const EdgeInsets.only(left: 40, top: 4),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: options.map((opt) => _buildOptionButton(opt)).toList(),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Row(
      children: [
        const CircleAvatar(
          radius: 18,
          backgroundColor: Color(0xFF4A6CF7),
          child: Icon(Icons.android, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E2C),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  height: 6 + (i == 1 ? 3 : 0), // bounce effect
                  width: 6,
                  decoration: const BoxDecoration(
                    color: Colors.white70,
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: const Text(
          "ATM Support Assistant",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
            fontSize: 17,
          ),
        ),
        backgroundColor: const Color(0xFF151521),
        elevation: 6,
        shadowColor: Colors.black.withOpacity(0.4),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Expanded(
            child: AnimatedList(
              key: _listKey,
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              initialItemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index, animation) {
                if (_isTyping && index == _messages.length) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: _buildTypingIndicator(),
                  );
                }
                final msg = _messages[index];
                final isUser = msg["sender"] == "user";

                return SlideTransition(
                  position:
                      Tween<Offset>(
                        begin: const Offset(0, 0.25),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                  child: FadeTransition(
                    opacity: animation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (msg["text"] != null)
                          _buildMessageBubble(msg["text"], isUser),
                        if (msg["options"] != null)
                          _buildOptions(List<String>.from(msg["options"])),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
