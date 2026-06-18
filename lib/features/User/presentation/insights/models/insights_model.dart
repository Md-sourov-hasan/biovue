import 'package:flutter/material.dart';

enum InsightImpactLevel {
  high,
  moderate,
}

class ProjectionUsageModel {
  const ProjectionUsageModel({
    required this.used,
    required this.total,
    required this.resetsInDays,
    required this.lastProjectionLabel,
  });

  final int used;
  final int total;
  final int resetsInDays;
  final String lastProjectionLabel;

  double get progress => total == 0 ? 0 : used / total;
  bool get hasData =>
      used > 0 ||
      total > 0 ||
      resetsInDays > 0 ||
      lastProjectionLabel.trim().isNotEmpty;

  factory ProjectionUsageModel.fromJson(Map<String, dynamic> json) {
    return ProjectionUsageModel(
      used: _readInt(json, const ['used', 'usage', 'count_used']),
      total: _readInt(json, const ['total', 'limit', 'count_total']),
      resetsInDays: _readInt(json, const ['resets_in_days', 'resetsInDays']),
      lastProjectionLabel: _readString(
        json,
        const [
          'last_projection_label',
          'lastProjectionLabel',
          'last_projection',
          'lastProjection',
        ],
      ),
    );
  }
}

class ProjectionRiskModel {
  const ProjectionRiskModel({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.impactLevel,
    required this.points,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final InsightImpactLevel impactLevel;
  final List<String> points;

  factory ProjectionRiskModel.fromJson(Map<String, dynamic> json) {
    final String title =
        _readString(json, const ['title', 'name', 'headline', 'insight']);
    final String category =
        _readString(json, const ['category', 'category_label']);
    final String timeline =
        _readString(json, const ['timeline', 'subtitle', 'label']);
    final String subtitle = <String>[
      if (category.trim().isNotEmpty) _toDisplayLabel(category),
      if (timeline.trim().isNotEmpty) timeline.trim(),
    ].join(' • ');

    return ProjectionRiskModel(
      title: title,
      subtitle: subtitle,
      icon: _parseIcon(
        _readDynamic(
          json,
          const ['icon', 'icon_key', 'iconKey', 'category', 'category_label'],
        ),
        titleHint: '$title $category',
      ),
      impactLevel: _parseImpactLevel(
        _readDynamic(
          json,
          const [
            'impact_level',
            'impactLevel',
            'severity',
            'priority',
            'priority_label',
          ],
        ),
      ),
      points: _readStringList(
        json,
        const [
          'points',
          'bullets',
          'items',
          'expected_changes',
          'expectedChanges',
        ],
      ),
    );
  }
}

class CurrentProjectionInsightModel {
  const CurrentProjectionInsightModel({
    required this.id,
    required this.userId,
    required this.priorityLabel,
    required this.categoryLabel,
    required this.title,
    required this.whyThisMatters,
    required this.expectedImpact,
    required this.actionSteps,
    required this.trainerNote,
    required this.ctaLabel,
  });

  final int id;
  final int userId;
  final String priorityLabel;
  final String categoryLabel;
  final String title;
  final String whyThisMatters;
  final String expectedImpact;
  final List<String> actionSteps;
  final String trainerNote;
  final String ctaLabel;

  factory CurrentProjectionInsightModel.fromJson(Map<String, dynamic> json) {
    return CurrentProjectionInsightModel(
      id: _readInt(json, const ['id']),
      userId: _readInt(json, const ['user_id', 'userId']),
      priorityLabel: _readString(
        json,
        const ['priority_label', 'priorityLabel', 'priority'],
        defaultValue: 'General',
      ),
      categoryLabel: _readString(
        json,
        const ['category_label', 'categoryLabel', 'category'],
        defaultValue: 'General',
      ),
      title: _readString(json, const ['title', 'headline', 'insight']),
      whyThisMatters: _readString(
        json,
        const [
          'why_this_matters',
          'whyThisMatters',
          'why',
          'description',
        ],
      ),
      expectedImpact: _readString(
        json,
        const ['expected_impact', 'expectedImpact', 'impact'],
      ),
      actionSteps: _readStringList(
        json,
        const ['action_steps', 'actionSteps', 'steps', 'actions'],
      ),
      trainerNote: _readString(
        json,
        const ['trainer_note', 'trainers_note', 'trainerNote', 'note'],
      ),
      ctaLabel: _readString(
        json,
        const ['cta_label', 'ctaLabel', 'cta', 'button_label'],
        defaultValue: 'Take Action',
      ),
    );
  }
}

class InsightsViewModel {
  const InsightsViewModel({
    required this.items,
    required this.title,
    required this.subtitle,
  });

  final List<CurrentProjectionInsightModel> items;
  final String title;
  final String subtitle;

  bool get hasItems => items.isNotEmpty;

  factory InsightsViewModel.fromApiJson(Map<String, dynamic> json) {
    final List<dynamic> rawItems =
        _readList(json, const ['data', 'insights', 'current_insights']) ??
            const <dynamic>[];

    return InsightsViewModel(
      items: rawItems
          .map(_asStringMap)
          .whereType<Map<String, dynamic>>()
          .map(CurrentProjectionInsightModel.fromJson)
          .toList(growable: false),
      title: _readString(
        json,
        const ['title', 'heading', 'header'],
        defaultValue: 'Current Insights',
      ),
      subtitle: _readString(
        json,
        const ['subtitle', 'sub_title', 'description'],
        defaultValue: 'Personalized recommendations based on your latest data',
      ),
    );
  }
}

class FutureInsightsViewModel {
  const FutureInsightsViewModel({
    required this.title,
    required this.subtitle,
    required this.usage,
    required this.projectionRisks,
  });

  final String title;
  final String subtitle;
  final ProjectionUsageModel usage;
  final List<ProjectionRiskModel> projectionRisks;

  bool get hasItems => projectionRisks.isNotEmpty;

  factory FutureInsightsViewModel.fromApiJson(Map<String, dynamic> json) {
    final Map<String, dynamic> root = json;

    final Map<String, dynamic> usageJson = _readMap(
            root, const ['usage', 'projection_usage', 'projectionUsage']) ??
        const <String, dynamic>{};

    final List<dynamic> risksJson =
        _readList(root, const ['data', 'future_insights', 'futureInsights']) ??
            _readList(
              root,
              const ['projection_risks', 'projectionRisks', 'risks'],
            ) ??
            const <dynamic>[];

    return FutureInsightsViewModel(
      title: _readString(
        root,
        const ['title', 'heading', 'header'],
        defaultValue: '5-Year Projection Insights',
      ),
      subtitle: _readString(
        root,
        const ['subtitle', 'sub_title', 'subheading', 'description'],
        defaultValue:
            'Projected outcomes based on your current lifestyle patterns',
      ),
      usage: ProjectionUsageModel.fromJson(usageJson),
      projectionRisks: risksJson
          .whereType<Map>()
          .map((item) => ProjectionRiskModel.fromJson(
                item.map((key, value) => MapEntry(key.toString(), value)),
              ))
          .toList(),
    );
  }
}

Map<String, dynamic>? _readMap(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final dynamic value = json[key];
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
  }
  return null;
}

List<dynamic>? _readList(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final dynamic value = json[key];
    if (value is List) return value;
  }
  return null;
}

dynamic _readDynamic(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    if (json.containsKey(key)) return json[key];
  }
  return null;
}

String _readString(
  Map<String, dynamic> json,
  List<String> keys, {
  String defaultValue = '',
}) {
  for (final key in keys) {
    final dynamic value = json[key];
    if (value == null) continue;
    final String text = value.toString().trim();
    if (text.isNotEmpty && text != 'null') return text;
  }
  return defaultValue;
}

int _readInt(
  Map<String, dynamic> json,
  List<String> keys, {
  int defaultValue = 0,
}) {
  for (final key in keys) {
    final dynamic value = json[key];
    if (value == null) continue;
    if (value is int) return value;
    if (value is num) return value.toInt();
    final parsed = int.tryParse(value.toString());
    if (parsed != null) return parsed;
  }
  return defaultValue;
}

List<String> _readStringList(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final dynamic value = json[key];
    if (value is List) {
      return value
          .where((item) => item != null)
          .map((item) => item.toString().trim())
          .where((text) => text.isNotEmpty && text != 'null')
          .toList();
    }
    if (value is String) {
      final text = value.trim();
      if (text.isNotEmpty) return <String>[text];
    }
  }
  return <String>[];
}

Map<String, dynamic>? _asStringMap(dynamic value) {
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

InsightImpactLevel _parseImpactLevel(dynamic value) {
  final String text = (value ?? '').toString().toLowerCase().trim();
  if (text.contains('high')) return InsightImpactLevel.high;
  return InsightImpactLevel.moderate;
}

String _toDisplayLabel(String value) {
  final String normalized = value.trim();
  if (normalized.isEmpty) {
    return normalized;
  }

  return normalized
      .split(RegExp(r'[_\s]+'))
      .where((String part) => part.isNotEmpty)
      .map(
        (String part) =>
            '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
      )
      .join(' ');
}

IconData _parseIcon(dynamic value, {required String titleHint}) {
  final String raw = (value ?? '').toString().toLowerCase().trim();
  final String title = titleHint.toLowerCase();

  if (raw.contains('nutrition') || title.contains('nutrition')) {
    return Icons.restaurant_menu_outlined;
  }
  if (raw.contains('exercise') ||
      raw.contains('activity') ||
      title.contains('exercise') ||
      title.contains('activity')) {
    return Icons.fitness_center_outlined;
  }
  if (raw.contains('bolt') || title.contains('metabolic')) {
    return Icons.bolt_outlined;
  }
  if (raw.contains('heart') ||
      raw.contains('favorite') ||
      title.contains('cardio') ||
      title.contains('cardiovascular')) {
    return Icons.favorite_border;
  }
  if (raw.contains('fitness') ||
      raw.contains('strength') ||
      title.contains('muscle') ||
      title.contains('mobility')) {
    return Icons.fitness_center_outlined;
  }
  if (raw.contains('sleep') ||
      raw.contains('night') ||
      title.contains('sleep') ||
      title.contains('recovery')) {
    return Icons.nightlight_round;
  }
  return Icons.insights_outlined;
}
