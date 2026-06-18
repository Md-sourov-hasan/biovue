import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/data/models/send_reminder_model.dart';
import 'package:flutter/foundation.dart';

class SendReminderService {
  SendReminderService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<SendReminderResponseModel> sendReminder(
    SendReminderRequestModel request,
  ) async {
    final response = await _networkCaller.postRequest(
      ApiEndpoints.sendReminder,
      body: request.toJson(),
      token: _authorizationToken,
    );
    debugPrint('SendReminder raw response: ${response.responseData}');

    if (!response.isSuccess) {
      String message = response.errorMessage;
      final dynamic data = response.responseData;
      if (data is Map<String, dynamic>) {
        final dynamic apiMessage = data['message'] ?? data['error'];
        if (apiMessage != null && apiMessage.toString().trim().isNotEmpty) {
          message = apiMessage.toString();
        }
      }
      throw Exception(message.isNotEmpty ? message : 'Send reminder failed');
    }

    if (response.responseData is! Map<String, dynamic>) {
      return const SendReminderResponseModel(
        success: true,
        message: 'Reminder sent successfully',
      );
    }

    final SendReminderResponseModel model = SendReminderResponseModel.fromJson(
      response.responseData as Map<String, dynamic>,
    );

    if (!model.success) {
      throw Exception(model.message.isNotEmpty ? model.message : 'Send reminder failed');
    }

    return model;
  }

  String? get _authorizationToken {
    final String? token = StorageService.token;
    if (token == null || token.isEmpty) {
      return null;
    }

    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    if (tokenType.isEmpty) {
      return 'Bearer $token';
    }

    return '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';
  }
}
