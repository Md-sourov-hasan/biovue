class SendReminderRequestModel {
  const SendReminderRequestModel({
    required this.clientId,
    required this.reminderType,
    required this.message,
    required this.inApp,
    required this.pushNotification,
  });

  final int clientId;
  final String reminderType;
  final String message;
  final bool inApp;
  final bool pushNotification;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'client_id': clientId,
      'reminder_type': reminderType,
      'message': message,
      'in_app': inApp,
      'push_notification': pushNotification,
    };
  }
}

class SendReminderResponseModel {
  const SendReminderResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  final bool success;
  final String message;
  final dynamic data;

  factory SendReminderResponseModel.fromJson(Map<String, dynamic> json) {
    final String message = (json['message'] ?? '').toString().trim();
    final dynamic rawSuccess = json['success'];
    final String status = (json['status'] ?? '').toString().trim().toLowerCase();

    bool isSuccess;
    if (rawSuccess is bool) {
      isSuccess = rawSuccess;
    } else if (rawSuccess is num) {
      isSuccess = rawSuccess != 0;
    } else if (rawSuccess is String) {
      final String normalized = rawSuccess.trim().toLowerCase();
      isSuccess =
          normalized == 'true' ||
          normalized == '1' ||
          normalized == 'success' ||
          normalized == 'ok';
    } else if (status.isNotEmpty) {
      isSuccess = status == 'success' || status == 'ok';
    } else {
      isSuccess = true;
    }

    return SendReminderResponseModel(
      success: isSuccess,
      message: message.isNotEmpty ? message : 'Reminder sent successfully',
      data: json['data'],
    );
  }
}
