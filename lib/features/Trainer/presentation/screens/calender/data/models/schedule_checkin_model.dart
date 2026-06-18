class ScheduleCheckinRequestModel {
  const ScheduleCheckinRequestModel({
    required this.clientId,
    required this.checkInType,
    required this.date,
    required this.time,
    required this.privateNote,
  });

  final int clientId;
  final String checkInType;
  final String date;
  final String time;
  final String privateNote;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'client_id': clientId,
      'check_in_type': checkInType,
      'date': date,
      'time': time,
      'private_note': privateNote,
    };
  }
}

class ScheduleCheckinResponseModel {
  const ScheduleCheckinResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  final bool success;
  final String message;
  final dynamic data;

  factory ScheduleCheckinResponseModel.fromJson(Map<String, dynamic> json) {
    return ScheduleCheckinResponseModel(
      success: json['success'] is bool ? json['success'] as bool : true,
      message: (json['message'] ?? 'Schedule check-in request successful')
          .toString(),
      data: json['data'],
    );
  }
}
