class SupplierClientHubItemModel {
  const SupplierClientHubItemModel({
    required this.id,
    required this.name,
    required this.email,
    required this.badge,
    required this.dateLabel,
    required this.goal,
    required this.goalDescription,
    required this.keyHealthConcerns,
    required this.matchReason,
    required this.priority,
    required this.churningPossibility,
    required this.status,
    required this.reasonForAttention,
    required this.recommendedActions,
  });

  final String id;
  final String name;
  final String email;
  final String badge;
  final String dateLabel;
  final String goal;
  final String goalDescription;
  final List<String> keyHealthConcerns;
  final String matchReason;
  final int priority;
  final int churningPossibility;
  final String status;
  final String reasonForAttention;
  final List<String> recommendedActions;

  factory SupplierClientHubItemModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> userProfile =
        _asStringKeyedMap(json['user_profile']) ?? <String, dynamic>{};

    return SupplierClientHubItemModel(
      id: _pickFirstString(
        userProfile.isEmpty ? json : userProfile,
        <String>['user_id', 'id', 'client_id', 'uuid'],
        fallback: _pickFirstString(
          json,
          <String>['user_id', 'id', 'client_id', 'uuid'],
          fallback: '',
        ),
      ),
      name: _pickFirstString(
        userProfile.isEmpty ? json : userProfile,
        <String>['user_name', 'name', 'full_name', 'username', 'client_name'],
        fallback: _pickFirstString(
          json,
          <String>['user_name', 'name', 'full_name', 'username', 'client_name'],
          fallback: '',
        ),
      ),
      email: _pickFirstString(
        userProfile.isEmpty ? json : userProfile,
        <String>['email', 'user_email', 'client_email'],
        fallback: _pickFirstString(
          json,
          <String>['email', 'user_email', 'client_email'],
          fallback: '',
        ),
      ),
      badge: _resolveBadge(json, userProfile),
      dateLabel: _resolveDateLabel(json, userProfile),
      goal: _pickFirstString(
        userProfile.isEmpty ? json : userProfile,
        <String>['goal'],
        fallback: _pickFirstString(json, <String>['goal'], fallback: ''),
      ),
      goalDescription: _pickFirstString(
        userProfile.isEmpty ? json : userProfile,
        <String>['goal_description'],
        fallback: _pickFirstString(
          json,
          <String>['goal_description'],
          fallback: '',
        ),
      ),
      keyHealthConcerns: _readStringList(
        userProfile['key_health_concerns'] ?? json['key_health_concerns'],
      ),
      matchReason: _readString(json['match_reason']),
      priority: _readPriority(json['priority']),
      churningPossibility: _toInt(
            json['churning_possibility'] ?? json['churn_risk'],
          ) ??
          0,
      status: _readString(json['status']),
      reasonForAttention: _readString(json['reason_for_attention']),
      recommendedActions: _readStringList(json['recommended_actions']),
    );
  }

  SupplierClientHubItemModel copyWith({
    String? id,
    String? name,
    String? email,
    String? badge,
    String? dateLabel,
    String? goal,
    String? goalDescription,
    List<String>? keyHealthConcerns,
    String? matchReason,
    int? priority,
    int? churningPossibility,
    String? status,
    String? reasonForAttention,
    List<String>? recommendedActions,
  }) {
    return SupplierClientHubItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      badge: badge ?? this.badge,
      dateLabel: dateLabel ?? this.dateLabel,
      goal: goal ?? this.goal,
      goalDescription: goalDescription ?? this.goalDescription,
      keyHealthConcerns: keyHealthConcerns ?? this.keyHealthConcerns,
      matchReason: matchReason ?? this.matchReason,
      priority: priority ?? this.priority,
      churningPossibility: churningPossibility ?? this.churningPossibility,
      status: status ?? this.status,
      reasonForAttention: reasonForAttention ?? this.reasonForAttention,
      recommendedActions: recommendedActions ?? this.recommendedActions,
    );
  }

  String get initials {
    final List<String> parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList(growable: false);

    if (parts.isEmpty) {
      return '--';
    }

    if (parts.length == 1) {
      final String word = parts.first;
      return word.substring(0, word.length > 1 ? 2 : 1).toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get displayName {
    final String trimmed = name.trim();
    if (trimmed.isNotEmpty) {
      return trimmed;
    }
    if (id.trim().isNotEmpty) {
      return 'User #$id';
    }
    return 'Recommended Client';
  }

  String get resolvedGoal {
    final String trimmed = goal.trim();
    return trimmed.isNotEmpty ? trimmed : 'Goal not set';
  }

  String get resolvedStatus {
    final String trimmed = status.trim();
    return trimmed.isNotEmpty ? trimmed : 'Recommended';
  }

  String get priorityLabel {
    if (priority > 0) {
      return 'Priority $priority';
    }
    return badge.trim().isNotEmpty ? badge.trim() : 'Recommended';
  }

  String get subtitle {
    if (goalDescription.trim().isNotEmpty) {
      return goalDescription.trim();
    }
    if (email.trim().isNotEmpty) {
      return email.trim();
    }
    if (goal.trim().isNotEmpty) {
      return 'Goal: $goal';
    }
    return 'AI-ranked client recommendation';
  }

  String get activityLabel {
    if (reasonForAttention.trim().isNotEmpty) {
      return reasonForAttention.trim();
    }
    if (churningPossibility > 0) {
      return '$churningPossibility% churn possibility';
    }
    if (dateLabel.trim().isNotEmpty &&
        dateLabel.trim().toLowerCase() != 'date unavailable') {
      return dateLabel.trim();
    }
    return 'Ready for product matching';
  }

  String get healthConcernsLabel {
    if (keyHealthConcerns.isEmpty) {
      return '';
    }
    return keyHealthConcerns.map(_normalizeLabel).join(', ');
  }

  bool matches(String query) {
    final String normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return true;
    }

    return displayName.toLowerCase().contains(normalizedQuery) ||
        email.toLowerCase().contains(normalizedQuery) ||
        resolvedGoal.toLowerCase().contains(normalizedQuery) ||
        resolvedStatus.toLowerCase().contains(normalizedQuery) ||
        priorityLabel.toLowerCase().contains(normalizedQuery) ||
        matchReason.toLowerCase().contains(normalizedQuery) ||
        healthConcernsLabel.toLowerCase().contains(normalizedQuery) ||
        id.toLowerCase().contains(normalizedQuery);
  }
}

class SupplierClientHubResponseModel {
  const SupplierClientHubResponseModel({
    required this.status,
    required this.message,
    required this.items,
  });

  final bool status;
  final String message;
  final List<SupplierClientHubItemModel> items;

  factory SupplierClientHubResponseModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawItems = _extractItems(json);

    return SupplierClientHubResponseModel(
      status: _toBool(json['status'] ?? json['success'] ?? true),
      message: (json['message'] ?? json['detail'] ?? '').toString().trim(),
      items: rawItems
          .map(_asStringKeyedMap)
          .whereType<Map<String, dynamic>>()
          .map(SupplierClientHubItemModel.fromJson)
          .where((SupplierClientHubItemModel item) => item.id.isNotEmpty)
          .toList(growable: false),
    );
  }

  static List<dynamic> _extractItems(Map<String, dynamic> json) {
    final dynamic directSuggestions = json['suggestions'];
    if (directSuggestions is List) {
      return directSuggestions;
    }

    final dynamic rawData = json['data'];
    if (rawData is List) {
      return rawData;
    }

    final Map<String, dynamic>? rawDataMap = _asStringKeyedMap(rawData);
    if (rawDataMap != null) {
      final dynamic nestedList = rawDataMap['suggestions'] ??
          rawDataMap['data'] ??
          rawDataMap['items'] ??
          rawDataMap['users'] ??
          rawDataMap['clients'] ??
          rawDataMap['all_users'] ??
          rawDataMap['results'];

      if (nestedList is List) {
        return nestedList;
      }
    }

    final dynamic fallbackList = json['items'] ??
        json['users'] ??
        json['clients'] ??
        json['all_users'] ??
        json['results'];

    if (fallbackList is List) {
      return fallbackList;
    }

    return const <dynamic>[];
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

String _pickFirstString(
  Map<String, dynamic> json,
  List<String> keys, {
  required String fallback,
}) {
  for (final String key in keys) {
    final dynamic value = json[key];
    if (value == null) {
      continue;
    }

    final String text = value.toString().trim();
    if (text.isNotEmpty && text.toLowerCase() != 'null') {
      return text;
    }
  }

  return fallback;
}

String _resolveBadge(
  Map<String, dynamic> json,
  Map<String, dynamic> userProfile,
) {
  final int priority = _readPriority(json['priority']);
  if (priority > 0) {
    return 'Priority $priority';
  }

  final String rawBadge = _pickFirstString(
    userProfile.isEmpty ? json : userProfile,
    <String>[
      'profession_type',
      'client_type',
      'user_type',
      'account_type',
      'role',
      'type',
    ],
    fallback: _pickFirstString(
      json,
      <String>[
        'profession_type',
        'client_type',
        'user_type',
        'account_type',
        'role',
        'type',
      ],
      fallback: 'Client',
    ),
  );

  return _normalizeLabel(rawBadge);
}

String _resolveDateLabel(
  Map<String, dynamic> json,
  Map<String, dynamic> userProfile,
) {
  final String rawDate = _pickFirstString(
    userProfile.isEmpty ? json : userProfile,
    <String>['created_at', 'joined_at', 'registered_at', 'date'],
    fallback: _pickFirstString(
      json,
      <String>['created_at', 'joined_at', 'registered_at', 'date'],
      fallback: '',
    ),
  );

  if (rawDate.isEmpty) {
    return 'Date unavailable';
  }

  final DateTime? parsedDate = DateTime.tryParse(rawDate);
  if (parsedDate == null) {
    return rawDate;
  }

  const List<String> months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final DateTime localDate = parsedDate.toLocal();
  final String month = months[localDate.month - 1];
  return '$month ${localDate.day}, ${localDate.year}';
}

String _normalizeLabel(String value) {
  final List<String> words = value
      .trim()
      .split(RegExp(r'[\s_-]+'))
      .where((String word) => word.isNotEmpty)
      .toList(growable: false);

  if (words.isEmpty) {
    return 'Client';
  }

  return words
      .map(
        (String word) =>
            '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
      )
      .join(' ');
}

String _readString(dynamic value) {
  final String text = (value ?? '').toString().trim();
  if (text.toLowerCase() == 'null') {
    return '';
  }
  return text;
}

List<String> _readStringList(dynamic value) {
  if (value is List) {
    return value
        .map(_readString)
        .where((String item) => item.isNotEmpty)
        .toList(growable: false);
  }
  return const <String>[];
}

int _readPriority(dynamic value) {
  if (value is num) {
    return value.toInt();
  }

  final String text = _readString(value).toLowerCase();
  if (text == 'high') {
    return 1;
  }
  if (text == 'medium') {
    return 5;
  }
  if (text == 'low') {
    return 9;
  }

  return int.tryParse(text) ?? 0;
}

int? _toInt(dynamic value) {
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
