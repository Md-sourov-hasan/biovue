class ProgramSetsResponseModel {
  const ProgramSetsResponseModel({
    required this.status,
    required this.message,
    required this.items,
  });

  final String status;
  final String message;
  final List<ProgramModel> items;

  factory ProgramSetsResponseModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> list = _extractItems(json);

    return ProgramSetsResponseModel(
      status: (json['status'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      items: list
          .whereType<Map>()
          .map(
            (Map item) => ProgramModel.fromJson(
              item.map(
                (dynamic key, dynamic value) => MapEntry(key.toString(), value),
              ),
            ),
          )
          .toList(),
    );
  }

  static List<dynamic> _extractItems(Map<String, dynamic> json) {
    final dynamic rawData = json['data'];

    if (rawData is List) {
      return rawData;
    }

    if (rawData is Map) {
      final Map<String, dynamic> dataMap = rawData.map(
        (dynamic key, dynamic value) => MapEntry(key.toString(), value),
      );

      final dynamic nestedList = dataMap['data'] ??
          dataMap['items'] ??
          dataMap['program_sets'] ??
          dataMap['programs'] ??
          dataMap['results'];
      if (nestedList is List) {
        return nestedList;
      }
    }

    final dynamic fallbackList = json['items'] ??
        json['program_sets'] ??
        json['programs'] ??
        json['data'];
    if (fallbackList is List) {
      return fallbackList;
    }

    return <dynamic>[];
  }
}

class ProgramModel {
  const ProgramModel({
    required this.id,
    required this.name,
    required this.goal,
    required this.intensity,
    required this.clientsCount,
    required this.status,
    required this.updatedAt,
  });

  final int id;
  final String name;
  final String goal;
  final String intensity;
  final int clientsCount;
  final String status;
  final DateTime updatedAt;

  factory ProgramModel.fromJson(Map<String, dynamic> json) {
    return ProgramModel(
      id: _pickFirstInt(
        json,
        <String>['id', 'program_set_id', 'program_id'],
        fallback: 0,
      ),
      name: _pickFirstString(
        json,
        <String>['name', 'title', 'program_name'],
        fallback: 'Untitled Program',
      ),
      goal: _pickFirstString(
        json,
        <String>['goal', 'primary_goal', 'focus_area'],
        fallback: 'General Wellness',
      ),
      intensity: _pickFirstString(
        json,
        <String>['target_intensity', 'intensity', 'program_intensity', 'level'],
        fallback: 'Moderate',
      ),
      clientsCount: _pickFirstInt(
        json,
        <String>['clients_count', 'client_count', 'total_clients'],
        fallback: 0,
      ),
      status: _normalizeStatus(
        _pickFirstString(
          json,
          <String>['status', 'program_status'],
          fallback: 'Draft',
        ),
      ),
      updatedAt: _parseDate(
        json['updated_at'] ?? json['updatedAt'] ?? json['created_at'],
      ),
    );
  }

  static String _pickFirstString(
    Map<String, dynamic> json,
    List<String> keys, {
    required String fallback,
  }) {
    for (final String key in keys) {
      final String value = (json[key] ?? '').toString().trim();
      if (value.isNotEmpty && value.toLowerCase() != 'null') {
        return value;
      }
    }
    return fallback;
  }

  static int _pickFirstInt(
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

  static String _normalizeStatus(String value) {
    final String raw = value.trim().toLowerCase();
    if (raw == 'active') {
      return 'Active';
    }
    if (raw == 'draft') {
      return 'Draft';
    }
    if (raw.isEmpty) {
      return 'Draft';
    }
    return value;
  }

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) {
      return value;
    }

    final String text = (value ?? '').toString().trim();
    if (text.isEmpty) {
      return DateTime.now();
    }

    final DateTime? parsed = DateTime.tryParse(text);
    return parsed ?? DateTime.now();
  }
}
