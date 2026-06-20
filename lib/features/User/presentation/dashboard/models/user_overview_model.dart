class UserOverviewModel {
  UserOverviewModel({
    required this.success,
    required this.data,
  });

  final bool success;
  final UserOverviewData data;

  factory UserOverviewModel.fromJson(Map<String, dynamic> json) =>
      UserOverviewModel(
        success: json['success'] == true,
        data: UserOverviewData.fromJson(json['data'] ?? const <String, dynamic>{}),
      );
}

class UserOverviewData {
  UserOverviewData({
    required this.summary,
    required this.healthOverview,
    required this.settings,
  });

  final OverviewSummary summary;
  final HealthOverview healthOverview;
  final DashboardSettings settings;

  factory UserOverviewData.fromJson(Map<String, dynamic> json) =>
      UserOverviewData(
        summary: OverviewSummary.fromJson(
          _asStringMap(json['summary']) ?? json,
        ),
        healthOverview: HealthOverview.fromJson(
          _asStringMap(
                json['health_overview'] ??
                    json['healthOverview'] ??
                    json['health'],
              ) ??
              const <String, dynamic>{},
        ),
        settings: DashboardSettings.fromJson(
          _asStringMap(json['settings']) ?? const <String, dynamic>{},
        ),
      );
}

class OverviewSummary {
  OverviewSummary({
    required this.wellnessScore,
    required this.wellnessMax,
    required this.wellnessTrend,
    required this.wellnessFooter,
    required this.daysActive,
    required this.daysActiveStatus,
    required this.dataLoggedEntries,
    required this.dataLoggedLabel,
    required this.unitSystem,
  });

  final int wellnessScore;
  final int wellnessMax;
  final String wellnessTrend;
  final String wellnessFooter;
  final String daysActive;
  final String daysActiveStatus;
  final int dataLoggedEntries;
  final String dataLoggedLabel;
  final String unitSystem;

  factory OverviewSummary.fromJson(Map<String, dynamic> json) =>
      OverviewSummary(
        wellnessScore: _toInt(
          _asStringMap(json['wellness_score'])?['score'] ??
              json['wellness_score'] ??
              json['score'] ??
              json['wellness'],
        ),
        wellnessMax: _toInt(
          _asStringMap(json['wellness_score'])?['max'] ??
              json['wellness_max'] ??
              100,
        ),
        wellnessTrend: _firstNonEmptyString(<dynamic>[
              _asStringMap(json['wellness_score'])?['trend'],
              json['wellness_trend'],
            ]) ??
            '',
        wellnessFooter: _firstNonEmptyString(<dynamic>[
              _asStringMap(json['wellness_score'])?['footer'],
              json['wellness_footer'],
            ]) ??
            '',
        daysActive: _resolveDaysActive(
          json['days_active'],
          json,
        ),
        daysActiveStatus: _firstNonEmptyString(<dynamic>[
              _asStringMap(json['days_active'])?['status'],
              json['days_active_status'],
            ]) ??
            '',
        dataLoggedEntries: _toInt(
          _asStringMap(json['data_logged'])?['count'] ??
              json['data_logged_entries'] ??
              json['entries_count'] ??
              json['data_logged'] ??
              json['logged_entries'],
        ),
        dataLoggedLabel: _firstNonEmptyString(<dynamic>[
              _asStringMap(json['data_logged'])?['label'],
              json['data_logged_label'],
            ]) ??
            '',
        unitSystem: (json['unit_system'] ?? json['unit'])?.toString() ?? '',
      );

  int get daysActiveCurrent {
    final List<String> parts = daysActive.split('/');
    return parts.isNotEmpty ? _toInt(parts.first) : 0;
  }

  int get daysActiveTotal {
    final List<String> parts = daysActive.split('/');
    return parts.length > 1 ? _toInt(parts[1]) : 0;
  }
}

String _resolveDaysActive(dynamic raw, Map<String, dynamic> root) {
  final Map<String, dynamic>? map = _asStringMap(raw);
  if (map != null) {
    final int current = _toInt(
      map['current'] ?? map['completed'] ?? map['value'] ?? map['active_days'],
    );
    final int total = _toInt(
      map['total'] ?? map['max'] ?? map['week_total'] ?? map['target'],
    );
    return '$current/$total';
  }

  final String text = (raw ?? '').toString().trim();
  if (text.isNotEmpty) {
    return text;
  }

  // Support for logs_summary -> activity_days in health-report API response
  final dynamic logsSummary = root['logs_summary'] ?? root['logsSummary'];
  if (logsSummary is Map) {
    final String actDays = (logsSummary['activity_days'] ?? logsSummary['activityDays'] ?? '').toString().trim();
    if (actDays.isNotEmpty) {
      return actDays;
    }
  }

  final int current = _toInt(
    root['days_active_current'] ?? root['active_days'] ?? root['current_days'],
  );
  final int total = _toInt(
    root['days_active_total'] ?? root['total_days'] ?? root['target_days'],
  );
  if (current > 0 || total > 0) {
    return '$current/$total';
  }

  return '0/0';
}

class HealthOverview {
  HealthOverview({
    required this.weight,
    required this.bmi,
    required this.nutrition,
    required this.dailySteps,
    required this.sleepHours,
    required this.hydration,
    required this.stressAndMood,
  });

  final OverviewWeight weight;
  final OverviewBmi bmi;
  final OverviewNutrition nutrition;
  final OverviewDailySteps dailySteps;
  final OverviewSleepHours sleepHours;
  final OverviewHydration hydration;
  final OverviewStressAndMood stressAndMood;

  factory HealthOverview.fromJson(Map<String, dynamic> json) => HealthOverview(
        weight: OverviewWeight.fromJson(
          _asStringMap(json['weight']) ?? const <String, dynamic>{},
        ),
        bmi: OverviewBmi.fromJson(
          _asStringMap(json['bmi']) ?? const <String, dynamic>{},
        ),
        nutrition: OverviewNutrition.fromJson(
          _asStringMap(json['nutrition']) ?? const <String, dynamic>{},
        ),
        dailySteps: OverviewDailySteps.fromJson(
          _asStringMap(json['daily_steps'] ?? json['steps']) ??
              const <String, dynamic>{},
        ),
        sleepHours: OverviewSleepHours.fromJson(
          _asStringMap(json['sleep_hours'] ?? json['sleep']) ??
              const <String, dynamic>{},
        ),
        hydration: OverviewHydration.fromJson(
          _asStringMap(json['hydration']) ?? const <String, dynamic>{},
        ),
        stressAndMood: OverviewStressAndMood.fromJson(
          _asStringMap(json['stress_and_mood']) ?? const <String, dynamic>{},
        ),
      );
}

class OverviewWeight {
  OverviewWeight({
    required this.current,
    required this.status,
    required this.coachTarget,
  });

  final String current;
  final String status;
  final String coachTarget;

  factory OverviewWeight.fromJson(Map<String, dynamic> json) => OverviewWeight(
        current: json['current']?.toString() ?? '',
        status: (json['status'] ?? json['diff'])?.toString() ?? '',
        coachTarget: json['coach_target']?.toString() ?? '',
      );
}

class OverviewBmi {
  OverviewBmi({
    required this.current,
    required this.status,
    required this.idealRange,
  });

  final double current;
  final String status;
  final String idealRange;

  factory OverviewBmi.fromJson(Map<String, dynamic> json) => OverviewBmi(
        current: _toDouble(json['current'] ?? json['score']),
        status: json['status']?.toString() ?? '',
        idealRange: json['ideal_range']?.toString() ?? '',
      );
}

class OverviewNutrition {
  OverviewNutrition({
    required this.lastMealBalance,
    required this.proteinServings,
    required this.status,
    required this.lastMeal,
    required this.avgCalories,
    required this.note,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
  });

  final String lastMealBalance;
  final int proteinServings;
  final String status;
  final String lastMeal;
  final String avgCalories;
  final String note;
  final int totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;

  factory OverviewNutrition.fromJson(Map<String, dynamic> json) =>
      OverviewNutrition(
        lastMealBalance:
            (json['quality'] ?? json['last_meal_balance'])?.toString() ?? '',
        proteinServings: _toInt(json['protein_servings']),
        status: json['status']?.toString() ?? '',
        lastMeal: json['last_meal']?.toString() ?? '',
        avgCalories: json['avg_calories']?.toString() ?? '',
        note: (json['note'] ?? json['status'])?.toString() ?? '',
        totalCalories: _toInt(json['total_calories'] ?? json['calories']),
        totalProtein: _toDouble(json['total_protein'] ?? json['protein']),
        totalCarbs: _toDouble(json['total_carbs'] ?? json['carbs']),
        totalFat: _toDouble(json['total_fat'] ?? json['fat']),
      );
}

class OverviewDailySteps {
  OverviewDailySteps({
    required this.current,
    required this.coachPlan,
  });

  final String current;
  final String coachPlan;

  factory OverviewDailySteps.fromJson(Map<String, dynamic> json) =>
      OverviewDailySteps(
        current: (json['current'] ?? json['avg'])?.toString() ?? '',
        coachPlan: json['coach_plan']?.toString() ?? '',
      );
}

class OverviewSleepHours {
  OverviewSleepHours({
    required this.current,
    required this.coachPlan,
  });

  final String current;
  final String coachPlan;

  factory OverviewSleepHours.fromJson(Map<String, dynamic> json) =>
      OverviewSleepHours(
        current: (json['current'] ?? json['avg'])?.toString() ?? '',
        coachPlan: json['coach_plan']?.toString() ?? '',
      );
}

class OverviewHydration {
  OverviewHydration({
    required this.currentGlasses,
    required this.target,
  });

  final int currentGlasses;
  final String target;

  factory OverviewHydration.fromJson(Map<String, dynamic> json) =>
      OverviewHydration(
        currentGlasses: _toInt(json['current_glasses'] ?? json['current']),
        target: json['target']?.toString() ?? '',
      );
}

class OverviewStressAndMood {
  OverviewStressAndMood({
    required this.latestMood,
    required this.avgStressLevel,
  });

  final String latestMood;
  final int avgStressLevel;

  factory OverviewStressAndMood.fromJson(Map<String, dynamic> json) =>
      OverviewStressAndMood(
        latestMood: json['latest_mood']?.toString() ?? '',
        avgStressLevel: _toInt(json['avg_stress_level']),
      );
}

class DashboardSettings {
  DashboardSettings({
    required this.showGraphs,
    required this.showAi,
  });

  final bool showGraphs;
  final bool showAi;

  factory DashboardSettings.fromJson(Map<String, dynamic> json) =>
      DashboardSettings(
        showGraphs: json['show_graphs'] != false,
        showAi: json['show_ai'] != false,
      );
}

int _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('${value ?? ''}') ?? 0;
}

double _toDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse('${value ?? ''}') ?? 0.0;
}

Map<String, dynamic>? _asStringMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map(
      (dynamic key, dynamic mapValue) => MapEntry(key.toString(), mapValue),
    );
  }
  return null;
}

String? _firstNonEmptyString(List<dynamic> values) {
  for (final dynamic value in values) {
    final String text = (value ?? '').toString().trim();
    if (text.isNotEmpty && text.toLowerCase() != 'null') {
      return text;
    }
  }
  return null;
}
