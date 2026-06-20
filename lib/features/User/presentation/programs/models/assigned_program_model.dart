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
    return AssignedProgramModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? 'Untitled Program',
      goal: json['primary_goal']?.toString() ??
          json['goal']?.toString() ??
          'General Wellness',
      intensity: json['target_intensity']?.toString() ??
          json['intensity']?.toString() ??
          'Moderate',
      duration: int.tryParse(json['duration']?.toString() ?? '') ?? 0,
      trainerName: json['trainer_name']?.toString() ?? 'Trainer User',
      assignedOn: DateTime.tryParse(
            json['created_at']?.toString() ??
                json['updated_at']?.toString() ??
                '',
          ) ??
          DateTime.now(),
    );
  }
}
