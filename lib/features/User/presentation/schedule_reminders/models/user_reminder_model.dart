import 'package:intl/intl.dart';

class UserReminderItemModel {
  final int id;
  final String category;
  final String message;
  final DateTime startAt;

  UserReminderItemModel({
    required this.id,
    required this.category,
    required this.message,
    required this.startAt,
  });

  factory UserReminderItemModel.fromJson(Map<String, dynamic> json) {
    return UserReminderItemModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      category: json['reminder_type']?.toString() ??
          json['category']?.toString() ??
          'MOTIVATION',
      message: json['message']?.toString() ?? json['note']?.toString() ?? '',
      startAt: _parseStartAt(json),
    );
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
