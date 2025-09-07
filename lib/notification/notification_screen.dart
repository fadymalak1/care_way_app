import 'package:flutter/material.dart';
import 'package:g_project/notification/notification_api.dart';
import 'package:g_project/notification/pusher_service.dart';
import 'package:g_project/notification/notification_service.dart'; // ✅ علشان الإشعارات المحلية
import 'package:shared_preferences/shared_preferences.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final NotificationApi _api = NotificationApi();
  final PusherService _pusher = PusherService();

  List<dynamic> notifications = [];
  bool loading = true;
  String? token;
  int? userId;

  @override
  void initState() {
    super.initState();
    _initAll();
  }

  @override
  void dispose() {
    _pusher.disconnect();
    super.dispose();
  }

  Future<void> _initAll() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('token');
    userId = prefs.getInt('user_id');

    if (token == null || userId == null) {
      setState(() => loading = false);
      return;
    }

    try {
      // 1) جلب الغير مقروء
      final unread = await _api.fetchUnreadNotifications(token!);
      // 2) جلب الكل
      final all = await _api.fetchNotifications(token!);

      // دمج وترتيب
      final read = all.where((n) => n['read_at'] != null).toList();
      notifications = [...unread, ...read];

      // === استدعاء initPusher الصحيح من PusherService ===
      await _pusher.initPusher(
        userId!,
        token!,
        onNotification: (Map<String, dynamic> data) async {
          // نضمن أن شكل الـ data يتوافق مع ما نستخدمه في الواجهة
          // نحاول الحصول على نسخة قابلة للعرض من الإشعار
          final displayItem = {
            'id':
                data['id'] ?? data['notification_id'] ?? UniqueKey().toString(),
            'data': data['data'] ?? data,
            'created_at':
                data['created_at'] ?? DateTime.now().toIso8601String(),
            'read_at': null,
          };

          if (mounted) {
            setState(() {
              notifications.insert(0, displayItem);
            });
          } else {
            notifications.insert(0, displayItem);
          }

          // عرض إشعار محلي للمستخدم
          final title =
              (displayItem['data'] is Map &&
                      displayItem['data']['title'] != null)
                  ? displayItem['data']['title'].toString()
                  : 'New Notification';
          final message =
              (displayItem['data'] is Map &&
                      displayItem['data']['message'] != null)
                  ? displayItem['data']['message'].toString()
                  : (displayItem['data'].toString());

          NotificationService().showNotification(title, message);
        },
        // لو حابة تغيّري القيم دي استخدمي القيم اللي عندك في الباك
        apiKey: 'ec9e5b50bab1cd5c0780',
        cluster: 'eu',
        authEndpoint: 'http://back.stoneempireegypt.com/broadcasting/auth',
      );
    } catch (e) {
      print("Notifications init error: $e");
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _markAsRead(String id) async {
    if (token == null) return;
    try {
      await _api.markAsRead(id, token!);
      final idx = notifications.indexWhere((n) => n['id'] == id);
      if (idx != -1) {
        setState(() {
          notifications[idx]['read_at'] =
              DateTime.now().toUtc().toIso8601String();
        });
      }
    } catch (e) {
      print("Mark as read error: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Failed to mark read")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notifications")),
      body:
          loading
              ? const Center(child: CircularProgressIndicator())
              : notifications.isEmpty
              ? const Center(child: Text("No notifications"))
              : RefreshIndicator(
                onRefresh: _initAll,
                child: ListView.builder(
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final n = notifications[index];
                    final data = n['data'] ?? {};
                    final message =
                        data is Map
                            ? (data['message'] ?? data['title'] ?? 'No message')
                            : data.toString();
                    final createdAt = n['created_at'] ?? '';
                    final isUnread = n['read_at'] == null;

                    return ListTile(
                      tileColor: isUnread ? Colors.white : Colors.grey[100],
                      leading:
                          isUnread
                              ? const Icon(
                                Icons.circle,
                                color: Colors.red,
                                size: 10,
                              )
                              : null,
                      title: Text(message.toString()),
                      subtitle: Text(createdAt.toString()),
                      onTap: () async {
                        if (isUnread) {
                          await _markAsRead(n['id'].toString());
                        }
                        final orderId = (data is Map) ? data['order_id'] : null;
                        if (orderId != null) {
                          // TODO: فتح صفحة تفاصيل الأوردر
                        }
                      },
                    );
                  },
                ),
              ),
    );
  }
}
