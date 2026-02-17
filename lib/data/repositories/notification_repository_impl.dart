import 'dart:async';
import 'dart:developer';

import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/firebase_messaging_datasource.dart';
import '../datasources/firestore_datasource.dart';
import '../datasources/local_notification_datasource.dart';
import '../models/notification_model.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final FirebaseMessagingDatasource _messagingDatasource;
  final LocalNotificationDatasource _localNotificationDatasource;
  final FirestoreDatasource _firestoreDatasource;

  final _notificationController =
      StreamController<NotificationEntity>.broadcast();
  final _tokenController = StreamController<String>.broadcast();
  final _tokenSaveStatusController = StreamController<bool>.broadcast();

  NotificationRepositoryImpl({
    required FirebaseMessagingDatasource messagingDatasource,
    required LocalNotificationDatasource localNotificationDatasource,
    required FirestoreDatasource firestoreDatasource,
  })  : _messagingDatasource = messagingDatasource,
        _localNotificationDatasource = localNotificationDatasource,
        _firestoreDatasource = firestoreDatasource;

  @override
  Stream<NotificationEntity> get onNotificationReceived =>
      _notificationController.stream;

  @override
  Stream<String> get onTokenChanged => _tokenController.stream;

  @override
  Stream<bool> get onTokenSaveStatusChanged =>
      _tokenSaveStatusController.stream;

  @override
  Future<void> initialize() async {
    try {
      // Set up local notifications first (lightweight, no network)
      await _localNotificationDatasource.initialize();
      await _messagingDatasource.setForegroundPresentationOptions();

      // Listen to foreground messages
      _messagingDatasource.onForegroundMessage.listen((message) {
        final model = NotificationModel.fromRemoteMessage(
          message.notification?.title,
          message.notification?.body,
        );
        _notificationController.add(model);

        if (message.notification != null) {
          _localNotificationDatasource.show(
            title: model.title,
            body: model.body,
            id: message.notification.hashCode,
          );
        }
      });

      // Background-opened
      _messagingDatasource.onMessageOpenedApp.listen((message) {
        _notificationController.add(NotificationModel.fromRemoteMessage(
          message.notification?.title,
          message.notification?.body,
        ));
      });

      // Terminated-opened
      final initialMessage = await _messagingDatasource.getInitialMessage();
      if (initialMessage != null) {
        _notificationController.add(NotificationModel.fromRemoteMessage(
          initialMessage.notification?.title,
          initialMessage.notification?.body,
        ));
      }

      // Permission
      final settings = await _messagingDatasource.requestPermission();
      log('Notification permission: ${settings.authorizationStatus}');

      // Token
      final token = await _messagingDatasource.getToken();
      if (token != null) {
        _tokenController.add(token);
        _saveToken(token);
      }

      // Token refresh
      _messagingDatasource.onTokenRefresh.listen((newToken) {
        _tokenController.add(newToken);
        _saveToken(newToken);
      });

      // Topic subscription (non-blocking)
      _messagingDatasource.subscribeToTopic('all_devices').then((_) {
        log('Subscribed to topic: all_devices');
      }).catchError((e) {
        log('Failed to subscribe to topic: $e');
      });
    } catch (e) {
      log('Error initializing notifications: $e');
    }
  }

  Future<void> _saveToken(String token) async {
    final success = await _firestoreDatasource.saveDeviceToken(token);
    _tokenSaveStatusController.add(success);
  }

  @override
  Future<NotificationEntity> sendTestNotification() async {
    final model = NotificationModel.test();
    _notificationController.add(model);
    await _localNotificationDatasource.show(
      title: model.title,
      body: model.body,
    );
    return model;
  }
}
