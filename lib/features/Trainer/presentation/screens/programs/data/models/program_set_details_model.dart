class ProgramSetDetailsResponseModel {
  const ProgramSetDetailsResponseModel({
    required this.success,
    required this.message,
    this.item,
  });

  final bool success;
  final String message;
  final ProgramSetDetailsModel? item;

  factory ProgramSetDetailsResponseModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? itemMap = _extractItemMap(json);

    return ProgramSetDetailsResponseModel(
      success: _parseSuccess(json['status'] ?? json['success']),
      message: (json['message'] ?? json['detail'] ?? '').toString().trim(),
      item: itemMap == null ? null : ProgramSetDetailsModel.fromJson(itemMap),
    );
  }

  static Map<String, dynamic>? _extractItemMap(Map<String, dynamic> json) {
    final dynamic rawData =
        json['data'] ?? json['item'] ?? json['program_set'] ?? json['program'];

    final Map<String, dynamic>? rawMap = _asStringKeyedMap(rawData);
    if (rawMap != null) {
      final Map<String, dynamic>? nestedMap = _asStringKeyedMap(
        rawMap['item'] ??
            rawMap['program_set'] ??
            rawMap['program'] ??
            rawMap['data'],
      );

      if (nestedMap != null && _looksLikeProgramMap(nestedMap)) {
        return nestedMap;
      }

      if (_looksLikeProgramMap(rawMap)) {
        return rawMap;
      }
    }

    if (rawData is List) {
      for (final dynamic entry in rawData) {
        final Map<String, dynamic>? entryMap = _asStringKeyedMap(entry);
        if (entryMap != null && _looksLikeProgramMap(entryMap)) {
          return entryMap;
        }
      }
    }

    if (_looksLikeProgramMap(json)) {
      return json;
    }

    return null;
  }

  static bool _looksLikeProgramMap(Map<String, dynamic> json) {
    return json.containsKey('id') ||
        json.containsKey('name') ||
        json.containsKey('program_name') ||
        json.containsKey('primary_goal') ||
        json.containsKey('target_intensity') ||
        json.containsKey('duration');
  }

  static bool _parseSuccess(dynamic value) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }

    final String normalized = (value ?? '').toString().trim().toLowerCase();
    if (normalized.isEmpty) {
      return true;
    }

    return normalized == 'true' ||
        normalized == '1' ||
        normalized == 'success' ||
        normalized == 'ok';
  }
}

class ProgramAssignedClientModel {
  const ProgramAssignedClientModel({
    required this.id,
    required this.name,
    required this.status,
  });

  final int id;
  final String name;
  final String status;

  factory ProgramAssignedClientModel.fromJson(Map<String, dynamic> json) {
    return ProgramAssignedClientModel(
      id: _pickFirstInt(
        json,
        <String>['id', 'user_id', 'client_id'],
        fallback: 0,
      ),
      name: _pickFirstString(
        json,
        <String>['name', 'client_name', 'full_name', 'username'],
        fallback: '',
      ),
      status: _normalizeLabel(
        _pickFirstString(
          json,
          <String>['status', 'client_status', 'progress_status'],
          fallback: '',
        ),
      ),
    );
  }

  factory ProgramAssignedClientModel.fromDynamic(dynamic value) {
    final Map<String, dynamic>? json = _asStringKeyedMap(value);
    if (json != null) {
      return ProgramAssignedClientModel.fromJson(json);
    }

    final String text = _extractTextValue(value);
    return ProgramAssignedClientModel(
      id: 0,
      name: text,
      status: '',
    );
  }
}

class ProgramCustomMetricModel {
  const ProgramCustomMetricModel({
    required this.title,
    required this.subtitle,
    required this.value,
  });

  final String title;
  final String subtitle;
  final String value;

  factory ProgramCustomMetricModel.fromJson(Map<String, dynamic> json) {
    return ProgramCustomMetricModel(
      title: _pickFirstString(
        json,
        <String>['title', 'name', 'metric_name', 'label'],
        fallback: '',
      ),
      subtitle: _pickFirstString(
        json,
        <String>['subtitle', 'description', 'frequency', 'category'],
        fallback: '',
      ),
      value: _pickFirstString(
        json,
        <String>['value', 'target', 'metric_value', 'goal'],
        fallback: '',
      ),
    );
  }

  factory ProgramCustomMetricModel.fromDynamic(dynamic value) {
    final Map<String, dynamic>? json = _asStringKeyedMap(value);
    if (json != null) {
      return ProgramCustomMetricModel.fromJson(json);
    }

    final String text = _extractTextValue(value);
    return ProgramCustomMetricModel(
      title: text,
      subtitle: '',
      value: '',
    );
  }
}

class ProgramSetDetailsModel {
  const ProgramSetDetailsModel({
    required this.id,
    required this.name,
    required this.status,
    required this.duration,
    required this.primaryGoal,
    required this.targetIntensity,
    required this.description,
    required this.notes,
    required this.weeklyTargets,
    required this.habitFocusAreas,
    required this.programFocus,
    required this.focusAreas,
    required this.habitFocus,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.supplementRecommendations,
    required this.supplements,
    required this.assignedClients,
    required this.customMetrics,
    required this.clientsCount,
    required this.visibilitySettings,
  });

  final int id;
  final String name;
  final String status;
  final int duration;
  final String primaryGoal;
  final String targetIntensity;
  final String description;
  final String notes;
  final List<String> weeklyTargets;
  final List<String> habitFocusAreas;
  final List<String> programFocus;
  final List<String> focusAreas;
  final List<String> habitFocus;
  final num? calories;
  final num? protein;
  final num? carbs;
  final num? fat;
  final List<String> supplementRecommendations;
  final List<String> supplements;
  final List<ProgramAssignedClientModel> assignedClients;
  final List<ProgramCustomMetricModel> customMetrics;
  final int clientsCount;
  final Map<String, bool> visibilitySettings;

  factory ProgramSetDetailsModel.fromJson(Map<String, dynamic> json) {
    final List<ProgramAssignedClientModel> assignedClients =
        _pickAssignedClients(json);

    return ProgramSetDetailsModel(
      id: _pickFirstInt(
        json,
        <String>['id', 'program_set_id', 'program_id'],
        fallback: 0,
      ),
      name: _pickFirstString(
        json,
        <String>['name', 'title', 'program_name'],
        fallback: '',
      ),
      status: _normalizeLabel(
        _pickFirstString(
          json,
          <String>['status', 'program_status', 'current_status'],
          fallback: '',
        ),
      ),
      duration: _pickFirstInt(
        json,
        <String>['duration', 'program_duration', 'length'],
        fallback: 0,
      ),
      primaryGoal: _normalizeLabel(
        _pickFirstString(
          json,
          <String>['primary_goal', 'goal', 'focus_area'],
          fallback: '',
        ),
      ),
      targetIntensity: _normalizeLabel(
        _pickFirstString(
          json,
          <String>['target_intensity', 'intensity', 'level'],
          fallback: '',
        ),
      ),
      description: _pickFirstString(
        json,
        <String>['description', 'summary', 'overview'],
        fallback: '',
      ),
      notes: _pickFirstString(
        json,
        <String>['notes', 'coach_notes'],
        fallback: '',
      ),
      weeklyTargets: _pickStringList(
        json['weekly_targets'] ??
            json['weeklyTargets'] ??
            json['weekly_target'],
      ),
      habitFocusAreas: _pickStringList(
        json['habit_focus_areas'] ??
            json['habitFocusAreas'] ??
            json['habit_focus_area'],
      ),
      programFocus: _pickStringList(
        json['program_focus'] ?? json['programFocus'],
      ),
      focusAreas: _pickStringList(
        json['focus_areas'] ?? json['focusAreas'],
      ),
      habitFocus: _pickStringList(
        json['habit_focus'] ?? json['habitFocus'],
      ),
      calories: _pickFirstNum(
        json,
        <String>['calories', 'calorie_target'],
      ),
      protein: _pickFirstNum(
        json,
        <String>['protein', 'protein_target'],
      ),
      carbs: _pickFirstNum(
        json,
        <String>['carbs', 'carbohydrates', 'carb_target'],
      ),
      fat: _pickFirstNum(
        json,
        <String>['fat', 'fat_target'],
      ),
      supplementRecommendations: _pickStringList(
        json['supplement_recommendation'] ??
            json['supplement_recommendations'],
      ),
      supplements: _pickStringList(
        json['supplement'] ?? json['supplements'],
      ),
      assignedClients: assignedClients,
      customMetrics: _pickCustomMetrics(json),
      clientsCount: _pickFirstInt(
        json,
        <String>['clients_count', 'client_count', 'total_clients'],
        fallback: assignedClients.length,
      ),
      visibilitySettings: _pickVisibilitySettings(json),
    );
  }

  bool get hasNutritionTargets {
    return calories != null || protein != null || carbs != null || fat != null;
  }

  bool get hasProgramStructure {
    return primaryGoal.isNotEmpty ||
        duration > 0 ||
        weeklyTargets.isNotEmpty ||
        targetIntensity.isNotEmpty;
  }

  String get overviewText {
    if (description.isNotEmpty) {
      return description;
    }
    if (notes.isNotEmpty) {
      return notes;
    }
    return '';
  }

  String get durationLabel {
    if (duration <= 0) {
      return '';
    }
    if (duration % 7 == 0) {
      final int weeks = duration ~/ 7;
      return weeks == 1 ? '1 Week' : '$weeks Weeks';
    }
    return duration == 1 ? '1 Day' : '$duration Days';
  }

  String get weeklyTargetLabel {
    return weeklyTargets.isEmpty ? '' : weeklyTargets.join(', ');
  }

  List<String> get focusItems {
    return _uniqueStrings(
      <String>[
        ...focusAreas,
        ...programFocus,
        ...habitFocusAreas,
        ...habitFocus,
      ],
    );
  }

  List<String> get supplementItems {
    return _uniqueStrings(
      <String>[
        ...supplementRecommendations,
        ...supplements,
      ],
    );
  }

  String get assignedClientNote {
    final bool showProgramGoals =
        visibilitySettings['show_program_goals'] ?? false;
    if (!showProgramGoals) {
      return '';
    }
    return 'Clients can view program goals and targets but cannot edit them.';
  }
}

Map<String, dynamic>? _asStringKeyedMap(dynamic value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map(
      (dynamic key, dynamic item) => MapEntry(key.toString(), item),
    );
  }
  return null;
}

String _pickFirstString(
  Map<String, dynamic> json,
  List<String> keys, {
  required String fallback,
}) {
  for (final String key in keys) {
    final String text = _extractTextValue(json[key]);
    if (text.isNotEmpty) {
      return text;
    }
  }

  return fallback;
}

int _pickFirstInt(
  Map<String, dynamic> json,
  List<String> keys, {
  required int fallback,
}) {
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

  return fallback;
}

num? _pickFirstNum(
  Map<String, dynamic> json,
  List<String> keys,
) {
  for (final String key in keys) {
    final dynamic value = json[key];
    if (value is num) {
      return value;
    }
    if (value is String) {
      final num? parsed = num.tryParse(value.trim());
      if (parsed != null) {
        return parsed;
      }
    }
  }

  return null;
}

List<String> _pickStringList(dynamic value) {
  if (value is List) {
    return _uniqueStrings(
      value
          .map(_extractTextValue)
          .expand(_splitListValue)
          .where((String item) => item.isNotEmpty)
          .toList(growable: false),
    );
  }

  final String text = _extractTextValue(value);
  if (text.isEmpty) {
    return const <String>[];
  }

  return _uniqueStrings(_splitListValue(text));
}

List<ProgramAssignedClientModel> _pickAssignedClients(Map<String, dynamic> json) {
  final dynamic rawClients =
      json['assigned_clients'] ?? json['clients'] ?? json['users'];

  if (rawClients is List) {
    return rawClients
        .map(ProgramAssignedClientModel.fromDynamic)
        .where((ProgramAssignedClientModel item) => item.name.isNotEmpty)
        .toList(growable: false);
  }

  final Map<String, dynamic>? clientMap = _asStringKeyedMap(rawClients);
  if (clientMap != null) {
    final List<dynamic>? nestedList = _pickFirstList(
      clientMap,
      <String>['data', 'items', 'clients', 'users'],
    );
    if (nestedList != null) {
      return nestedList
          .map(ProgramAssignedClientModel.fromDynamic)
          .where((ProgramAssignedClientModel item) => item.name.isNotEmpty)
          .toList(growable: false);
    }

    final ProgramAssignedClientModel client =
        ProgramAssignedClientModel.fromJson(clientMap);
    if (client.name.isNotEmpty) {
      return <ProgramAssignedClientModel>[client];
    }
  }

  return const <ProgramAssignedClientModel>[];
}

List<ProgramCustomMetricModel> _pickCustomMetrics(Map<String, dynamic> json) {
  final dynamic rawMetrics =
      json['custom_metrics'] ?? json['metrics'] ?? json['tracked_metrics'];

  if (rawMetrics is List) {
    return rawMetrics
        .map(ProgramCustomMetricModel.fromDynamic)
        .where((ProgramCustomMetricModel item) => item.title.isNotEmpty)
        .toList(growable: false);
  }

  final Map<String, dynamic>? metricMap = _asStringKeyedMap(rawMetrics);
  if (metricMap != null) {
    final List<dynamic>? nestedList = _pickFirstList(
      metricMap,
      <String>['data', 'items', 'metrics'],
    );
    if (nestedList != null) {
      return nestedList
          .map(ProgramCustomMetricModel.fromDynamic)
          .where((ProgramCustomMetricModel item) => item.title.isNotEmpty)
          .toList(growable: false);
    }
  }

  return const <ProgramCustomMetricModel>[];
}

List<dynamic>? _pickFirstList(Map<String, dynamic> json, List<String> keys) {
  for (final String key in keys) {
    final dynamic value = json[key];
    if (value is List) {
      return value;
    }
  }
  return null;
}

Map<String, bool> _pickVisibilitySettings(Map<String, dynamic> json) {
  final Map<String, dynamic>? nestedSettings = _asStringKeyedMap(
    json['visibility_settings'] ?? json['visibilitySettings'],
  );

  bool readBool(List<String> keys) {
    for (final String key in keys) {
      final dynamic nestedValue = nestedSettings?[key];
      final bool? nestedBool = _toBoolOrNull(nestedValue);
      if (nestedBool != null) {
        return nestedBool;
      }

      final bool? topLevelBool = _toBoolOrNull(json[key]);
      if (topLevelBool != null) {
        return topLevelBool;
      }
    }
    return false;
  }

  return <String, bool>{
    'show_program_goals': readBool(
      <String>['show_program_goals'],
    ),
    'show_personal_targets': readBool(
      <String>['show_personal_targets', 'show_wellness_targets'],
    ),
    'show_ai_insights': readBool(
      <String>['show_ai_insights'],
    ),
    'show_progress_graphs': readBool(
      <String>['show_progress_graphs'],
    ),
  };
}

bool? _toBoolOrNull(dynamic value) {
  if (value == null) {
    return null;
  }
  if (value is bool) {
    return value;
  }
  if (value is num) {
    return value != 0;
  }

  final String normalized = value.toString().trim().toLowerCase();
  if (normalized == 'true' || normalized == '1') {
    return true;
  }
  if (normalized == 'false' || normalized == '0') {
    return false;
  }
  return null;
}

String _extractTextValue(dynamic value) {
  if (value == null) {
    return '';
  }

  if (value is String) {
    final String text = value.trim();
    return text.toLowerCase() == 'null' ? '' : text;
  }

  if (value is num || value is bool) {
    return value.toString().trim();
  }

  final Map<String, dynamic>? json = _asStringKeyedMap(value);
  if (json != null) {
    return _pickFirstString(
      json,
      <String>[
        'name',
        'title',
        'label',
        'value',
        'metric_name',
        'goal',
        'description',
      ],
      fallback: '',
    );
  }

  return value.toString().trim();
}

List<String> _splitListValue(String value) {
  final String normalized = value.trim();
  if (normalized.isEmpty) {
    return const <String>[];
  }

  if (normalized.contains(',')) {
    return normalized
        .split(',')
        .map((String item) => item.trim())
        .where((String item) => item.isNotEmpty)
        .toList(growable: false);
  }

  return <String>[normalized];
}

List<String> _uniqueStrings(List<String> values) {
  final Set<String> seen = <String>{};
  final List<String> result = <String>[];

  for (final String value in values) {
    final String text = value.trim();
    if (text.isEmpty) {
      continue;
    }

    final String key = text.toLowerCase();
    if (seen.add(key)) {
      result.add(text);
    }
  }

  return result;
}

String _normalizeLabel(String value) {
  final String trimmed = value.trim();
  if (trimmed.isEmpty) {
    return '';
  }

  final List<String> words = trimmed
      .split(RegExp(r'[\s_-]+'))
      .where((String word) => word.isNotEmpty)
      .toList(growable: false);

  if (words.isEmpty) {
    return trimmed;
  }

  return words
      .map(
        (String word) =>
            '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
      )
      .join(' ');
}
