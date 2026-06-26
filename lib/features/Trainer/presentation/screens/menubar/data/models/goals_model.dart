class GoalsRequestModel {
  const GoalsRequestModel({
    required this.clientId,
    this.targetWeight,
    this.weeklyWorkoutGoal,
    this.dailyStepsGoal,
    this.sleepTarget,
    this.waterTarget,
    this.startDate,
    this.endDate,
    this.supplementRecommendation = const [],
  });

  final int clientId;
  final double? targetWeight;
  final int? weeklyWorkoutGoal;
  final int? dailyStepsGoal;
  final double? sleepTarget;
  final double? waterTarget;
  final String? startDate;
  final String? endDate;
  final List<String> supplementRecommendation;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'user_id': clientId,
      if (targetWeight != null) 'target_weight': targetWeight,
      if (weeklyWorkoutGoal != null)
        'weekly_workout_goal': weeklyWorkoutGoal,
      if (dailyStepsGoal != null) 'daily_step_goal': dailyStepsGoal,
      if (sleepTarget != null) 'sleep_target': sleepTarget,
      if (waterTarget != null) 'water_target': waterTarget,
      if (startDate != null && startDate!.trim().isNotEmpty)
        'start_date': startDate!.trim(),
      if (endDate != null && endDate!.trim().isNotEmpty)
        'end_date': endDate!.trim(),
      'supplement_recommendation': supplementRecommendation,
    };
  }
}

class GoalsResponseModel {
  const GoalsResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  final bool success;
  final String message;
  final dynamic data;

  factory GoalsResponseModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawSuccess = json['success'] ?? json['status'];
    final String message = (json['message'] ?? '').toString().trim();

    bool success;
    if (rawSuccess is bool) {
      success = rawSuccess;
    } else if (rawSuccess is num) {
      success = rawSuccess != 0;
    } else {
      final String normalized = rawSuccess.toString().trim().toLowerCase();
      success = normalized == 'true' ||
          normalized == '1' ||
          normalized == 'success' ||
          normalized == 'ok';
    }

    return GoalsResponseModel(
      success: success,
      message: message.isNotEmpty ? message : 'Goals saved successfully',
      data: GoalsDataModel.fromDynamic(json['data']),
    );
  }
}

class GoalsDataModel {
  const GoalsDataModel({
    required this.userId,
    this.targetWeight,
    this.weeklyWorkoutGoal,
    this.dailyStepGoal,
    this.sleepTarget,
    this.waterTarget,
    this.startDate,
    this.endDate,
    this.supplementRecommendation = const [],
  });

  final int userId;
  final double? targetWeight;
  final int? weeklyWorkoutGoal;
  final int? dailyStepGoal;
  final double? sleepTarget;
  final double? waterTarget;
  final String? startDate;
  final String? endDate;
  final List<String> supplementRecommendation;

  factory GoalsDataModel.fromDynamic(dynamic raw) {
    final Map<String, dynamic> json = _coerceToMap(raw);
    return GoalsDataModel(
      userId: _toInt(json['user_id'] ?? json['client_id']),
      targetWeight: _toDouble(json['target_weight']),
      weeklyWorkoutGoal: _toIntOrNull(json['weekly_workout_goal']),
      dailyStepGoal: _toIntOrNull(
        json['daily_step_goal'] ?? json['daily_steps_goal'],
      ),
      sleepTarget: _toDouble(
        json['sleep_target'] ?? json['sleep_target_hours'],
      ),
      waterTarget: _toDouble(json['water_target']),
      startDate: _toNullableText(json['start_date']),
      endDate: _toNullableText(json['end_date']),
      supplementRecommendation: _toStringList(
        json['supplement_recommendation'],
      ),
    );
  }

  static Map<String, dynamic> _coerceToMap(dynamic value) {
    if (value is List) {
      final Map<String, dynamic>? selected = _selectFromList(value);
      return selected ?? <String, dynamic>{};
    }
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map(
        (dynamic key, dynamic mapValue) => MapEntry(key.toString(), mapValue),
      );
    }
    return <String, dynamic>{};
  }

  static Map<String, dynamic>? _selectFromList(List<dynamic> items) {
    Map<String, dynamic>? firstItem;
    for (final dynamic item in items) {
      final Map<String, dynamic> mapped = _coerceToMap(item);
      if (mapped.isEmpty) {
        continue;
      }
      firstItem ??= mapped;
      final dynamic isActive = mapped['is_active'] ?? mapped['active'];
      if (_isTruthy(isActive)) {
        return mapped;
      }
    }
    return firstItem;
  }

  static bool _isTruthy(dynamic value) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    final String text = (value ?? '').toString().trim().toLowerCase();
    if (text.isEmpty || text == 'null') {
      return false;
    }
    return text == 'true' ||
        text == '1' ||
        text == 'yes' ||
        text == 'active';
  }

  static String? _toNullableText(dynamic value) {
    final String text = (value ?? '').toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') {
      return null;
    }
    return text;
  }

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse((value ?? '').toString().trim()) ?? 0;
  }

  static int? _toIntOrNull(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value.toString().trim());
  }

  static double? _toDouble(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is double) {
      return value;
    }
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value.toString().trim());
  }

  static List<String> _toStringList(dynamic value) {
    if (value is List) {
      return value
          .map((dynamic item) => (item ?? '').toString().trim())
          .where((String s) => s.isNotEmpty)
          .toList();
    }
    return const <String>[];
  }
}
