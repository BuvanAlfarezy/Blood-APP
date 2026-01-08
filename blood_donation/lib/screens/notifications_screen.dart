import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class NotificationItem {
  final int id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final String? createdAt;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    this.createdAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'],
      title: json['title'],
      message: json['message'],
      type: json['type'],
      isRead: json['is_read'] == 1,
      createdAt: json['created_at'],
    );
  }
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationItem> notifications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    try {
      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/notifications'),
      );

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        setState(() {
          notifications = data
              .map((e) => NotificationItem.fromJson(e))
              .toList();
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load notifications');
      }
    } catch (e) {
      print(e);
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> markAsRead(NotificationItem notif, int index) async {
    if (notif.isRead) return;
    final url = Uri.parse(
      'http://10.0.2.2:8000/api/notifications/${notif.id}/read',
    );
    try {
      final response = await http.patch(url);
      if (response.statusCode == 200) {
        setState(() {
          notifications[index] = NotificationItem(
            id: notif.id,
            title: notif.title,
            message: notif.message,
            type: notif.type,
            isRead: true,
            createdAt: notif.createdAt,
          );
        });
      } else {
        print('Notifikasi gagal ditandai sebagai dibaca');
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //Ubah Background
      backgroundColor: Colors.white,
      //Ubah Background
      appBar: AppBar(
        //Ubah Background Atas
        title: const Text('Notifikasi'),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        //Ubah Background Atas
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : notifications.isEmpty
          ? _emptyState()
          : _notifList(),
    );
  }

  Widget _notifList() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: notifications.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final notif = notifications[index];
        return Dismissible(
          key: ValueKey(notif.id),
          direction: DismissDirection.endToStart,
          background: _deleteBg(),
          onDismissed: (_) {
            setState(() {
              notifications.removeAt(index);
            });
          },
          child: GestureDetector(
            onTap: () => markAsRead(notif, index),
            child: _notifCard(notif),
          ),
        );
      },
    );
  }

  Widget _notifCard(NotificationItem notif) {
    final Color color = _typeColor(notif.type);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // Ubah Card Notif Yang Sudah Dibaca
        color: notif.isRead ? Colors.white : color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color,
            // Ubah Warna Icon
            child: const Icon(Icons.notifications, color: Colors.white),
            // Ubah Warna Icon
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notif.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  notif.message,
                  // ubah Teks Pesan
                  style: TextStyle(color: Colors.grey.shade700, height: 1.3),
                  // ubah Teks Pesan
                ),
                const SizedBox(height: 8),
                Text(
                  notif.createdAt ?? 'Sekarang',
                  // Warna Just Now text
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _deleteBg() {
    return Container(
      padding: const EdgeInsets.only(right: 20),
      alignment: Alignment.centerRight,
      decoration: BoxDecoration(
        color: Colors.red.shade400,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.delete, color: Colors.white),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.notifications_off, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Belum ada notifikasi',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // Ubah Bacground Icon Notif
  Color _typeColor(String type) {
    switch (type) {
      case 'success':
        return Colors.green;
      case 'warning':
        return Colors.orange;
      case 'error':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }
}
