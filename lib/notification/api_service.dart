import 'dart:convert';
import 'package:g_project/features/auth/service/storage_service.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final String baseUrl = "http://back.stoneempireegypt.com/api";

  Future<List<dynamic>> getNotifications() async {
    final _storage = StorageService();
    final token = await _storage.getToken();


    final response = await http.get(
      Uri.parse("$baseUrl/notifications"),
      headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['notifications'] ?? [];
    } else {
      throw Exception(
        "فشل في تحميل الإشعارات: ${response.statusCode} - ${response.body}",
      );
    }
  }
}
