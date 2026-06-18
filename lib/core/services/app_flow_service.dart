import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/routes/app_routes.dart';

class AppFlowService {
  static String resolveGuestEntryRoute() {
    if (!StorageService.hasSeenLandingIntro) {
      return AppRoute.getHomepage();
    }
    return AppRoute.getRoleselection();
  }

  static Future<void> markLandingIntroSeen() async {
    await StorageService.saveLandingIntroSeen(true);
  }

  static String resolveDashboardRoute({
    String? professionType,
  }) {
    final String normalizedProfession =
        (professionType ?? StorageService.professionType ?? '')
            .trim()
            .toLowerCase();

    if (normalizedProfession.isEmpty || normalizedProfession == 'null') {
      return AppRoute.getUserMenubar();
    }

    switch (normalizedProfession) {
      case 'trainer_coach':
        return AppRoute.getTrainerDashboard();
      case 'nutritionist':
        return AppRoute.getNutritionistDashboard();
      case 'supplement_supplier':
        return AppRoute.getDashboardScreenModuleRoute();
      default:
        return AppRoute.getUserMenubar();
    }
  }

  static String? resolveCreateProfileRouteIfNeeded({
    String? userType,
    String? professionType,
    String? profileCompletedMessage,
  }) {
    final String completion = (profileCompletedMessage ??
            StorageService.profileCompletedMessage ??
            '')
        .trim()
        .toLowerCase();
    final bool requiresProfile = completion.contains('incomplete');
    if (!requiresProfile) {
      return null;
    }

    final String normalizedUserType =
        (userType ?? StorageService.userType ?? '').trim().toLowerCase();
    final String normalizedProfession =
        (professionType ?? StorageService.professionType ?? '')
            .trim()
            .toLowerCase();

    if (normalizedUserType == 'individual' &&
        (normalizedProfession.isEmpty || normalizedProfession == 'null')) {
      return AppRoute.getCameraAccess();
    }

    if (normalizedProfession == 'trainer_coach' ||
        normalizedProfession == 'nutritionist') {
      return AppRoute.getTrainerCreateProfile();
    }

    if (normalizedProfession == 'supplement_supplier') {
      return AppRoute.getSupplierCreateProfile();
    }

    return AppRoute.getCompleteProfileScreen();
  }

  static String resolvePlanType({
    String? role,
    String? userType,
    String? professionType,
  }) {
    final String normalizedRole =
        (role ?? StorageService.role ?? '').trim().toLowerCase();
    final String normalizedUserType =
        (userType ?? StorageService.userType ?? '').trim().toLowerCase();
    final String normalizedProfession =
        (professionType ?? StorageService.professionType ?? '')
            .trim()
            .toLowerCase();

    if (normalizedRole == 'professional' ||
        normalizedUserType == 'professional') {
      return 'professional';
    }

    if (normalizedProfession == 'trainer_coach' ||
        normalizedProfession == 'nutritionist' ||
        normalizedProfession == 'supplement_supplier') {
      return 'professional';
    }

    return 'individual';
  }
}
