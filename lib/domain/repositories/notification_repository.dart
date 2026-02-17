import '../entities/notification_entity.dart';

abstract class NotificationRepository {
  Future<void> initialize();

  Stream<NotificationEntity> get onNotificationReceived;

  Stream<String> get onTokenChanged;

  Stream<bool> get onTokenSaveStatusChanged;

  Future<NotificationEntity> sendTestNotification();
}
