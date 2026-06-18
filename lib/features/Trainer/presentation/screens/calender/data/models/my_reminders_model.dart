import 'package:biovue/features/Landingpage/home/models/calender_activity.dart';
import 'package:intl/intl.dart';

class MyRemindersResponseModel {
  const MyRemindersResponseModel({
    required this.status,
    required this.message,
    required this.items,
  });

  final String status;
  final String message;
  final List<MyReminderItemModel> items;

  factory MyRemindersResponseModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> list = _extractItems(json);

    return MyRemindersResponseModel(
      status: (json['status'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      items: list
          .whereType<Map>()
          .map(
            (Map item) => MyReminderItemModel.fromJson(
              item.map(
                (dynamic key, dynamic value) => MapEntry(key.toString(), value),
              ),
            ),
          )
          .toList(),
    );
  }

  List<CalendarActivity> toCalendarActivities() {
    return items
        .map((MyReminderItemModel item) => item.toCalendarActivity())
        .toList();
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
          dataMap['reminders'] ??
          dataMap['results'];
      if (nestedList is List) {
        return nestedList;
      }
    }

    final dynamic fallbackList =
        json['items'] ?? json['reminders'] ?? json['results'];
    if (fallbackList is List) {
      return fallbackList;
    }

    return <dynamic>[];
  }
}

class MyReminderItemModel {
  const MyReminderItemModel({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.reminderType,
    required this.status,
    required this.startAt,
  });

  final int id;
  final int clientId;
  final String clientName;
  final String reminderType;
  final String status;
  final DateTime startAt;

  factory MyReminderItemModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> client = _asStringKeyedMap(json['client']);
    return MyReminderItemModel(
      id: _toInt(json['id']),
      clientId: _toInt(json['client_id'] ?? client['id']),
      clientName: _normalizeClientName(
        client['name'] ?? json['client_name'] ?? json['name'],
      ),
      reminderType: _normalizeReminderType(
        json['reminder_type'] ?? json['type'],
      ),
      status: _normalizeStatus(json['status']),
      startAt: _parseStartAt(json),
    );
  }

  CalendarActivity toCalendarActivity() {
    return CalendarActivity(
      title: '$reminderType Reminder',
      clientName: clientName,
      clientId: clientId > 0 ? clientId : null,
      type: 'Reminder',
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
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static String _normalizeClientName(dynamic value) {
    final String text = (value ?? '').toString().trim();
    return text.isNotEmpty ? text : 'Unknown Client';
  }

  static String _normalizeReminderType(dynamic value) {
    final String raw = (value ?? '').toString().trim().toLowerCase();
    if (raw.isEmpty) return 'Reminder';
    return raw[0].toUpperCase() + raw.substring(1);
  }

  static String _normalizeStatus(dynamic value) {
    final String raw = (value ?? '').toString().trim().toLowerCase();
    switch (raw) {
      case 'missed':
      case 'failed':
        return 'Missed';
      case 'upcoming':
      case 'scheduled':
      case 'pending':
      case 'sent':
      case 'delivered':
      case 'completed':
        return 'Upcoming';
      default:
        return 'Upcoming';
    }
  }

  static DateTime _parseStartAt(Map<String, dynamic> json) {
    final List<String> candidates = <String>[
      (json['scheduled_at'] ?? '').toString().trim(),
      (json['send_at'] ?? '').toString().trim(),
      (json['created_at'] ?? '').toString().trim(),
    ];

    final String rawDate =
        (json['reminder_date'] ?? json['date'] ?? '').toString().trim();
    final String rawTime =
        (json['reminder_time'] ?? json['time'] ?? '').toString().trim();
    if (rawDate.isNotEmpty && rawTime.isNotEmpty) {
      candidates.insert(0, '$rawDate $rawTime');
    }

    for (final String value in candidates) {
      if (value.isEmpty) continue;

      final DateTime? parsed = DateTime.tryParse(value);
      if (parsed != null) {
        return parsed.toLocal();
      }

      final List<DateFormat> formats = <DateFormat>[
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
        DateFormat('yyyy-MM-dd'),
        DateFormat('MM/dd/yy'),
        DateFormat('M/d/yy'),
        DateFormat('MM/dd/yyyy'),
        DateFormat('M/d/yyyy'),
      ];

      for (final DateFormat formatter in formats) {
        try {
          return formatter.parseLoose(value);
        } catch (_) {
          continue;
        }
      }
    }

    return DateTime.now();
  }
}
