import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/view_all_clients_model.dart';

class ClientCardResponseModel {
  const ClientCardResponseModel({
    required this.success,
    this.data,
  });

  final bool success;
  final ClientCardDataModel? data;

  factory ClientCardResponseModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawSuccess = json['success'];
    final bool success = rawSuccess is bool
        ? rawSuccess
        : rawSuccess is num
            ? rawSuccess != 0
            : rawSuccess.toString().trim().toLowerCase() == 'true';
    final ClientCardDataModel? data =
        ClientCardDataModel.fromDynamic(json['data']);
    return ClientCardResponseModel(success: success, data: data);
  }
}

class ClientCardDataModel {
  const ClientCardDataModel({
    required this.primaryGoalTitle,
    required this.primaryGoalSubtitle,
    required this.currentTrendStatus,
    required this.currentTrendMeta,
    required this.lastActivityTime,
    required this.lastActivityMeta,
    required this.consistencyScore,
    required this.consistencyMeta,
    required this.projectionUsed,
    required this.projectionResetDays,
  });

  final String primaryGoalTitle;
  final String primaryGoalSubtitle;
  final String currentTrendStatus;
  final String currentTrendMeta;
  final String lastActivityTime;
  final String lastActivityMeta;
  final String consistencyScore;
  final String consistencyMeta;
  final String projectionUsed;
  final String projectionResetDays;

  static ClientCardDataModel? fromDynamic(dynamic raw) {
    final Map<String, dynamic>? data = _asMap(raw);
    if (data == null) return null;

    final Map<String, dynamic>? primaryGoal = _asMap(data['primary_goal']);
    final Map<String, dynamic>? currentTrend = _asMap(data['current_trend']);
    final Map<String, dynamic>? lastActivity = _asMap(data['last_activity']);
    final Map<String, dynamic>? consistency = _asMap(data['consistency_score']);
    final Map<String, dynamic>? projection = _asMap(data['projection_usage']);

    return ClientCardDataModel(
      primaryGoalTitle: _text(primaryGoal?['title'], fallback: '--'),
      primaryGoalSubtitle: _text(
        primaryGoal?['subtitle'],
        fallback: 'Program duration -- weeks',
      ),
      currentTrendStatus: _text(currentTrend?['status'], fallback: '--'),
      currentTrendMeta: _text(
        currentTrend?['meta'],
        fallback: 'Based on your current track status',
      ),
      lastActivityTime: _text(lastActivity?['time'], fallback: '--'),
      lastActivityMeta: _text(lastActivity?['meta'], fallback: 'Status: --'),
      consistencyScore: _text(consistency?['score'], fallback: '0%'),
      consistencyMeta:
          _text(consistency?['meta'], fallback: 'Habits adherence (Average)'),
      projectionUsed: _text(projection?['used'], fallback: '0/10'),
      projectionResetDays:
          _text(projection?['reset_days'], fallback: 'Next reset: --'),
    );
  }

  List<SummaryCardData> toSummaryCards() {
    return <SummaryCardData>[
      SummaryCardData(
        title: 'Primary Goal',
        value: primaryGoalTitle,
        subtitle: primaryGoalSubtitle,
      ),
      SummaryCardData(
        title: 'Current Trend',
        value: currentTrendStatus,
        subtitle: currentTrendMeta,
      ),
      SummaryCardData(
        title: 'Last Activity',
        value: lastActivityTime,
        subtitle: lastActivityMeta,
      ),
      SummaryCardData(
        title: 'Consistency Score',
        value: consistencyScore,
        subtitle: consistencyMeta,
      ),
    ];
  }

  SummaryCardData toProjectionCard() {
    return SummaryCardData(
      title: 'Projection Usage',
      value: projectionResetDays,
      subtitle: projectionUsed,
    );
  }

  static Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    return null;
  }

  static String _text(dynamic value, {required String fallback}) {
    final String text = (value ?? '').toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') {
      return fallback;
    }
    return text;
  }
}
