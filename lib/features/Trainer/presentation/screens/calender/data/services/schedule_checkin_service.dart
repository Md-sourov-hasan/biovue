import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/data/models/schedule_checkin_model.dart';
import 'package:flutter/foundation.dart';

class ScheduleCheckinService {
  ScheduleCheckinService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<ScheduleCheckinResponseModel> createScheduleCheckin(
    ScheduleCheckinRequestModel request,
  ) async {
    final response = await _networkCaller.postRequest(
      ApiEndpoints.scheduleCheckin,
      body: request.toJson(),
      token: _authorizationToken,
    );
    debugPrint('ScheduleCheckin raw response: ${response.responseData}');

    if (!response.isSuccess) {
      String message = response.errorMessage;
      final dynamic data = response.responseData;
      if (data is Map<String, dynamic>) {
        final dynamic apiMessage = data['message'] ?? data['error'];
        if (apiMessage != null && apiMessage.toString().trim().isNotEmpty) {
          message = apiMessage.toString();
        }
      }
      throw Exception(
        message.isNotEmpty ? message : 'Schedule check-in request failed',
      );
    }

    if (response.responseData is! Map<String, dynamic>) {
      return const ScheduleCheckinResponseModel(
        success: true,
        message: 'Schedule check-in request successful',
      );
    }

    final model = ScheduleCheckinResponseModel.fromJson(
      response.responseData as Map<String, dynamic>,
    );

    if (!model.success) {
      throw Exception(
        model.message.isNotEmpty ? model.message : 'Schedule check-in failed',
      );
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
