import 'package:get/get.dart';

import '../../data/datasources/firebase_messaging_datasource.dart';
import '../../data/datasources/firestore_datasource.dart';
import '../../data/datasources/local_notification_datasource.dart';
import '../../data/repositories/notification_repository_impl.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../presentation/controllers/notification_controller.dart';

class DependencyInjection {
  static void init() {
    // Datasources
    Get.lazyPut(() => FirebaseMessagingDatasource(), fenix: true);
    Get.lazyPut(() => LocalNotificationDatasource(), fenix: true);
    Get.lazyPut(() => FirestoreDatasource(), fenix: true);

    // Repository
    Get.lazyPut<NotificationRepository>(
      () => NotificationRepositoryImpl(
        messagingDatasource: Get.find(),
        localNotificationDatasource: Get.find(),
        firestoreDatasource: Get.find(),
      ),
      fenix: true,
    );

    // Controller
    Get.put(NotificationController(repository: Get.find()));
  }
}
