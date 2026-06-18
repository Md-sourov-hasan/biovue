import 'package:biovue/features/Landingpage/home/models/calender_activity.dart';
import 'package:intl/intl.dart';

class CalendarSchedulesResponseModel {
  const CalendarSchedulesResponseModel({
    required this.status,
    required this.message,
    required this.items,
  });

  final String status;
  final String message;
  final List<CalendarScheduleItemModel> items;

  factory CalendarSchedulesResponseModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> list = _extractItems(json);

    return CalendarSchedulesResponseModel(
      status: (json['status'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      items: list
          .whereType<Map>()
          .map(
            (Map item) => CalendarScheduleItemModel.fromJson(
              item.map(
                (dynamic key, dynamic value) => MapEntry(key.toString(), value),
              ),
            ),
          )
          .toList(),
    );
  }

  List<CalendarActivity> toCalendarActivities() {
    return items.map((CalendarScheduleItemModel item) {
      return item.toCalendarActivity();
    }).toList();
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
          dataMap['schedules'] ??
          dataMap['results'];
      if (nestedList is List) {
        return nestedList;
      }
    }

    final dynamic fallbackList =
        json['items'] ?? json['schedules'] ?? json['results'];
    if (fallbackList is List) {
      return fallbackList;
    }

    return <dynamic>[];
  }
}

class CalendarScheduleItemModel {
  const CalendarScheduleItemModel({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.checkInType,
    required this.status,
    required this.startAt,
  });

  final int id;
  final int clientId;
  final String clientName;
  final String checkInType;
  final String status;
  final DateTime startAt;

  factory CalendarScheduleItemModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> client = _asStringKeyedMap(json['client']);
    final DateTime startAt = _parseStartAt(
      json['schedule_date']?.toString(),
      json['schedule_time']?.toString(),
    );

    return CalendarScheduleItemModel(
      id: _toInt(json['id']),
      clientId: _toInt(json['client_id'] ?? client['id']),
      clientName: _normalizeClientName(client['name']),
      checkInType: _normalizeCheckinType(json['check_in_type']),
      status: _normalizeStatus(json['status']),
      startAt: startAt,
    );
  }

  CalendarActivity toCalendarActivity() {
    return CalendarActivity(
      title: checkInType,
      clientName: clientName,
      clientId: clientId > 0 ? clientId : null,
      type: 'Check-in',
      status: status,
      dateLabel: DateFormat('M/d/yy').format(startAt),
      timeLabel: DateFormat('h:mm a').format(startAt),
      startAt: startAt,
      avatarAsset: '',
    );
  }

  static Map<String, dynamic> _asStringKeyedMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map(
        (dynamic key, dynamic mapValue) => MapEntry(key.toString(), mapValue),
      );
    }
    return <String, dynamic>{};
  }

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  static String _normalizeClientName(dynamic value) {
    final String text = (value ?? '').toString().trim();
    return text.isNotEmpty ? text : 'Unknown Client';
  }

  static String _normalizeCheckinType(dynamic value) {
    final String text = (value ?? '').toString().trim();
    return text.isNotEmpty ? text : 'Check-in';
  }

  static String _normalizeStatus(dynamic value) {
    final String raw = (value ?? '').toString().trim().toLowerCase();
    switch (raw) {
      case 'missed':
        return 'Missed';
      case 'scheduled':
      case 'upcoming':
      case 'pending':
        return 'Upcoming';
      default:
        return 'Upcoming';
    }
  }

  static DateTime _parseStartAt(String? rawDate, String? rawTime) {
    final String date = (rawDate ?? '').trim();
    final String time = (rawTime ?? '').trim();

    if (date.isNotEmpty && time.isNotEmpty) {
      final List<DateFormat> dateTimeFormats = <DateFormat>[
        DateFormat('MM/dd/yy h:mm a'),
        DateFormat('M/d/yy h:mm a'),
        DateFormat('MM/dd/yyyy h:mm a'),
        DateFormat('M/d/yyyy h:mm a'),
        DateFormat('yyyy-MM-dd HH:mm:ss'),
        DateFormat('yyyy-MM-dd H:mm:ss'),
        DateFormat('yyyy-MM-dd HH:mm'),
        DateFormat('yyyy-MM-dd H:mm'),
        DateFormat('yyyy/MM/dd HH:mm:ss'),
        DateFormat('yyyy/MM/dd HH:mm'),
      ];

      final String source = '$date $time';
      for (final DateFormat formatter in dateTimeFormats) {
        try {
          return formatter.parseLoose(source);
        } catch (_) {
          continue;
        }
      }
    }

    if (date.isNotEmpty) {
      final List<DateFormat> dateOnlyFormats = <DateFormat>[
        DateFormat('yyyy-MM-dd'),
        DateFormat('yyyy/MM/dd'),
        DateFormat('MM/dd/yy'),
        DateFormat('M/d/yy'),
        DateFormat('MM/dd/yyyy'),
        DateFormat('M/d/yyyy'),
      ];

      for (final DateFormat formatter in dateOnlyFormats) {
        try {
          return formatter.parseLoose(date);
        } catch (_) {
          continue;
        }
      }

      try {
        return DateFormat('yyyy-MM-dd').parseLoose(date);
      } catch (_) {
        return DateTime.now();
      }
    }

    return DateTime.now();
  }
}
