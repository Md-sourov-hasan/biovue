import 'package:biovue/core/common/controllers/current_user_avatar_controller.dart';
import 'package:biovue/features/User/controllers/dashboard/user_notification_controller.dart';
import 'package:get/get.dart';

class ControllerBinder extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CurrentUserAvatarController>(
      () => CurrentUserAvatarController(),
      fenix: true,
    );
    Get.lazyPut<UserNotificationController>(() => UserNotificationController(),
        fenix: true);
    // Get.lazyPut<LogInController>(
    //       () => LogInController(),
    //   fenix: true,
    // );
  }
}
