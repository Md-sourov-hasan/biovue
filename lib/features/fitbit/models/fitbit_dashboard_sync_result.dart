import 'package:biovue/features/User/presentation/dashboard/widgets/user_dashboard_data.dart';

class FitbitDashboardSyncResult {
  const FitbitDashboardSyncResult({
    required this.deviceName,
    required this.syncedAtLabel,
    required this.healthItems,
    this.steps,
    this.sleepHours,
    this.restingHeartRate,
  });

  final String deviceName;
  final String syncedAtLabel;
  final List<DashboardHealthItem> healthItems;
  final int? steps;
  final double? sleepHours;
  final int? restingHeartRate;
}
