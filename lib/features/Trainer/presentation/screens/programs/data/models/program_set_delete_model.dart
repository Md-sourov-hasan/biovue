class ProgramSetDeleteResponseModel {
  const ProgramSetDeleteResponseModel({
    required this.status,
    required this.message,
  });

  final bool status;
  final String message;

  factory ProgramSetDeleteResponseModel.fromJson(Map<String, dynamic> json) {
    return ProgramSetDeleteResponseModel(
      status: _toBool(json['status'] ?? json['success']),
      message: (json['message'] ?? '').toString().trim(),
    );
  }
}

bool _toBool(dynamic value) {
  if (value is bool) {
    return value;
  }
  if (value is num) {
    return value != 0;
  }

  final String normalized = (value ?? '').toString().trim().toLowerCase();
  return normalized == 'true' ||
      normalized == '1' ||
      normalized == 'success' ||
      normalized == 'ok';
}
