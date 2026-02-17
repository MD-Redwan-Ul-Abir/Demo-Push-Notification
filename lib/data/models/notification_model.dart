import '../../domain/entities/notification_entity.dart';

class NotificationModel extends NotificationEntity {
  const NotificationModel({
    required super.title,
    required super.body,
    required super.receivedAt,
  });

  factory NotificationModel.fromRemoteMessage(String? title, String? body) {
    return NotificationModel(
      title: title ?? 'No Title',
      body: body ?? 'No Body',
      receivedAt: DateTime.now(),
    );
  }

  factory NotificationModel.test() {
    final now = DateTime.now();
    return NotificationModel(
      title: 'Test Notification',
      body: 'This is a test at ${now.hour}:${now.minute.toString().padLeft(2, '0')}',
      receivedAt: now,
    );
  }
}
