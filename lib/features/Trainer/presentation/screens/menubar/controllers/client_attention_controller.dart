import 'dart:convert';

import 'package:biovue/core/core.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/view_all_clients_model.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ClientAttentionController extends GetxController {
  static const int _sleepMinLimit = 0;
  static const int _sleepMaxLimit = 12;

  final targetWeight = 0.obs;
  final weeklyWorkout = "".obs;
  final sleepMin = 0.obs;
  final sleepMax = 0.obs;
  final sleepTarget = "".obs;
  final hydrationTarget = 0.0.obs;
  final goals = false.obs;
  final targets = false.obs;
  final graphs = false.obs;
  final aiInsights = false.obs;
  final program = "".obs;
  final focusArea = "".obs;
  final note = "".obs;
  final isLoading = false.obs;
  final isSaving = false.obs;
  final userId = 0.obs;

  static const List<String> _defaultProgramList = <String>[
    "Muscle Gain",
    "Fat Loss",
    "Endurance",
    "Mobility",
    "Recovery",
  ];

  static const List<String> _defaultFocusAreaList = <String>[
    "Low",
    "Medium",
    "High",
    "Elite"
  ];
  List<String> get programList {
    return _mergeCurrentWithDefaults(program.value, _defaultProgramList);
  }

  List<String> get focusAreaList {
    return _mergeCurrentWithDefaults(focusArea.value, _defaultFocusAreaList);
  }

  @override
  void onInit() {
    super.onInit();
    final dynamic argument = Get.arguments;
    if (argument is ClientModel && argument.id > 0) {
      userId.value = argument.id;
    }
    if (userId.value > 0) {
      fetchAdjustProgram();
    }
  }

  void bindClient(ClientModel client) {
    if (client.id <= 0) {
      return;
    }
    if (userId.value == client.id) {
      return;
    }
    userId.value = client.id;
    fetchAdjustProgram();
  }

  // Temporary variables to store current values for POST request
  Map<String, Object> _tempPlayLoad = <String, Object>{};
  Map<String, Object> _previousPlayLoad = <String, Object>{};

  // Get method - builds playLoad with current values
  Map<String, Object> get playLoad => {
        "user_id": userId.value,
        "target_weight": targetWeight.value,
        "weekly_workouts": weeklyWorkout.value,
        "sleep_target_range": sleepTarget.value,
        "hydration_target": hydrationTarget.value,
        "show_program_goals": goals.value,
        "show_personal_targets": targets.value,
        "show_progress_graphs": graphs.value,
        "show_ai_insights": aiInsights.value,
        "programs": program.value,
        "primary_focus_area": focusArea.value,
        "note": note.value,
      };

  int get weeklyWorkoutsValue {
    final RegExpMatch? match = RegExp(r'\d+').firstMatch(weeklyWorkout.value);
    if (match == null) {
      return 0;
    }
    return int.tryParse(match.group(0) ?? '') ?? 0;
  }

  void setWeeklyWorkouts(num value) {
    weeklyWorkout.value = "${value.toInt()} Days";
  }

  void setSleepMin(num value) {
    final int parsed = value.toInt().clamp(_sleepMinLimit, _sleepMaxLimit);
    sleepMin.value = parsed;
    if (sleepMax.value < parsed) {
      sleepMax.value = parsed;
    }
    _updateSleepTargetRange();
  }

  void setSleepMax(num value) {
    final int parsed = value.toInt().clamp(_sleepMinLimit, _sleepMaxLimit);
    sleepMax.value = parsed;
    if (sleepMin.value > parsed) {
      sleepMin.value = parsed;
    }
    _updateSleepTargetRange();
  }

  void _updateSleepTargetRange() {
    sleepTarget.value = "${sleepMin.value}-${sleepMax.value} hours";
  }

  // Initialize previous values (call after GET response)
  void _initializePreviousPlayLoad(Map<String, Object> data) {
    _previousPlayLoad = Map.from(data);
  }

  // Check which fields have changed
  Map<String, Object> _getChangedFields() {
    final changed = <String, Object>{};
    playLoad.forEach((key, value) {
      if (_previousPlayLoad[key] != value) {
        changed[key] = value;
      }
    });
    return changed;
  }

  // Prepare payload for POST - merges changed fields with existing values
  void _preparePlayLoadForPost() {
    // Start with previous values
    _tempPlayLoad = Map.from(_previousPlayLoad);

    // Update only changed fields
    final changed = _getChangedFields();
    _tempPlayLoad.addAll(changed);

    // If nothing existed before, use all current values
    if (_previousPlayLoad.isEmpty) {
      _tempPlayLoad = playLoad;
    }
  }

  String? get _authorizationToken {
    final String? token = StorageService.token;
    if (token == null || token.isEmpty) {
      return null;
    }

    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    if (tokenType.isEmpty) {
      return 'Bearer $token';
    }

    return '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';
  }

  Future<void> fetchAdjustProgram() async {
    if (userId.value <= 0) {
      debugPrint('Adjust program fetch skipped: missing valid user_id.');
      return;
    }
    try {
      isLoading.value = true;
      final Uri uri =
          Uri.parse("${ApiEndpoints.adjustProgram}/${userId.value}");
      debugPrint(
          'Adjust program fetch start: user_id=${userId.value}, url=$uri');

      final response = await http.get(uri, headers: {
        'Authorization': _authorizationToken ?? '',
      });

      debugPrint('Adjust program fetch status: ${response.statusCode}');
      debugPrint('Adjust program fetch body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> decoded =
            jsonDecode(response.body) as Map<String, dynamic>;
        final dynamic rawData = decoded['data'];
        final Map<String, dynamic> payload =
            rawData is Map<String, dynamic> ? rawData : decoded;

        _applyFetchedPayload(payload);
        _initializePreviousPlayLoad(playLoad);
        debugPrint('Adjust program fetch parsed payload: $payload');
      } else {
        debugPrint(
            'Adjust program fetch failed with status ${response.statusCode}.');
      }
    } catch (e) {
      debugPrint('Adjust program fetch error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> saveAdjustProgram() async {
    if (isSaving.value) {
      return false;
    }
    if (userId.value <= 0) {
      debugPrint('Adjust program save skipped: missing valid user_id.');
      return false;
    }

    try {
      isSaving.value = true;

      // Prepare payload with current values
      _preparePlayLoadForPost();
      _tempPlayLoad['user_id'] = userId.value;
      debugPrint('Adjust program save payload: ${jsonEncode(_tempPlayLoad)}');

      final response = await http.post(
        Uri.parse(ApiEndpoints.adjustProgram),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': _authorizationToken ?? '',
        },
        body: jsonEncode(_tempPlayLoad),
      );
      debugPrint('Adjust program save status: ${response.statusCode}');
      debugPrint('Adjust program save body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _initializePreviousPlayLoad(playLoad);
        debugPrint('Adjust program saved successfully. Going back.');
        Get.back();
        return true;
      }
    } catch (e) {
      debugPrint('Adjust program save error: $e');
    } finally {
      isSaving.value = false;
    }
    return false;
  }

  void resetToProgramDefaults() {
    fetchAdjustProgram();
  }

  void _applyFetchedPayload(Map<String, dynamic> payload) {
    targetWeight.value = _toInt(payload["target_weight"], fallback: 0);
    weeklyWorkout.value = (payload["weekly_workouts"] ?? '').toString().trim();
    hydrationTarget.value =
        _toDouble(payload["hydration_target"], fallback: 0.0);
    goals.value = _toBool(payload["show_program_goals"]);
    targets.value = _toBool(payload["show_personal_targets"]);
    graphs.value = _toBool(payload["show_progress_graphs"]);
    aiInsights.value = _toBool(payload["show_ai_insights"]);
    program.value = (payload["programs"] ?? '').toString().trim();
    focusArea.value = (payload["primary_focus_area"] ?? '').toString().trim();
    note.value = (payload["note"] ?? '').toString();

    final String fetchedSleep =
        (payload["sleep_target_range"] ?? '').toString().trim();
    _parseSleepRange(fetchedSleep);
    sleepTarget.value = fetchedSleep.isEmpty
        ? "${sleepMin.value}-${sleepMax.value} hours"
        : fetchedSleep;
  }

  void _parseSleepRange(String value) {
    final RegExpMatch? match = RegExp(r'(\d+)\s*-\s*(\d+)').firstMatch(value);
    if (match != null) {
      final int min = (int.tryParse(match.group(1) ?? '') ?? 0)
          .clamp(_sleepMinLimit, _sleepMaxLimit);
      final int max = (int.tryParse(match.group(2) ?? '') ?? 0)
          .clamp(_sleepMinLimit, _sleepMaxLimit);
      sleepMin.value = min;
      sleepMax.value = max >= min ? max : min;
      return;
    }
    sleepMin.value = 0;
    sleepMax.value = 0;
  }

  int _toInt(dynamic value, {required int fallback}) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse((value ?? '').toString()) ?? fallback;
  }

  double _toDouble(dynamic value, {required double fallback}) {
    if (value is double) {
      return value;
    }
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse((value ?? '').toString()) ?? fallback;
  }

  bool _toBool(dynamic value) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    final String text = (value ?? '').toString().toLowerCase().trim();
    return text == 'true' || text == '1' || text == 'yes';
  }

  List<String> _mergeCurrentWithDefaults(
    String currentValue,
    List<String> defaults,
  ) {
    final String normalizedCurrent = currentValue.trim();
    if (normalizedCurrent.isEmpty) {
      return List<String>.from(defaults);
    }

    final bool existsInDefaults = defaults.any(
        (String item) => item.toLowerCase() == normalizedCurrent.toLowerCase());
    if (existsInDefaults) {
      return List<String>.from(defaults);
    }
    return <String>[normalizedCurrent, ...defaults];
  }
}
