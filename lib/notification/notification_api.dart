import 'dart:convert';
import 'package:http/http.dart' as http;

class NotificationApi {
  final String baseUrl = "http://back.stoneempireegypt.com/api";

  Future<List<dynamic>> fetchNotifications(String token) async {
    final res = await http.get(
      Uri.parse("$baseUrl/notifications"),
      headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return (data['notifications'] ?? []) as List<dynamic>;
    } else {
      throw Exception(
        "Failed to load notifications: ${res.statusCode} ${res.body}",
      );
    }
  }

  Future<List<dynamic>> fetchUnreadNotifications(String token) async {
    final res = await http.get(
      Uri.parse("$baseUrl/notifications/unread"),
      headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return (data['unread_notifications'] ?? []) as List<dynamic>;
    } else {
      throw Exception("Failed to load unread: ${res.statusCode} ${res.body}");
    }
  }

  // ملاحظة: في الباك عندك route: POST /api/notifications/mark-as-read/{id}
  Future<void> markAsRead(String id, String token) async {
    final res = await http.post(
      Uri.parse("$baseUrl/notifications/mark-as-read/$id"),
      headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
    );
    if (res.statusCode != 200) {
      throw Exception("Failed to mark as read: ${res.statusCode} ${res.body}");
    }
  }
}
