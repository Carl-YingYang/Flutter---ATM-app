import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ---------------------------- NOTIFICATIONS PAGE ----------------------------

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<Map<String, dynamic>> notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  // ---------------------------- LOADERS ----------------------------
  Future<void> _loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList("history_list") ?? [];

    setState(() {
      notifications = history
          .map((e) => jsonDecode(e) as Map<String, dynamic>)
          .toList();
    });
  }

  // ---------------------------- ACTIONS ----------------------------
  void _markAllAsRead() async {
    setState(() {
      for (var notif in notifications) {
        notif["unread"] = false;
      }
    });
    await _saveBack();
  }

  void _removeNotification(int index) async {
    setState(() {
      notifications.removeAt(index);
    });
    await _saveBack();
  }

  Future<void> _saveBack() async {
    final prefs = await SharedPreferences.getInstance();
    final list = notifications.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList("history_list", list);
  }

  // ---------------------------- UI ----------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,

      /// APP BAR
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 0.6,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.check_circle_outline, color: Colors.white70),
            onPressed: _markAllAsRead,
          ),
        ],
      ),

      /// BODY
      body: Stack(
        fit: StackFit.expand,
        children: [
          /// BACKGROUND
          Image.asset('lib/images/bg_dash_v4.jpg', fit: BoxFit.cover),

          /// FOREGROUND
          SafeArea(
            child: notifications.isEmpty
                ? const Center(
                    child: Text(
                      "No notifications yet",
                      style: TextStyle(color: Colors.white70),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notif = notifications[index];
                      return _buildNotificationTile(notif, index);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // ---------------------------- WIDGETS ----------------------------

  Widget _buildNotificationTile(Map<String, dynamic> notif, int index) {
    return Dismissible(
      key: Key(notif["title"].toString() + index.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        color: Colors.redAccent,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _removeNotification(index),
      child: Card(
        color: notif["unread"] == true
            ? Colors.blueAccent.withOpacity(0.2)
            : Colors.white.withOpacity(0.1),
        child: ListTile(
          leading: Text(
            notif["icon"] ?? "🔔",
            style: const TextStyle(fontSize: 22),
          ),
          title: Text(
            notif["title"] ?? "",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            notif["message"] ?? "",
            style: const TextStyle(color: Colors.white70),
          ),
          trailing: Text(
            notif["time"] ?? "",
            style: const TextStyle(color: Colors.white54),
          ),
        ),
      ),
    );
  }
}
