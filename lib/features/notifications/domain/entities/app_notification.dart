import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type;
  final bool isRead;
  final DateTime createdAt;

  /// Week the notification is about (schedule notifications).
  final DateTime? weekStart;

  /// How many shifts the employee has that week (schedule notifications).
  final int? shifts;

  /// Period the notification is about (leave and swap decisions).
  final DateTime? from;
  final DateTime? to;

  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.type = 'general',
    this.isRead = false,
    required this.createdAt,
    this.weekStart,
    this.shifts,
    this.from,
    this.to,
  });

  static DateTime? _date(Object? v) => v is Timestamp ? v.toDate() : null;

  factory AppNotification.fromDoc(String id, Map<String, dynamic> data) {
    return AppNotification(
      id: id,
      userId: data['userId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      type: data['type'] as String? ?? 'general',
      isRead: data['isRead'] as bool? ?? false,
      createdAt: _date(data['createdAt']) ?? DateTime.now(),
      weekStart: _date(data['weekStart']),
      shifts: (data['shifts'] as num?)?.toInt(),
      from: _date(data['from']),
      to: _date(data['to']),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'title': title,
        'body': body,
        'type': type,
        'isRead': isRead,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}
