import 'package:biovue/core/services/app_flow_service.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';

class SplashController extends ChangeNotifier {
  late final AnimationController progressController;
  late final Animation<double> progress;

  SplashController({required TickerProvider vsync}) {
    progressController = AnimationController(
      vsync: vsync,
      duration: const Duration(seconds: 2),
    );

    // 0..1 progress for a single run.
    progress = CurvedAnimation(
      parent: progressController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    progressController.dispose();
    super.dispose();
  }

  /// Checks startup state and returns the next route for the new app flow.
  Future<SplashRouteDecision> getNextRoute() async {
    debugPrint('━━━━ SPLASH SCREEN: CHECKING AUTO-LOGIN ━━━━');

    final token = StorageService.token;

    debugPrint('Token exists: ${token != null}');
    if (token != null) {
      debugPrint('Token: ${token.substring(0, 10)}...');
    }

    if (token == null) {
      final String guestRoute = AppFlowService.resolveGuestEntryRoute();
      if (guestRoute == AppRoute.getHomepage()) {
        await AppFlowService.markLandingIntroSeen();
      }
      debugPrint('✗ No token found - Navigating to $guestRoute');
      return SplashRouteDecision(guestRoute);
    }

    final String? createProfileRoute =
        AppFlowService.resolveCreateProfileRouteIfNeeded();
    if (createProfileRoute != null) {
      return SplashRouteDecision(createProfileRoute);
    }

    debugPrint('✓ Token found - Auto-login enabled');
    final String nextRoute = AppFlowService.resolveDashboardRoute();
    debugPrint('Navigating to: $nextRoute');

    return SplashRouteDecision(nextRoute);
  }

  Future<void> start({VoidCallback? onDone}) async {
    await progressController.forward(from: 0);
    onDone?.call();
  }
}

class SplashRouteDecision {
  final String route;
  final Object? arguments;

  const SplashRouteDecision(this.route, {this.arguments});
}
