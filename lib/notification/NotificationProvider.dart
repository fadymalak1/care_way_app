import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'notification_service.dart';

class NotificationProvider with ChangeNotifier {
  List<Map<String, dynamic>> _notifications = [];

  List<Map<String, dynamic>> get notifications => _notifications;

  Future<void> fetchUnreadNotifications(String token) async {
    try {
      final response = await http.get(
        Uri.parse("http://back.stoneempireegypt.com/api/notifications/unread"),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _notifications = List<Map<String, dynamic>>.from(
          data['unread_notifications'],
        );
        notifyListeners();

        // عرض كل إشعار محلي
        for (var notif in _notifications) {
          NotificationService().showNotification(
            notif['data']['title'] ?? 'New Notification',
            notif['data']['message'] ?? '',
          );
        }
      } else {
        print("❌ فشل في جلب الإشعارات: ${response.body}");
      }
    } catch (e) {
      print("❌ خطأ في جلب الإشعارات: $e");
    }
  }

  void addNotification(Map<String, dynamic> data) {
    _notifications.insert(0, data);
    notifyListeners();

    // عرض إشعار جديد محليًا
    NotificationService().showNotification(
      data['title'] ?? 'New Notification',
      data['message'] ?? '',
    );
  }
}
