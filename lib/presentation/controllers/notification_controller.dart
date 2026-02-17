import 'dart:developer';

import 'package:get/get.dart';

import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';

class NotificationController extends GetxController {
  final NotificationRepository _repository;

  NotificationController({required NotificationRepository repository})
      : _repository = repository;

  final fcmToken = ''.obs;
  final notifications = <NotificationEntity>[].obs;
  final tokenSaved = false.obs;

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    _repository.onNotificationReceived.listen((notification) {
      notifications.insert(0, notification);
    });

    _repository.onTokenChanged.listen((token) {
      fcmToken.value = token;
      log('FCM Token: $token');
    });

    _repository.onTokenSaveStatusChanged.listen((saved) {
      tokenSaved.value = saved;
      if (!saved) {
        Get.snackbar(
          'Firestore Error',
          'Failed to save device token',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 5),
        );
      }
    });

    await _repository.initialize();
  }

  Future<void> sendTestNotification() async {
    await _repository.sendTestNotification();
  }
}
