class NotificationModel {
  final int id;
  final String title;
  final String body;
  bool isRead; // This can be changed in the patientapp
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: int.parse(json['id'].toString()),
      title: json['title'] ?? 'No Title',
      body: json['body'] ?? 'No Content',
      isRead: json['is_read'] as bool,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}