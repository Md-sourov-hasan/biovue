class TrainerNote {
  final int id;
  final int userId;
  final int professionId;
  final String note;
  final String createdAt;
  final String updatedAt;
  final String professionName;

  const TrainerNote({
    required this.id,
    required this.userId,
    required this.professionId,
    required this.note,
    required this.createdAt,
    required this.updatedAt,
    required this.professionName,
  });

  factory TrainerNote.fromJson(Map<String, dynamic> json) {
    return TrainerNote(
      id: _toInt(json['id']),
      userId: _toInt(json['user_id']),
      professionId: _toInt(json['profession_id']),
      note: (json['note'] ?? '').toString(),
      createdAt: (json['created_at'] ?? '').toString(),
      updatedAt: (json['updated_at'] ?? '').toString(),
      professionName: (json['profession_name'] ?? '').toString(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse((value ?? '').toString()) ?? 0;
  }
}

class TrainerNotesResponse {
  final bool success;
  final List<TrainerNote> notes;

  const TrainerNotesResponse({
    required this.success,
    required this.notes,
  });

  factory TrainerNotesResponse.fromJson(Map<String, dynamic> json) {
    final dynamic data = json['data'];
    final List<TrainerNote> notes = data is List
        ? data
            .whereType<Map>()
            .map((item) =>
                TrainerNote.fromJson(Map<String, dynamic>.from(item)))
            .toList()
        : <TrainerNote>[];
    return TrainerNotesResponse(
      success: json['success'] == true,
      notes: notes,
    );
  }
}
