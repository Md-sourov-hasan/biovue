import 'dart:math';

import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/common/controllers/measurement_system_controller.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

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

class _ProgressChartPoint {
  const _ProgressChartPoint({
    required this.label,
    required this.weight,
    required this.steps,
    required this.sleep,
    required this.nutrition,
  });

  final String label;
  final double weight;
  final double steps;
  final double sleep;
  final NutritionStackData nutrition;
}

class IndividualProgressController extends GetxController {
  IndividualProgressController({this.userId});

  final int? userId;
  final NetworkCaller _networkCaller = NetworkCaller();
  final MeasurementSystemController _measurementController =
      MeasurementSystemController.ensureRegistered();

  static const List<String> rangeOptions = <String>[
    'Weekly',
    'Monthly',
    'Last 3 months',
  ];

  final RxInt selectedTrendTab = 0.obs;
  final RxString selectedRange = rangeOptions.first.obs;

  final RxList<String> labels = <String>[].obs;
  final RxList<double> weightValues = <double>[].obs;
  final RxList<double> stepsValues = <double>[].obs;
  final RxList<double> sleepValues = <double>[].obs;
  final RxList<NutritionStackData> nutritionStacks = <NutritionStackData>[].obs;

  final RxnDouble weightCurrent = RxnDouble();
  final RxnDouble weightTarget = RxnDouble();
  final RxnDouble stepsAvg = RxnDouble();
  final RxnDouble stepsTarget = RxnDouble();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProgress();
  }

  Future<void> fetchProgress({String? range}) async {
    if (isLoading.value) return;
    if (userId == null || userId! <= 0) {
      errorMessage.value = 'Client id not found.';
      return;
    }
    isLoading.value = true;
    errorMessage.value = '';

    final String? token = _authorizationToken;
    if (token == null) {
      isLoading.value = false;
      errorMessage.value = 'Session expired. Please log in again.';
      return;
    }

    final String effectiveRange = range ?? selectedRange.value;

    try {
      final response = await _networkCaller.getRequest(
        ApiEndpoints.individualProgress(userId.toString()),
        token: token,
        queryParams: <String, dynamic>{
          'days': _daysForRange(effectiveRange),
        },
      );
      if (!response.isSuccess) {
        errorMessage.value = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to load progress';
        _applyFallback();
        return;
      }

      final Map<String, dynamic>? payload = _asStringMap(response.responseData);
      final bool success = payload?['success'] == true;
      if (!success) {
        errorMessage.value = 'Failed to load progress';
        _applyFallback();
        return;
      }

      _readHealthOverview(payload?['health_overview']);
      _readCharts(payload?['charts'], effectiveRange);
    } catch (e) {
      errorMessage.value = 'Failed to load progress: $e';
      _applyFallback();
    } finally {
      isLoading.value = false;
    }
  }

  void changeRange(String range) {
    if (selectedRange.value == range) return;
    selectedRange.value = range;
    selectedTrendTab.value = _indexForRange(range);
    fetchProgress(range: range);
  }

  void updateSelectedTrendTab(int index) {
    if (index < 0 || index >= rangeOptions.length) return;
    if (selectedTrendTab.value == index) return;
    selectedTrendTab.value = index;
    selectedRange.value = rangeOptions[index];
    fetchProgress(range: selectedRange.value);
  }

  String get selectedPeriodLabel {
    switch (selectedTrendTab.value) {
      case 1:
        return 'Last 30 Days';
      case 2:
        return 'Last 90 Days';
      case 0:
      default:
        return 'Last 7 Days';
    }
  }

  String get weightProgressValue {
    if (weightValues.isEmpty) return '--';
    final double diff = weightValues.last - weightValues.first;
    return _measurementController.formatMetricWeightDelta(diff);
  }

  bool get hasAnyProgressData {
    bool containsAnyNonZero(List<double> values) =>
        values.any((value) => value != 0);
    return containsAnyNonZero(weightValues) ||
        containsAnyNonZero(stepsValues) ||
        containsAnyNonZero(sleepValues) ||
        nutritionStacks.any((item) => item.total > 0);
  }

  double maxOrFallback(List<double> values, double fallback) {
    if (values.isEmpty) return fallback;
    final double maxValue = values.reduce(max);
    return maxValue <= 0 ? fallback : maxValue;
  }

  double minOrFallback(List<double> values, double fallback) {
    if (values.isEmpty) return fallback;
    final double minValue = values.reduce(min);
    return minValue.isFinite ? minValue : fallback;
  }

  void _readHealthOverview(dynamic raw) {
    final Map<String, dynamic>? overview = _asStringMap(raw);
    final Map<String, dynamic>? weight = _asStringMap(overview?['weight']);
    final Map<String, dynamic>? steps = _asStringMap(overview?['steps']);
    weightCurrent.value = _toDouble(weight?['current']);
    weightTarget.value = _toDouble(weight?['target']);
    stepsAvg.value = _toDouble(steps?['avg']);
    stepsTarget.value = _toDouble(steps?['target']);
  }

  void _readCharts(dynamic rawCharts, String rangeLabel) {
    final List<dynamic> charts = rawCharts is List ? rawCharts : <dynamic>[];
    final List<_ProgressChartPoint> nextPoints = <_ProgressChartPoint>[];

    for (final dynamic item in charts) {
      final Map<String, dynamic>? row = _asStringMap(item);
      final String label = (row?['label'] ?? '').toString();

      final Map<String, dynamic>? nutrition = _asStringMap(row?['nutrition']);
      nextPoints.add(
        _ProgressChartPoint(
          label: label,
          weight: _toDouble(row?['weight']),
          steps: _toDouble(row?['steps']),
          sleep: _toDouble(row?['sleep_hours']),
          nutrition: NutritionStackData(
            protein: _toDouble(nutrition?['protein']),
            carbs: _toDouble(nutrition?['carbs']),
            fats: _toDouble(nutrition?['fats']),
          ),
        ),
      );
    }

    final List<_ProgressChartPoint> normalizedPoints =
        _normalizePointsForRange(nextPoints, rangeLabel);

    if (normalizedPoints.isEmpty) {
      final List<String> fallback = _fallbackLabelsForRange(rangeLabel);
      labels.assignAll(fallback);
      weightValues.assignAll(List<double>.filled(fallback.length, 0));
      stepsValues.assignAll(List<double>.filled(fallback.length, 0));
      sleepValues.assignAll(List<double>.filled(fallback.length, 0));
      nutritionStacks.assignAll(
        List<NutritionStackData>.filled(
          fallback.length,
          const NutritionStackData(protein: 0, carbs: 0, fats: 0),
        ),
      );
      return;
    }

    labels.assignAll(
      normalizedPoints.map((point) => point.label).toList(growable: false),
    );
    weightValues.assignAll(
      normalizedPoints.map((point) => point.weight).toList(growable: false),
    );
    stepsValues.assignAll(
      normalizedPoints.map((point) => point.steps).toList(growable: false),
    );
    sleepValues.assignAll(
      normalizedPoints.map((point) => point.sleep).toList(growable: false),
    );
    nutritionStacks.assignAll(
      normalizedPoints.map((point) => point.nutrition).toList(growable: false),
    );
  }

  void _applyFallback() {
    _readCharts(<dynamic>[], selectedRange.value);
  }

  int _daysForRange(String label) {
    switch (label.toLowerCase()) {
      case 'monthly':
        return 30;
      case 'last 3 months':
        return 90;
      case 'weekly':
      default:
        return 7;
    }
  }

  int _indexForRange(String label) {
    final int index = rangeOptions.indexWhere(
      (item) => item.toLowerCase() == label.toLowerCase(),
    );
    return index < 0 ? 0 : index;
  }

  List<String> _fallbackLabelsForRange(String label) {
    switch (label.toLowerCase()) {
      case 'monthly':
        return const <String>['Week 1', 'Week 2', 'Week 3', 'Week 4'];
      case 'last 3 months':
        return const <String>['Month 1', 'Month 2', 'Month 3', 'Month 4'];
      case 'weekly':
      default:
        return const <String>['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    }
  }

  List<_ProgressChartPoint> _normalizePointsForRange(
    List<_ProgressChartPoint> points,
    String rangeLabel,
  ) {
    if (points.isEmpty) {
      return const <_ProgressChartPoint>[];
    }

    switch (rangeLabel.toLowerCase()) {
      case 'weekly':
        return _normalizeWeeklyPoints(points);
      default:
        return points;
    }
  }

  List<_ProgressChartPoint> _normalizeWeeklyPoints(
    List<_ProgressChartPoint> points,
  ) {
    const List<String> weekLabels = <String>[
      'Sun',
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
    ];

    final Map<int, _ProgressChartPoint> pointsByWeekday =
        <int, _ProgressChartPoint>{};

    for (final _ProgressChartPoint point in points) {
      final int? weekdayIndex = _weekdayIndexFromLabel(point.label);
      if (weekdayIndex == null) {
        return points;
      }
      pointsByWeekday[weekdayIndex] = point;
    }

    return List<_ProgressChartPoint>.generate(weekLabels.length, (index) {
      final _ProgressChartPoint? point = pointsByWeekday[index];
      if (point != null) {
        return _ProgressChartPoint(
          label: weekLabels[index],
          weight: point.weight,
          steps: point.steps,
          sleep: point.sleep,
          nutrition: point.nutrition,
        );
      }
      return _ProgressChartPoint(
        label: weekLabels[index],
        weight: 0,
        steps: 0,
        sleep: 0,
        nutrition: const NutritionStackData(protein: 0, carbs: 0, fats: 0),
      );
    });
  }

  int? _weekdayIndexFromLabel(String rawLabel) {
    final String label = rawLabel.trim();
    if (label.isEmpty) return null;

    const Map<String, int> weekdayMap = <String, int>{
      'sun': 0,
      'sunday': 0,
      'mon': 1,
      'monday': 1,
      'tue': 2,
      'tues': 2,
      'tuesday': 2,
      'wed': 3,
      'wednesday': 3,
      'thu': 4,
      'thur': 4,
      'thurs': 4,
      'thursday': 4,
      'fri': 5,
      'friday': 5,
      'sat': 6,
      'saturday': 6,
    };

    final String normalized = label.toLowerCase();
    if (weekdayMap.containsKey(normalized)) {
      return weekdayMap[normalized];
    }

    final DateTime? parsedDate = _tryParseLabelDate(label);
    if (parsedDate == null) return null;
    return parsedDate.weekday % DateTime.daysPerWeek;
  }

  DateTime? _tryParseLabelDate(String label) {
    final DateTime? directParse = DateTime.tryParse(label);
    if (directParse != null) {
      return directParse;
    }

    const List<String> formats = <String>[
      'yyyy-MM-dd',
      'yyyy/MM/dd',
      'dd-MM-yyyy',
      'dd/MM/yyyy',
      'MM/dd/yyyy',
      'M/d/yyyy',
      'MM/dd/yy',
      'M/d/yy',
      'MMM d, yyyy',
      'MMMM d, yyyy',
      'MMM d',
      'MMMM d',
    ];

    for (final String format in formats) {
      try {
        final DateTime parsed = DateFormat(format).parseStrict(label);
        if (format == 'MMM d' || format == 'MMMM d') {
          final DateTime now = DateTime.now();
          return DateTime(now.year, parsed.month, parsed.day);
        }
        return parsed;
      } catch (_) {
        continue;
      }
    }

    return null;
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
