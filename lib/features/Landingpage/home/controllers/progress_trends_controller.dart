import 'dart:math';

import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';

class NutritionStackData {
  final double protein;
  final double carbs;
  final double fats;

  const NutritionStackData({
    required this.protein,
    required this.carbs,
    required this.fats,
  });

  double get total => protein + carbs + fats;
}

class ProgressTrendsController extends GetxController {
  ProgressTrendsController({this.userId});

  final int? userId;
  final NetworkCaller _networkCaller = NetworkCaller();
  static const List<String> fallbackWeekLabels = [
    "M",
    "T",
    "W",
    "T",
    "F",
    "S",
    "S",
  ];

  final RxList<String> activityLabels = <String>[].obs;
  final RxList<String> sleepLabels = <String>[].obs;
  final RxList<String> nutritionLabels = <String>[].obs;

  final RxList<FlSpot> activitySpots = <FlSpot>[].obs;
  final RxList<FlSpot> weightSpots = <FlSpot>[
    const FlSpot(0, 217),
    const FlSpot(1, 214),
    const FlSpot(2, 207),
    const FlSpot(3, 204),
    const FlSpot(4, 212),
    const FlSpot(5, 209),
    const FlSpot(6, 202),
  ].obs;
  final RxList<FlSpot> sleepSpots = <FlSpot>[].obs;
  final RxList<NutritionStackData> nutritionStacks =
      <NutritionStackData>[].obs;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final double activityGoal = 1800;
  final double weightGoal = 204;
  final double sleepGoal = 8;

  @override
  void onInit() {
    super.onInit();
    fetchAll();
  }

  Future<void> fetchAll() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await Future.wait([
        _fetchActivity(),
        _fetchSleep(),
        _fetchNutrition(),
      ]);
    } catch (e) {
      errorMessage.value = 'Failed to load trends: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchActivity() async {
    final String? token = _authorizationToken;
    if (token == null) {
      errorMessage.value = 'Session expired. Please log in again.';
      return;
    }

    final response = await _networkCaller.getRequest(
      ApiEndpoints.activityLog,
      token: token,
      queryParams: userId == null ? null : {'user_id': userId},
    );
    if (!response.isSuccess) {
      errorMessage.value =
          response.errorMessage.isNotEmpty ? response.errorMessage : 'Failed to load activity';
      return;
    }

    final Map<String, dynamic>? payload = _asStringMap(response.responseData);
    final Map<String, dynamic>? data = _asStringMap(payload?['data']);
    final List<dynamic> chartData =
        data?['chart_data'] is List ? data!['chart_data'] as List : <dynamic>[];

    final List<FlSpot> spots = <FlSpot>[];
    final List<String> labels = <String>[];
    for (int i = 0; i < chartData.length; i++) {
      final Map<String, dynamic>? row = _asStringMap(chartData[i]);
      final double steps = _toDouble(row?['steps']);
      spots.add(FlSpot(i.toDouble(), steps));
      labels.add((row?['label'] ?? '').toString());
    }
    if (spots.isEmpty) {
      for (int i = 0; i < fallbackWeekLabels.length; i++) {
        spots.add(FlSpot(i.toDouble(), 0));
        labels.add(fallbackWeekLabels[i]);
      }
    }
    activitySpots.assignAll(spots);
    activityLabels.assignAll(labels);
  }

  Future<void> _fetchSleep() async {
    final String? token = _authorizationToken;
    if (token == null) {
      errorMessage.value = 'Session expired. Please log in again.';
      return;
    }
    final response = await _networkCaller.getRequest(
      ApiEndpoints.sleepLog,
      token: token,
      queryParams: userId == null ? null : {'user_id': userId},
    );
    if (!response.isSuccess) {
      errorMessage.value =
          response.errorMessage.isNotEmpty ? response.errorMessage : 'Failed to load sleep';
      return;
    }

    final Map<String, dynamic>? payload = _asStringMap(response.responseData);
    final List<dynamic> chartData =
        payload?['chart_data'] is List ? payload!['chart_data'] as List : <dynamic>[];

    final List<FlSpot> spots = <FlSpot>[];
    final List<String> labels = <String>[];
    for (int i = 0; i < chartData.length; i++) {
      final Map<String, dynamic>? row = _asStringMap(chartData[i]);
      final double hours = _toDouble(row?['sleep_hours']);
      spots.add(FlSpot(i.toDouble(), hours));
      labels.add((row?['label'] ?? '').toString());
    }
    if (spots.isEmpty) {
      for (int i = 0; i < fallbackWeekLabels.length; i++) {
        spots.add(FlSpot(i.toDouble(), 0));
        labels.add(fallbackWeekLabels[i]);
      }
    }
    sleepSpots.assignAll(spots);
    sleepLabels.assignAll(labels);
  }

  Future<void> _fetchNutrition() async {
    final String? token = _authorizationToken;
    if (token == null) {
      errorMessage.value = 'Session expired. Please log in again.';
      return;
    }
    final response = await _networkCaller.getRequest(
      ApiEndpoints.nutritionLog,
      token: token,
      queryParams: userId == null ? null : {'user_id': userId},
    );
    if (!response.isSuccess) {
      errorMessage.value =
          response.errorMessage.isNotEmpty ? response.errorMessage : 'Failed to load nutrition';
      return;
    }

    final Map<String, dynamic>? payload = _asStringMap(response.responseData);
    final Map<String, dynamic>? data = _asStringMap(payload?['data']);
    final List<dynamic> chartData =
        data?['chart_data'] is List ? data!['chart_data'] as List : <dynamic>[];

    final List<NutritionStackData> stacks = <NutritionStackData>[];
    final List<String> labels = <String>[];
    for (final dynamic item in chartData) {
      final Map<String, dynamic>? row = _asStringMap(item);
      stacks.add(
        NutritionStackData(
          protein: _toDouble(row?['protein']),
          carbs: _toDouble(row?['carbs']),
          fats: _toDouble(row?['fats']),
        ),
      );
      labels.add((row?['label'] ?? '').toString());
    }
    if (stacks.isEmpty) {
      for (int i = 0; i < fallbackWeekLabels.length; i++) {
        stacks.add(
          const NutritionStackData(protein: 0, carbs: 0, fats: 0),
        );
        labels.add(fallbackWeekLabels[i]);
      }
    }
    nutritionStacks.assignAll(stacks);
    nutritionLabels.assignAll(labels);
  }

  double maxOrFallback(List<FlSpot> spots, double fallback) {
    if (spots.isEmpty) return fallback;
    final double maxValue =
        spots.map((spot) => spot.y).reduce(max);
    return maxValue <= 0 ? fallback : maxValue;
  }

  Map<String, dynamic>? _asStringMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    return null;
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  String? get _authorizationToken {
    final String? token = StorageService.token;
    if (token == null || token.isEmpty) return null;
    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    if (tokenType.isEmpty) return 'Bearer $token';
    return '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';
  }
}
