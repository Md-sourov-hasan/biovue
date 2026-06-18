import 'package:intl/intl.dart';

class AiObservedMetricsResponseModel {
  const AiObservedMetricsResponseModel({
    required this.status,
    required this.message,
    required this.items,
  });

  final String status;
  final String message;
  final List<AiObservedMetricModel> items;

  factory AiObservedMetricsResponseModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> list = _extractItems(json);

    return AiObservedMetricsResponseModel(
      status: (json['status'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      items: list
          .whereType<Map>()
          .map(
            (Map item) => AiObservedMetricModel.fromJson(
              item.map(
                (dynamic key, dynamic value) =>
                    MapEntry(key.toString(), value),
              ),
            ),
          )
          .toList(),
    );
  }

  static List<dynamic> _extractItems(Map<String, dynamic> json) {
    final dynamic directData =
        json['data'] ??
        json['items'] ??
        json['metrics'] ??
        json['observed_metrics'] ??
        json['ai_observed_metrics'];

    if (directData is List) {
      return directData;
    }

    if (directData is Map) {
      final Map<String, dynamic> dataMap = directData.map(
        (dynamic key, dynamic value) => MapEntry(key.toString(), value),
      );
      final dynamic nestedList =
          dataMap['data'] ??
          dataMap['items'] ??
          dataMap['metrics'] ??
          dataMap['observed_metrics'] ??
          dataMap['ai_observed_metrics'];
      if (nestedList is List) {
        return nestedList;
      }

      final dynamic nestedMap =
          dataMap['metrics'] ??
          dataMap['observed_metrics'] ??
          dataMap['ai_observed_metrics'];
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
      final String lowerKey = key.toLowerCase();
      if (ignoredRootKeys.contains(lowerKey)) {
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

class AiObservedMetricModel {
  const AiObservedMetricModel({
    required this.title,
    required this.value,
    required this.updated,
  });

  final String title;
  final String value;
  final String updated;

  factory AiObservedMetricModel.fromJson(Map<String, dynamic> json) {
    final String rawValue = _extractValue(json);
    final String rawUnit =
        (json['unit'] ?? json['value_unit'] ?? '').toString().trim();

    return AiObservedMetricModel(
      title: _normalizeTitle(
        json['title'] ??
            json['metric'] ??
            json['name'] ??
            json['label'] ??
            json['key'] ??
            json['type'],
      ),
      value: _composeValue(rawValue, rawUnit),
      updated: _normalizeUpdated(
        json['updated'] ??
            json['updated_at'] ??
            json['last_updated'] ??
            json['observed_at'] ??
            json['created_at'],
      ),
    );
  }

  static String _normalizeTitle(dynamic value) {
    final String text = (value ?? '').toString().trim();
    if (text.isEmpty) {
      return 'METRIC';
    }
    return text.replaceAll('_', ' ').toUpperCase();
  }

  static String _extractValue(Map<String, dynamic> json) {
    final dynamic value =
        json['value'] ??
        json['display_value'] ??
        json['current_value'] ??
        json['metric_value'] ??
        json['result'] ??
        json['status'];
    final String text = (value ?? '').toString().trim();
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

  static String _normalizeUpdated(dynamic value) {
    final String raw = (value ?? '').toString().trim();
    if (raw.isEmpty) {
      return 'Updated recently';
    }

    final DateTime? parsed = DateTime.tryParse(raw);
    if (parsed == null) {
      return raw;
    }

    final DateTime localTime = parsed.toLocal();
    final Duration diff = DateTime.now().difference(localTime);

    if (diff.inSeconds < 60) {
      return 'Updated just now';
    }
    if (diff.inMinutes < 60) {
      return 'Updated ${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return 'Updated ${diff.inHours}h ago';
    }
    if (diff.inDays < 7) {
      return 'Updated ${diff.inDays}d ago';
    }

    return 'Updated ${DateFormat('MMM d').format(localTime)}';
  }
}
