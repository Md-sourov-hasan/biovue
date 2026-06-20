import 'package:intl/intl.dart';

class AssignedProgramModel {
  final int id;
  final String name;
  final String goal;
  final String intensity;
  final int duration;
  final String trainerName;
  final DateTime assignedOn;

  AssignedProgramModel({
    required this.id,
    required this.name,
    required this.goal,
    required this.intensity,
    required this.duration,
    required this.trainerName,
    required this.assignedOn,
  });

  factory AssignedProgramModel.fromJson(Map<String, dynamic> json) {
    final int parsedId = int.tryParse(json['program_id']?.toString() ?? '') ??
        int.tryParse(json['id']?.toString() ?? '') ??
        0;

    final String parsedName = json['program_name']?.toString() ??
        json['name']?.toString() ??
        'Untitled Program';

    final String parsedGoal = json['primary_goal']?.toString() ??
        json['goal']?.toString() ??
        'General Wellness';

    final String parsedIntensity = json['target_intensity']?.toString() ??
        json['intensity']?.toString() ??
        'Moderate';

    final int parsedDuration = int.tryParse(json['duration']?.toString() ?? '') ?? 0;

    final String parsedTrainer = json['created_by']?.toString() ??
        json['trainer_name']?.toString() ??
        'Trainer User';

    DateTime parsedDate = DateTime.now();
    final String? assignedDateStr = json['assigned_date']?.toString();
    if (assignedDateStr != null && assignedDateStr.isNotEmpty) {
      try {
        parsedDate = DateFormat('MMM dd, yyyy').parse(assignedDateStr);
      } catch (_) {
        try {
          parsedDate = DateTime.parse(assignedDateStr);
        } catch (_) {}
      }
    } else {
      final String? rawDate = json['created_at']?.toString() ?? json['updated_at']?.toString();
      if (rawDate != null && rawDate.isNotEmpty) {
        try {
          parsedDate = DateTime.parse(rawDate);
        } catch (_) {}
      }
    }

    return AssignedProgramModel(
      id: parsedId,
      name: parsedName,
      goal: parsedGoal,
      intensity: parsedIntensity,
      duration: parsedDuration,
      trainerName: parsedTrainer,
      assignedOn: parsedDate,
    );
  }
}
