class LimitNotification {
  final String id;
  final String limiteId;
  final String title;
  final String message;
  final DateTime createdAt;
  bool isRead;

  LimitNotification({
    required this.id,
    required this.limiteId,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'limiteId': limiteId,
      'title': title,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
    };
  }

  factory LimitNotification.fromMap(Map<String, dynamic> map) {
    return LimitNotification(
      id: map['id'] as String,
      limiteId: map['limiteId'] as String,
      title: map['title'] as String,
      message: map['message'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      isRead: map['isRead'] as bool? ?? false,
    );
  }
}
