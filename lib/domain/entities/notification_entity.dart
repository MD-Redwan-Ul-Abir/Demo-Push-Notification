class NotificationEntity {
  final String title;
  final String body;
  final DateTime receivedAt;

  const NotificationEntity({
    required this.title,
    required this.body,
    required this.receivedAt,
  });
}
