import 'package:flutter/material.dart';

class ViewAllClientsResponseModel {
  const ViewAllClientsResponseModel({
    required this.status,
    required this.message,
    required this.items,
  });

  final String status;
  final String message;
  final List<ClientModel> items;

  factory ViewAllClientsResponseModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> list = _extractItems(json);

    return ViewAllClientsResponseModel(
      status: (json['status'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      items: list
          .whereType<Map>()
          .map(
            (Map item) => ClientModel.fromJson(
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
          dataMap['individuals'] ??
          dataMap['clients'] ??
          dataMap['users'] ??
          dataMap['results'];
      if (nestedList is List) {
        return nestedList;
      }
    }

    final dynamic fallbackList =
        json['items'] ?? json['individuals'] ?? json['clients'] ?? json['data'];
    if (fallbackList is List) {
      return fallbackList;
    }

    return <dynamic>[];
  }
}

class SummaryCardData {
  final String title;
  final String value;
  final String subtitle;

  const SummaryCardData({
    required this.title,
    required this.value,
    required this.subtitle,
  });
}

class HabitCardData {
  final String title;
  final String value;
  final String tag;
  final String iconName;

  const HabitCardData({
    required this.title,
    required this.value,
    required this.tag,
    required this.iconName,
  });
}

class ActionTileData {
  final String title;
  final String iconName;
  final VoidCallback? onTap;

  const ActionTileData({
    required this.title,
    required this.iconName,
    this.onTap,
  });
}

class ClientModel {
  final int id;
  final int? programSetId;
  final String name;
  final String goal;
  final String status;
  final String activity;
  final bool needsAttention;
  final String connectionLabel;
  final SummaryCardData projectionUsage;
  final List<SummaryCardData> summaryCards;
  final List<HabitCardData> habitCards;
  final List<ActionTileData> coachActions;
  final List<ActionTileData> progressTiles;
  final List<String> notes;

  const ClientModel({
    this.id = 0,
    this.programSetId,
    required this.name,
    required this.goal,
    required this.status,
    required this.activity,
    this.needsAttention = false,
    this.connectionLabel = 'Connected client',
    required this.projectionUsage,
    this.summaryCards = const [],
    this.habitCards = const [],
    this.coachActions = const [],
    this.progressTiles = const [],
    this.notes = const [],
  });

  factory ClientModel.fromOverview({
    required int id,
    required String name,
    required String goal,
    required String status,
    required String activity,
    required String projectionUsed,
    String? connectionLabel,
  }) {
    final String normalizedStatus = _normalizeStatus(status);
    final bool needsAttention = normalizedStatus == 'Need Attention';
    return ClientModel(
      id: id,
      name: name,
      goal: goal,
      status: normalizedStatus,
      activity: activity,
      needsAttention: needsAttention,
      connectionLabel: connectionLabel ?? 'Connected client',
      projectionUsage: SummaryCardData(
        title: 'Projection Usage',
        value: projectionUsed,
        subtitle: '',
      ),
    );
  }

  factory ClientModel.fromJson(Map<String, dynamic> json) {
    final String goal = _pickFirstString(
      json,
      <String>['goal', 'primary_goal', 'focus_area', 'target_goal'],
      fallback: 'General Wellness',
    );
    final String activity = _pickFirstString(
      json,
      <String>[
        'activity',
        'last_activity',
        'activity_status',
        'recent_activity',
        'last_seen',
      ],
      fallback: 'No recent activity',
    );
    final String status = _normalizeStatus(json['status']);
    final bool needsAttention =
        _toBool(json['needs_attention']) || status == 'Need Attention';
    final int? programSetId = _extractProgramSetId(json);

    return ClientModel(
      id: _pickFirstInt(
        json,
        <String>['client_id', 'user_id', 'id'],
        fallback: 0,
      ),
      programSetId: programSetId,
      name: _pickFirstString(
        json,
        <String>['name', 'full_name', 'username', 'client_name'],
        fallback: 'Unnamed Client',
      ),
      goal: goal,
      status: status,
      activity: activity,
      needsAttention: needsAttention,
      projectionUsage: _defaultProjectionUsage(),
      summaryCards: _defaultSummaryCards(goal: goal, activity: activity),
      habitCards: _defaultHabitCards,
      coachActions: _defaultCoachActions,
      progressTiles: _defaultProgressTiles,
      notes: _defaultNotes,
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

  static bool _toBool(dynamic value) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    final String text = (value ?? '').toString().trim().toLowerCase();
    return text == 'true' || text == '1' || text == 'yes';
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

  static String _normalizeStatus(dynamic value) {
    final String raw = (value ?? '').toString().trim().toLowerCase();

    if (raw.contains('need') || raw.contains('attention')) {
      return 'Need Attention';
    }
    if (raw.contains('inactive') || raw.contains('in-active')) {
      return 'Inactive';
    }
    if (raw.contains('on track') || raw.contains('active')) {
      return 'On Track';
    }
    return 'On Track';
  }

  static int? _extractProgramSetId(Map<String, dynamic> json) {
    final int directId = _pickFirstInt(
      json,
      <String>[
        'program_set_id',
        'assigned_program_set_id',
        'assigned_program_id',
        'current_program_set_id',
        'program_id',
      ],
      fallback: 0,
    );
    if (directId > 0) {
      return directId;
    }

    for (final String key in <String>[
      'program_set',
      'assigned_program',
      'current_program',
      'program',
    ]) {
      final dynamic nested = json[key];
      if (nested is! Map) {
        continue;
      }

      final Map<String, dynamic> nestedMap = nested.map(
        (dynamic nestedKey, dynamic value) =>
            MapEntry(nestedKey.toString(), value),
      );
      final int nestedId = _pickFirstInt(
        nestedMap,
        <String>['id', 'program_set_id', 'program_id'],
        fallback: 0,
      );
      if (nestedId > 0) {
        return nestedId;
      }
    }

    return null;
  }
}

SummaryCardData _defaultProjectionUsage() {
  return const SummaryCardData(
    title: 'Projection Usage',
    value: 'Next reset: 18 days',
    subtitle: 'Last projection: 12 days ago',
  );
}

List<SummaryCardData> _defaultSummaryCards({
  required String goal,
  required String activity,
}) {
  return <SummaryCardData>[
    SummaryCardData(
      title: 'Primary Goal',
      value: goal,
      subtitle: 'Program duration 12 weeks',
    ),
    const SummaryCardData(
      title: 'Current Trend',
      value: 'Improving',
      subtitle: 'Based on last 14 days',
    ),
    SummaryCardData(
      title: 'Last Activity',
      value: activity,
      subtitle: 'Live sync from user logs',
    ),
    const SummaryCardData(
      title: 'Consistency Score',
      value: '71%',
      subtitle: 'Habits adherence',
    ),
  ];
}

const List<HabitCardData> _defaultHabitCards = <HabitCardData>[
  HabitCardData(
    title: 'Weight',
    value: '193.1',
    tag: 'COACH TARGET APPLIED',
    iconName: 'balance',
  ),
  HabitCardData(
    title: 'Nutrition Quality',
    value: 'Good',
    tag: 'COACH TARGET APPLIED',
    iconName: 'restaurant',
  ),
  HabitCardData(
    title: 'Activity',
    value: '8,421 steps',
    tag: 'COACH TARGET APPLIED',
    iconName: 'directions_walk',
  ),
  HabitCardData(
    title: 'Sleep',
    value: '7h 12m',
    tag: 'COACH TARGET APPLIED',
    iconName: 'bedtime',
  ),
  HabitCardData(
    title: 'Stress',
    value: 'LOW',
    tag: 'COACH TARGET APPLIED',
    iconName: 'sentiment_dissatisfied_rounded',
  ),
  HabitCardData(
    title: 'Hydration',
    value: '64 OZ ',
    tag: 'COACH TARGET APPLIED',
    iconName: 'water_drop_outlined',
  ),
];

const List<ActionTileData> _defaultCoachActions = <ActionTileData>[
  ActionTileData(title: 'Send Message', iconName: 'chat_bubble_outline'),
  // ActionTileData(title: 'Add Motivation Note', iconName: 'edit_note'),
  ActionTileData(title: 'Schedule Check-in', iconName: 'calendar_today'),
  ActionTileData(title: 'Adjust Program', iconName: 'tune'),
];

const List<ActionTileData> _defaultProgressTiles = <ActionTileData>[
  ActionTileData(title: 'Weight Progress', iconName: 'monitor_weight'),
  ActionTileData(title: 'Activity Trends', iconName: 'query_stats'),
  ActionTileData(title: 'Nutrition Overview', iconName: 'apple'),
  ActionTileData(title: 'Sleep patterns', iconName: 'bedtime'),
];

const List<String> _defaultNotes = <String>[
  'Discussed caloric deficit during last check-in. Alex prefers morning workouts.',
  'Discussed caloric deficit during last check-in. Alex prefers morning workouts.',
];
