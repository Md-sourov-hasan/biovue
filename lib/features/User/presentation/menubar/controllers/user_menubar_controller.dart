import 'package:biovue/routes/app_routes.dart';
import 'package:get/get.dart';

class UserMenuBarController extends GetxController {
  final RxInt selectedIndex = 0.obs;

  void setSelectedIndex(int index) {
    selectedIndex.value = index;
  }

  bool navigateToIndex(int index) {
    final String? targetRoute = _routeForIndex(index);
    if (targetRoute == null) return false;

    if (Get.currentRoute == targetRoute) return true;
    Get.toNamed(targetRoute);
    return true;
  }

  String? _routeForIndex(int index) {
    switch (index) {
      case 0:
        return AppRoute.getUserDashboard();
      case 1:
        return AppRoute.getBeforeProjection();
      case 2:
        return AppRoute.getProjectionGallery();
      case 3:
        return AppRoute.getAssignedPrograms();
      case 4:
        return AppRoute.getCurrentInsights();
      case 5:
        return AppRoute.getHabitsdashboard();
      case 6:
        return AppRoute.getScheduleReminders();
      case 7:
        return AppRoute.getuserSupportHub();
      case 8:
        return AppRoute.getuserconversationlist();
      case 9:
        return AppRoute.getusersettings();
      default:
        return null;
    }
  }
}
