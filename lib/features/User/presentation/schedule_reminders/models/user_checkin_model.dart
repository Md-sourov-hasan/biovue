import 'package:intl/intl.dart';

class UserCheckinItemModel {
  final int id;
  final String checkInType;
  final String status;
  final DateTime startAt;
  final String scheduledBy;

  UserCheckinItemModel({
    required this.id,
    required this.checkInType,
    required this.status,
    required this.startAt,
    required this.scheduledBy,
  });

  factory UserCheckinItemModel.fromJson(Map<String, dynamic> json) {
    final DateTime startAt = _parseStartAt(
      json['schedule_date']?.toString(),
      json['schedule_time']?.toString(),
    );

    final dynamic creator = json['scheduled_by'] ?? json['creator'] ?? json['trainer'] ?? json['client'];
    String parsedScheduledBy = 'Individual User';
    if (creator is Map) {
      parsedScheduledBy = creator['name']?.toString() ?? 'Individual User';
    } else if (creator is String && creator.isNotEmpty) {
      parsedScheduledBy = creator;
    } else if (json['scheduled_by_name'] != null) {
      parsedScheduledBy = json['scheduled_by_name'].toString();
    }

    String parsedStatus = json['status']?.toString() ?? 'Scheduled';
    if (parsedStatus.isNotEmpty) {
      parsedStatus = parsedStatus[0].toUpperCase() + parsedStatus.substring(1);
    }

    return UserCheckinItemModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      checkInType: json['check_in_type']?.toString() ?? 'Check-in',
      status: parsedStatus,
      startAt: startAt,
      scheduledBy: parsedScheduledBy,
    );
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
    }

    return DateTime.now();
  }
}
