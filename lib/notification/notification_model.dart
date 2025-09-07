class MyNotification {
  final String title;
  final String body;
  final DateTime date;

  MyNotification({required this.title, required this.body, required this.date});

  factory MyNotification.fromJson(Map<String, dynamic> json) {
    return MyNotification(
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
    );
  }
}
