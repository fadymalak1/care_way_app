import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

class PusherService {
  static final PusherService _instance = PusherService._internal();
  factory PusherService() => _instance;
  PusherService._internal();

  final PusherChannelsFlutter _pusher = PusherChannelsFlutter.getInstance();
  bool _connected = false;

  Future<void> initPusher(
    int userId,
    String token, {
    required Function(Map<String, dynamic>) onNotification,
    String apiKey = "ec9e5b50bab1cd5c0780",
    String cluster = "eu",
    String authEndpoint = "http://back.stoneempireegypt.com/broadcasting/auth",
  }) async {
    try {
      await _pusher.init(
        apiKey: apiKey,
        cluster: cluster,
        authEndpoint: authEndpoint,
        onAuthorizer: (channelName, socketId, options) async {
          // إرسال الـ Bearer token للـ Laravel
          final res = await http.post(
            Uri.parse(authEndpoint),
            headers: {
              "Authorization": "Bearer $token",
              "Content-Type": "application/json",
              "Accept": "application/json",
            },
            body: jsonEncode({
              "channel_name": channelName,
              "socket_id": socketId,
            }),
          );

          if (res.statusCode == 200) {
            return jsonDecode(res.body);
          } else {
            throw Exception("Auth failed: ${res.statusCode} ${res.body}");
          }
        },
        onConnectionStateChange: (currentState, previousState) {
          print("Pusher state: $currentState (prev: $previousState)");
        },
        onError: (message, code, e) {
          print("Pusher error: $message | code: $code | e: $e");
        },
      );

      // اسم القناة الخاصة بالمستخدم
      final channelName = "private-user.$userId";

      // الاشتراك في القناة
      await _pusher.subscribe(
        channelName: channelName,
        onEvent: (event) {
          try {
            final data = jsonDecode(event.data);
            if (data is Map<String, dynamic>) {
              onNotification(data);
            }
          } catch (e) {
            print("Pusher event parse error: $e");
          }
        },
      );

      await _pusher.connect();
      _connected = true;
    } catch (e) {
      print("Pusher init exception: $e");
    }
  }

  Future<void> disconnect() async {
    if (_connected) {
      await _pusher.disconnect();
      _connected = false;
    }
  }
}
