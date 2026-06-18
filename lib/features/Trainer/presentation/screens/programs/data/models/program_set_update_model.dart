class ProgramSetUpdateRequestModel {
  const ProgramSetUpdateRequestModel({
    required this.name,
    required this.duration,
    required this.primaryGoal,
    required this.targetIntensity,
    required this.weeklyTargets,
    required this.habitFocusAreas,
    required this.programFocus,
    required this.focusAreas,
    required this.habitFocus,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.supplementRecommendation,
    required this.supplement,
    required this.notes,
    this.description,
    this.visibilitySettings = const <String, bool>{},
  });

  final String name;
  final int duration;
  final String primaryGoal;
  final String targetIntensity;
  final List<String> weeklyTargets;
  final List<String> habitFocusAreas;
  final List<String> programFocus;
  final List<String> focusAreas;
  final List<String> habitFocus;
  final int? calories;
  final int? protein;
  final int? carbs;
  final int? fat;
  final List<String> supplementRecommendation;
  final List<String> supplement;
  final String notes;
  final String? description;
  final Map<String, bool> visibilitySettings;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = <String, dynamic>{
      'name': name,
      'duration': duration,
      'primary_goal': primaryGoal,
      'target_intensity': targetIntensity,
      'weekly_targets': weeklyTargets,
      'habit_focus_areas': habitFocusAreas,
      'program_focus': programFocus,
      'focus_areas': focusAreas,
      'habit_focus': habitFocus,
      'supplement_recommendation': supplementRecommendation,
      'supplement': supplement,
      'notes': notes,
      ...visibilitySettings,
    };

    if (description != null) {
      json['description'] = description;
    }
    if (calories != null) {
      json['calories'] = calories;
    }
    if (protein != null) {
      json['protein'] = protein;
    }
    if (carbs != null) {
      json['carbs'] = carbs;
    }
    if (fat != null) {
      json['fat'] = fat;
    }

    return json;
  }
}

class ProgramSetUpdateResponseModel {
  const ProgramSetUpdateResponseModel({
    required this.status,
    required this.message,
    this.programId,
  });

  final bool status;
  final String message;
  final int? programId;

  factory ProgramSetUpdateResponseModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? nestedData = _asStringKeyedMap(json['data']) ??
        _asStringKeyedMap(json['program']) ??
        _asStringKeyedMap(json['program_set']);

    return ProgramSetUpdateResponseModel(
      status: _toBool(json['status'] ?? json['success']),
      message: (json['message'] ?? '').toString().trim(),
      programId: _pickFirstInt(
        nestedData ?? json,
        <String>['id', 'program_set_id', 'program_id'],
      ),
    );
  }
}

Map<String, dynamic>? _asStringKeyedMap(dynamic value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map(
      (dynamic key, dynamic mapValue) => MapEntry(key.toString(), mapValue),
    );
  }
  return null;
}

int? _pickFirstInt(Map<String, dynamic> json, List<String> keys) {
  for (final String key in keys) {
    final dynamic value = json[key];
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      final int? parsed = int.tryParse(value.trim());
      if (parsed != null) {
        return parsed;
      }
    }
  }

  return null;
}

bool _toBool(dynamic value) {
  if (value is bool) {
    return value;
  }
  if (value is num) {
    return value != 0;
  }

  final String normalized = (value ?? '').toString().trim().toLowerCase();
  return normalized == 'true' ||
      normalized == '1' ||
      normalized == 'success' ||
      normalized == 'ok';
}
