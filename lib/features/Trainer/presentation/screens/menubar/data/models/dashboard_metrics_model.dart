import 'package:intl/intl.dart';

class DashboardMetricsResponseModel {
  const DashboardMetricsResponseModel({
    required this.status,
    required this.message,
    required this.items,
  });

  final String status;
  final String message;
  final List<DashboardMetricModel> items;

  factory DashboardMetricsResponseModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> list = _extractItems(json);

    return DashboardMetricsResponseModel(
      status: (json['status'] ?? json['success'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      items: list
          .whereType<Map>()
          .map(
            (Map item) => DashboardMetricModel.fromJson(
              item.map(
                (dynamic key, dynamic value) => MapEntry(key.toString(), value),
              ),
            ),
          )
          .toList(),
    );
  }

  static List<dynamic> _extractItems(Map<String, dynamic> json) {
    final dynamic directData = json['data'] ??
        json['items'] ??
        json['metrics'] ??
        json['dashboard_metrics'] ??
        json['dashboardMetrics'];

    if (directData is List) {
      return directData;
    }

    if (directData is Map) {
      final Map<String, dynamic> dataMap = directData.map(
        (dynamic key, dynamic value) => MapEntry(key.toString(), value),
      );

      final dynamic nestedList = dataMap['data'] ??
          dataMap['items'] ??
          dataMap['metrics'] ??
          dataMap['dashboard_metrics'] ??
          dataMap['dashboardMetrics'];
      if (nestedList is List) {
        return nestedList;
      }

      final dynamic nestedMap = dataMap['metrics'] ??
          dataMap['dashboard_metrics'] ??
          dataMap['dashboardMetrics'];
      if (nestedMap is Map) {
        return _flattenMetricMap(
          nestedMap.map(
            (dynamic key, dynamic value) => MapEntry(key.toString(), value),
          ),
        );
      }

      return _flattenMetricMap(dataMap);
    }

    return _flattenMetricMap(json);
  }

  static List<Map<String, dynamic>> _flattenMetricMap(
    Map<String, dynamic> source,
  ) {
    if (source.isEmpty) {
      return <Map<String, dynamic>>[];
    }

    final List<Map<String, dynamic>> normalized = <Map<String, dynamic>>[];
    const Set<String> ignoredRootKeys = <String>{
      'status',
      'message',
      'success',
      'error',
      'code',
      'meta',
      'pagination',
      'data',
      'items',
    };

    source.forEach((String key, dynamic value) {
      if (ignoredRootKeys.contains(key.toLowerCase())) {
        return;
      }

      if (value is Map) {
        final Map<String, dynamic> mapValue = value.map(
          (dynamic mapKey, dynamic mapVal) =>
              MapEntry(mapKey.toString(), mapVal),
        );
        if (!mapValue.containsKey('title') &&
            !mapValue.containsKey('name') &&
            !mapValue.containsKey('metric') &&
            !mapValue.containsKey('label')) {
          mapValue['title'] = key;
        }
        normalized.add(mapValue);
        return;
      }

      if (value is String || value is num || value is bool) {
        normalized.add(<String, dynamic>{
          'title': key,
          'value': value,
        });
      }
    });

    return normalized;
  }
}

class DashboardMetricModel {
  const DashboardMetricModel({
    required this.title,
    required this.value,
    required this.tag,
    required this.iconName,
  });

  final String title;
  final String value;
  final String tag;
  final String iconName;

  factory DashboardMetricModel.fromJson(Map<String, dynamic> json) {
    final String rawTitle = _normalizeTitle(
      json['title'] ??
          json['metric'] ??
          json['name'] ??
          json['label'] ??
          json['key'] ??
          json['type'],
    );
    final String rawValue = _extractValue(json);
    final String rawUnit =
        (json['unit'] ?? json['value_unit'] ?? '').toString().trim();

    return DashboardMetricModel(
      title: rawTitle,
      value: _composeValue(rawValue, rawUnit),
      tag: _normalizeTag(
        json['tag'] ??
            json['badge'] ??
            json['status_label'] ??
            json['updated'] ??
            json['updated_at'] ??
            json['last_updated'],
      ),
      iconName: _resolveIconName(
        rawTitle,
        json['icon'] ?? json['icon_name'] ?? json['iconName'],
      ),
    );
  }

  static String _normalizeTitle(dynamic value) {
    final String text = (value ?? '').toString().trim();
    if (text.isEmpty) {
      return 'Metric';
    }

    return text
        .replaceAll('_', ' ')
        .split(' ')
        .where((String part) => part.trim().isNotEmpty)
        .map(
          (String part) =>
              part[0].toUpperCase() + part.substring(1).toLowerCase(),
        )
        .join(' ');
  }

  static String _extractValue(Map<String, dynamic> json) {
    final dynamic value = json['value'] ??
        json['display_value'] ??
        json['current_value'] ??
        json['metric_value'] ??
        json['result'] ??
        json['status'];
    if (value == null) {
      return '--';
    }
    if (value is num && value == 0) {
      return '0';
    }
    final String text = value.toString().trim();
    return text.isNotEmpty ? text : '--';
  }

  static String _composeValue(String value, String unit) {
    if (unit.isEmpty || value == '--') {
      return value;
    }

    if (value.contains(unit)) {
      return value;
    }

    if (unit == '%') {
      return '$value$unit';
    }

    return '$value $unit';
  }

  static String _normalizeTag(dynamic value) {
    final String raw = (value ?? '').toString().trim();
    if (raw.isEmpty) {
      return 'LIVE DATA';
    }

    final DateTime? parsed = DateTime.tryParse(raw);
    if (parsed == null) {
      return raw.toUpperCase();
    }

    final DateTime localTime = parsed.toLocal();
    final Duration diff = DateTime.now().difference(localTime);

    if (diff.inSeconds < 60) {
      return 'UPDATED JUST NOW';
    }
    if (diff.inMinutes < 60) {
      return 'UPDATED ${diff.inMinutes}M AGO';
    }
    if (diff.inHours < 24) {
      return 'UPDATED ${diff.inHours}H AGO';
    }
    if (diff.inDays < 7) {
      return 'UPDATED ${diff.inDays}D AGO';
    }

    return 'UPDATED ${DateFormat('MMM d').format(localTime).toUpperCase()}';
  }

  static String _resolveIconName(String title, dynamic explicitIcon) {
    final String icon = (explicitIcon ?? '').toString().trim();
    if (icon.isNotEmpty) {
      return icon;
    }

    final String normalized = title.toLowerCase();
    if (normalized.contains('weight') || normalized.contains('body')) {
      return 'balance';
    }
    if (normalized.contains('nutrition') ||
        normalized.contains('calorie') ||
        normalized.contains('protein') ||
        normalized.contains('carb') ||
        normalized.contains('fat')) {
      return 'restaurant';
    }
    if (normalized.contains('activity') ||
        normalized.contains('step') ||
        normalized.contains('workout') ||
        normalized.contains('movement')) {
      return 'directions_walk';
    }
    if (normalized.contains('sleep') || normalized.contains('rest')) {
      return 'bedtime';
    }
    if (normalized.contains('stress') || normalized.contains('mood')) {
      return 'sentiment_dissatisfied_rounded';
    }
    if (normalized.contains('hydration') || normalized.contains('water')) {
      return 'water_drop_outlined';
    }
    return 'analytics';
  }
}
