import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:flutter/foundation.dart';

class HabitDetailsApiService {
  HabitDetailsApiService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<Map<String, dynamic>> _getJson(
    String url, {
    Map<String, dynamic>? queryParams,
    bool includeToken = true,
  }) async {
    final token = StorageService.token;
    if (includeToken && token == null) {
      throw Exception('Authentication token not found. Please login again.');
    }

    final response = await _networkCaller.getRequest(
      url,
      token: includeToken && token != null ? 'Bearer $token' : null,
      queryParams: queryParams,
    );

    if (!response.isSuccess) {
      throw Exception(
        response.errorMessage.isEmpty
            ? 'Failed to fetch habit details'
            : response.errorMessage,
      );
    }

    if (response.responseData is! Map<String, dynamic>) {
      throw Exception('Invalid response format');
    }

    return response.responseData as Map<String, dynamic>;
  }

  Future<AiHabitSuggestionResponse> getAiHabitSuggestions(String userId) async {
    final url = ApiEndpoints.viewLogAiSuggest(userId);
    debugPrint('[HabitDetailsApiService] AI habits URL: $url');
    debugPrint('[HabitDetailsApiService] AI habits userId: $userId');
    final json = await _getJson(
      url,
      includeToken: false,
    );
    return AiHabitSuggestionResponse.fromJson(json);
  }

  Future<SleepReportResponse> getSleepReport(int days) async {
    final json = await _getJson(
      ApiEndpoints.sleepReport,
      queryParams: {'days': days.toString()},
    );
    return SleepReportResponse.fromJson(json);
  }

  Future<ActivityReportResponse> getActivityReport(int days) async {
    final json = await _getJson(
      ApiEndpoints.activityReport,
      queryParams: {'days': days.toString()},
    );
    return ActivityReportResponse.fromJson(json);
  }

  Future<HydrationReportResponse> getHydrationReport(int days) async {
    final json = await _getJson(
      ApiEndpoints.hydrationReport,
      queryParams: {'days': days.toString()},
    );
    return HydrationReportResponse.fromJson(json);
  }

  Future<NutritionReportResponse> getNutritionReport(int days) async {
    final json = await _getJson(
      ApiEndpoints.nutritionReport,
      queryParams: {'days': days.toString()},
    );
    return NutritionReportResponse.fromJson(json);
  }

  Future<UserGoalsResponse?> getGoals() async {
    final json = await _getJson(ApiEndpoints.goals);
    return UserGoalsResponse.fromJson(json);
  }

  Future<AiNutritionSuggestedTargetResponse> getAiNutritionSuggestedTarget(
    String userId,
  ) async {
    final json = await _getJson(
      ApiEndpoints.aiSuggestNutritionTarget(userId),
    );
    return AiNutritionSuggestedTargetResponse.fromJson(json);
  }

  Future<StressReportResponse> getStressReport(int days) async {
    final json = await _getJson(
      ApiEndpoints.stressReport,
      queryParams: {'days': days.toString()},
    );
    return StressReportResponse.fromJson(json);
  }
}

class AiHabitSuggestionResponse {
  const AiHabitSuggestionResponse({
    required this.focusOnTrends,
    required this.habits,
  });

  final String focusOnTrends;
  final Map<String, AiHabitSuggestionItem> habits;

  factory AiHabitSuggestionResponse.fromJson(Map<String, dynamic> json) {
    final habitsJson = json['habits'];
    return AiHabitSuggestionResponse(
      focusOnTrends: (json['focus_on_trends'] ?? '').toString(),
      habits: habitsJson is Map
          ? habitsJson.map(
              (key, value) => MapEntry(
                key.toString(),
                AiHabitSuggestionItem.fromJson(
                  value is Map<String, dynamic>
                      ? value
                      : Map<String, dynamic>.from(value as Map),
                ),
              ),
            )
          : const <String, AiHabitSuggestionItem>{},
    );
  }
}

class AiHabitSuggestionItem {
  const AiHabitSuggestionItem({
    required this.status,
    required this.whyThisMatters,
    required this.biovueInsights,
  });

  final String status;
  final String whyThisMatters;
  final String biovueInsights;

  factory AiHabitSuggestionItem.fromJson(Map<String, dynamic> json) {
    return AiHabitSuggestionItem(
      status: (json['status'] ?? '').toString(),
      whyThisMatters: (json['why_this_matters'] ?? '').toString(),
      biovueInsights: (json['biovue_insights'] ?? '').toString(),
    );
  }
}

class SleepReportResponse {
  const SleepReportResponse({
    required this.period,
    required this.averageSleep,
    required this.sleepTarget,
    required this.consistency,
    required this.totalLogged,
    required this.progressPoints,
    required this.professionNotes,
    required this.labels,
  });

  final String period;
  final String averageSleep;
  final String sleepTarget;
  final String consistency;
  final String totalLogged;
  final List<double> progressPoints;
  final List<HabitProfessionNoteResponse> professionNotes;
  final List<String> labels;

  factory SleepReportResponse.fromJson(Map<String, dynamic> json) {
    final stats = json['statistics'] as Map<String, dynamic>? ?? {};
    final chartData = json['chart_data'] as List? ?? const [];
    return SleepReportResponse(
      period: (json['period'] ?? '').toString(),
      averageSleep: (stats['average_sleep'] ?? '').toString(),
      sleepTarget: (stats['sleep_target'] ?? '').toString(),
      consistency: (stats['consistency'] ?? '').toString(),
      totalLogged: (stats['total_logged'] ?? '').toString(),
      progressPoints: chartData
          .map(
              (item) => ((item as Map)['sleep_hours'] as num?)?.toDouble() ?? 0)
          .toList(),
      professionNotes: _parseProfessionNotes(json['profession_notes'] as List?),
      labels: chartData
          .map((item) => ((item as Map)['label'] ?? '').toString())
          .toList(),
    );
  }
}

class ActivityReportResponse {
  const ActivityReportResponse({
    required this.period,
    required this.averageSteps,
    required this.stepsTarget,
    required this.consistency,
    required this.bestStreak,
    required this.currentTrend,
    required this.progressPoints,
    required this.professionNotes,
    required this.labels,
  });

  final String period;
  final String averageSteps;
  final String stepsTarget;
  final String consistency;
  final String bestStreak;
  final String currentTrend;
  final List<double> progressPoints;
  final List<HabitProfessionNoteResponse> professionNotes;
  final List<String> labels;

  factory ActivityReportResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final stats = data['statistics'] as Map<String, dynamic>? ?? {};
    final chartData = data['chart_data'] as List? ?? const [];
    return ActivityReportResponse(
      period: (data['period'] ?? '').toString(),
      averageSteps: (stats['average_steps'] ?? '').toString(),
      stepsTarget: (stats['steps_target'] ?? '').toString(),
      consistency: (stats['consistency'] ?? '').toString(),
      bestStreak: (stats['best_streak'] ?? '').toString(),
      currentTrend: (stats['current_trend'] ?? '').toString(),
      progressPoints: chartData
          .map((item) => ((item as Map)['steps'] as num?)?.toDouble() ?? 0)
          .toList(),
      professionNotes: _parseProfessionNotes(data['profession_notes'] as List?),
      labels: chartData
          .map((item) => ((item as Map)['label'] ?? '').toString())
          .toList(),
    );
  }
}

class HydrationReportResponse {
  const HydrationReportResponse({
    required this.period,
    required this.averageWater,
    required this.waterTarget,
    required this.bestStreak,
    required this.consistency,
    required this.currentTrend,
    required this.progressPoints,
    required this.professionNotes,
    required this.labels,
  });

  final String period;
  final String averageWater;
  final String waterTarget;
  final String bestStreak;
  final String consistency;
  final String currentTrend;
  final List<double> progressPoints;
  final List<HabitProfessionNoteResponse> professionNotes;
  final List<String> labels;

  factory HydrationReportResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final stats = data['statistics'] as Map<String, dynamic>? ?? {};
    final chartData = data['chart_data'] as List? ?? const [];
    return HydrationReportResponse(
      period: (data['period'] ?? '').toString(),
      averageWater: (stats['average_water'] ?? '').toString(),
      waterTarget: (stats['water_target'] ?? '').toString(),
      bestStreak: (stats['best_streak'] ?? '').toString(),
      consistency: (stats['consistency'] ?? '').toString(),
      currentTrend: (stats['current_trend'] ?? '').toString(),
      progressPoints: chartData
          .map((item) => ((item as Map)['glasses'] as num?)?.toDouble() ?? 0)
          .toList(),
      professionNotes: _parseProfessionNotes(data['profession_notes'] as List?),
      labels: chartData
          .map((item) => ((item as Map)['label'] ?? '').toString())
          .toList(),
    );
  }
}

class NutritionReportResponse {
  const NutritionReportResponse({
    required this.period,
    required this.average,
    required this.consistency,
    required this.bestStreak,
    required this.currentTrend,
    required this.proteinPercentages,
    required this.carbsPercentages,
    required this.fatsPercentages,
    required this.bioInsight,
    required this.labels,
  });

  final String period;
  final String average;
  final String consistency;
  final String bestStreak;
  final String currentTrend;
  final List<double> proteinPercentages;
  final List<double> carbsPercentages;
  final List<double> fatsPercentages;
  final String bioInsight;
  final List<String> labels;

  factory NutritionReportResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final stats = data['statistics'] as Map<String, dynamic>? ?? {};
    final chartData = data['chart_data'] as List? ?? const [];
    return NutritionReportResponse(
      period: '',
      average: (stats['average'] ?? '').toString(),
      consistency: (stats['consistency'] ?? '').toString(),
      bestStreak: (stats['best_streak'] ?? '').toString(),
      currentTrend: (stats['current_trend'] ?? '').toString(),
      proteinPercentages: chartData
          .map((item) => ((item as Map)['protein'] as num?)?.toDouble() ?? 0)
          .toList(),
      carbsPercentages: chartData
          .map((item) => ((item as Map)['carbs'] as num?)?.toDouble() ?? 0)
          .toList(),
      fatsPercentages: chartData
          .map((item) => ((item as Map)['fats'] as num?)?.toDouble() ?? 0)
          .toList(),
      bioInsight: (data['bio_insight'] ?? '').toString(),
      labels: chartData
          .map((item) => ((item as Map)['label'] ?? '').toString())
          .toList(),
    );
  }
}

class AiNutritionSuggestedTargetResponse {
  const AiNutritionSuggestedTargetResponse({
    required this.caloriesValue,
    required this.caloriesUnit,
    required this.proteinValue,
    required this.proteinUnit,
    required this.carbsValue,
    required this.carbsUnit,
    required this.fatValue,
    required this.fatUnit,
  });

  final String caloriesValue;
  final String caloriesUnit;
  final String proteinValue;
  final String proteinUnit;
  final String carbsValue;
  final String carbsUnit;
  final String fatValue;
  final String fatUnit;

  String get targetValue => [caloriesValue, caloriesUnit]
      .where((item) => item.trim().isNotEmpty)
      .join(' ')
      .trim();

  String get targetNote {
    final parts = <String>[
      _macroLabel('P', proteinValue, proteinUnit),
      _macroLabel('C', carbsValue, carbsUnit),
      _macroLabel('F', fatValue, fatUnit),
    ].where((item) => item.isNotEmpty).toList(growable: false);

    return parts.join(' | ');
  }

  factory AiNutritionSuggestedTargetResponse.fromJson(
      Map<String, dynamic> json) {
    final targetNutrition =
        json['target_nutrition'] as Map<String, dynamic>? ?? {};
    final calories = targetNutrition['calories'] as Map<String, dynamic>? ?? {};
    final macros = targetNutrition['macros'] as Map<String, dynamic>? ?? {};
    final protein = macros['protein'] as Map<String, dynamic>? ?? {};
    final carbs = macros['carbs'] as Map<String, dynamic>? ?? {};
    final fat = macros['fat'] as Map<String, dynamic>? ?? {};

    return AiNutritionSuggestedTargetResponse(
      caloriesValue: (calories['value'] ?? '').toString(),
      caloriesUnit: (calories['unit'] ?? '').toString(),
      proteinValue: (protein['value'] ?? '').toString(),
      proteinUnit: (protein['unit'] ?? '').toString(),
      carbsValue: (carbs['value'] ?? '').toString(),
      carbsUnit: (carbs['unit'] ?? '').toString(),
      fatValue: (fat['value'] ?? '').toString(),
      fatUnit: (fat['unit'] ?? '').toString(),
    );
  }
}

class UserGoalsResponse {
  const UserGoalsResponse({
    required this.goal,
  });

  final UserGoalItem? goal;

  factory UserGoalsResponse.fromJson(Map<String, dynamic> json) {
    final dynamic rawData = json['data'];
    if (rawData is! List || rawData.isEmpty) {
      return const UserGoalsResponse(goal: null);
    }

    final List<UserGoalItem> goals = rawData
        .whereType<Map>()
        .map(
          (Map item) => UserGoalItem.fromJson(
            item is Map<String, dynamic>
                ? item
                : Map<String, dynamic>.from(item),
          ),
        )
        .toList(growable: false);

    goals.sort((a, b) {
      if (a.isActive != b.isActive) {
        return a.isActive ? -1 : 1;
      }
      final DateTime aDate = a.updatedAt ?? a.createdAt ?? DateTime(1970);
      final DateTime bDate = b.updatedAt ?? b.createdAt ?? DateTime(1970);
      return bDate.compareTo(aDate);
    });

    return UserGoalsResponse(goal: goals.isEmpty ? null : goals.first);
  }
}

class UserGoalItem {
  const UserGoalItem({
    required this.targetWeight,
    required this.weeklyWorkoutGoal,
    required this.dailyStepGoal,
    required this.sleepTarget,
    required this.waterTarget,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  final String targetWeight;
  final int? weeklyWorkoutGoal;
  final int? dailyStepGoal;
  final String sleepTarget;
  final int? waterTarget;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory UserGoalItem.fromJson(Map<String, dynamic> json) {
    return UserGoalItem(
      targetWeight: (json['target_weight'] ?? '').toString(),
      weeklyWorkoutGoal: _toIntValue(json['weekly_workout_goal']),
      dailyStepGoal: _toIntValue(json['daily_step_goal']),
      sleepTarget: (json['sleep_target'] ?? '').toString(),
      waterTarget: _toIntValue(json['water_target']),
      isActive: _toBoolValue(json['is_active']),
      createdAt: _toDateValue(json['created_at']),
      updatedAt: _toDateValue(json['updated_at']),
    );
  }
}

class StressReportResponse {
  const StressReportResponse({
    required this.period,
    required this.average,
    required this.consistency,
    required this.bestStreak,
    required this.currentTrend,
    required this.progressPoints,
    required this.labels,
    this.professionNotes = const [],
  });

  final String period;
  final String average;
  final String consistency;
  final String bestStreak;
  final String currentTrend;
  final List<double> progressPoints;
  final List<String> labels;
  final List<HabitProfessionNoteResponse> professionNotes;

  factory StressReportResponse.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] as Map<String, dynamic>? ?? {};
    final chartData = json['chart_data'] as List? ?? const [];
    return StressReportResponse(
      period: (json['period'] ?? '').toString(),
      average: (stats['average'] ?? '').toString(),
      consistency: (stats['consistency'] ?? '').toString(),
      bestStreak: (stats['best_streak'] ?? '').toString(),
      currentTrend: (stats['current_trend'] ?? '').toString(),
      progressPoints: chartData
          .map(
            (item) => ((item as Map)['stress_level'] as num?)?.toDouble() ?? 0,
          )
          .toList(),
      labels: chartData
          .map((item) => ((item as Map)['day'] ?? '').toString())
          .toList(),
      professionNotes: _parseProfessionNotes(json['profession_notes'] as List?),
    );
  }
}

class HabitProfessionNoteResponse {
  const HabitProfessionNoteResponse({
    required this.note,
    this.providerName = '',
    this.createdAt = '',
  });

  final String note;
  final String providerName;
  final String createdAt;

  factory HabitProfessionNoteResponse.fromJson(Map<String, dynamic> json) {
    return HabitProfessionNoteResponse(
      note: (json['note'] ?? '').toString(),
      providerName: (json['provider_name'] ?? '').toString(),
      createdAt: (json['created_at'] ?? '').toString(),
    );
  }
}

List<HabitProfessionNoteResponse> _parseProfessionNotes(List? rawNotes) {
  if (rawNotes == null) {
    return const <HabitProfessionNoteResponse>[];
  }

  return rawNotes
      .whereType<Map>()
      .map(
        (item) => HabitProfessionNoteResponse.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
      .toList(growable: false);
}

String _macroLabel(String prefix, String value, String unit) {
  if (value.trim().isEmpty) {
    return '';
  }

  final normalizedUnit = unit.trim();
  return normalizedUnit.isEmpty
      ? '$prefix $value'
      : '$prefix $value$normalizedUnit';
}

int? _toIntValue(dynamic value) {
  if (value == null) {
    return null;
  }
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(value.toString());
}

bool _toBoolValue(dynamic value) {
  if (value == null) {
    return false;
  }
  if (value is bool) {
    return value;
  }
  if (value is num) {
    return value == 1;
  }
  final String normalized = value.toString().trim().toLowerCase();
  return normalized == '1' || normalized == 'true' || normalized == 'active';
}

DateTime? _toDateValue(dynamic value) {
  final String raw = (value ?? '').toString().trim();
  if (raw.isEmpty || raw.toLowerCase() == 'null') {
    return null;
  }
  return DateTime.tryParse(raw);
}
