import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/view_all_clients_model.dart';

class TrainerRecommendedClient {
  const TrainerRecommendedClient({
    required this.userId,
    required this.name,
    required this.goal,
    required this.goalDescription,
    required this.keyHealthConcerns,
    required this.matchReason,
    required this.priority,
    required this.churningPossibility,
    required this.status,
    required this.reasonForAttention,
    required this.recommendedActions,
    required this.activity,
    required this.projectionUsed,
  });

  final int userId;
  final String name;
  final String goal;
  final String goalDescription;
  final List<String> keyHealthConcerns;
  final String matchReason;
  final int priority;
  final int churningPossibility;
  final String status;
  final String reasonForAttention;
  final List<String> recommendedActions;
  final String activity;
  final String projectionUsed;

  factory TrainerRecommendedClient.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> userProfile =
        _asStringMap(json['user_profile']) ?? <String, dynamic>{};

    return TrainerRecommendedClient(
      userId: _toInt(
            userProfile['user_id'] ?? json['user_id'] ?? json['id'],
          ) ??
          0,
      name: _readString(
        userProfile['user_name'] ??
            userProfile['name'] ??
            json['user_name'] ??
            json['name'],
      ),
      goal: _readString(userProfile['goal'] ?? json['goal']),
      goalDescription: _readString(
        userProfile['goal_description'] ?? json['goal_description'],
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
      activity: _readString(json['activity']),
      projectionUsed: _readString(json['projection_used']),
    );
  }

  TrainerRecommendedClient copyWith({
    int? userId,
    String? name,
    String? goal,
    String? goalDescription,
    List<String>? keyHealthConcerns,
    String? matchReason,
    int? priority,
    int? churningPossibility,
    String? status,
    String? reasonForAttention,
    List<String>? recommendedActions,
    String? activity,
    String? projectionUsed,
  }) {
    return TrainerRecommendedClient(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      goal: goal ?? this.goal,
      goalDescription: goalDescription ?? this.goalDescription,
      keyHealthConcerns: keyHealthConcerns ?? this.keyHealthConcerns,
      matchReason: matchReason ?? this.matchReason,
      priority: priority ?? this.priority,
      churningPossibility: churningPossibility ?? this.churningPossibility,
      status: status ?? this.status,
      reasonForAttention: reasonForAttention ?? this.reasonForAttention,
      recommendedActions: recommendedActions ?? this.recommendedActions,
      activity: activity ?? this.activity,
      projectionUsed: projectionUsed ?? this.projectionUsed,
    );
  }

  bool get isHighPriority => priority > 0 && priority <= 3;

  bool get needsAttention =>
      status.toLowerCase().contains('attention') ||
      reasonForAttention.trim().isNotEmpty;

  String get displayName {
    final String trimmed = name.trim();
    if (trimmed.isNotEmpty) return trimmed;
    if (userId > 0) return 'Client #$userId';
    return 'Recommended Client';
  }

  String get resolvedGoal {
    final String trimmed = goal.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return 'Goal not set';
  }

  String get resolvedStatus {
    final String trimmed = status.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return 'Recommended';
  }

  String get priorityLabel {
    if (priority > 0) {
      return 'Priority $priority';
    }
    return 'Recommended';
  }

  String get churnLabel => '$churningPossibility% churn risk';

  String get summaryLine {
    if (activity.trim().isNotEmpty) {
      return activity.trim();
    }
    return churnLabel;
  }

  String get healthConcernsLabel {
    if (keyHealthConcerns.isEmpty) return '';
    return keyHealthConcerns.map(_formatConcern).join(', ');
  }

  ClientModel toClientModel() {
    return ClientModel.fromOverview(
      id: userId,
      name: displayName,
      goal: resolvedGoal,
      status: resolvedStatus,
      activity: summaryLine,
      projectionUsed: projectionUsed.trim().isNotEmpty ? projectionUsed : 'N/A',
    );
  }

  static String _readString(dynamic value) {
    final String text = (value ?? '').toString().trim();
    if (text.toLowerCase() == 'null') {
      return '';
    }
    return text;
  }

  static List<String> _readStringList(dynamic value) {
    if (value is List) {
      return value
          .map((item) => _readString(item))
          .where((item) => item.isNotEmpty)
          .toList();
    }
    return const <String>[];
  }

  static int _readPriority(dynamic value) {
    if (value is num) return value.toInt();

    final String text = _readString(value).toLowerCase();
    if (text == 'high') return 1;
    if (text == 'medium') return 5;
    if (text == 'low') return 9;

    return int.tryParse(text) ?? 0;
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString().trim());
  }

  static Map<String, dynamic>? _asStringMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, item) => MapEntry(key.toString(), item));
    }
    return null;
  }

  static String _formatConcern(String value) {
    final String normalized = value.trim().replaceAll('_', ' ');
    if (normalized.isEmpty) return '';

    return normalized
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map(
          (part) =>
              '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
        )
        .join(' ');
  }
}
