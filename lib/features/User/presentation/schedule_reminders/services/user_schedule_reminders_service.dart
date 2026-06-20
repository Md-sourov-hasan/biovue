import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/User/presentation/schedule_reminders/models/user_checkin_model.dart';
import 'package:biovue/features/User/presentation/schedule_reminders/models/user_reminder_model.dart';

class UserScheduleRemindersService {
  final NetworkCaller _networkCaller = NetworkCaller();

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

  Future<List<UserCheckinItemModel>> fetchCheckins() async {
    final String? authHeader = _authorizationToken;
    if (authHeader == null) {
      debugPrint('UserScheduleRemindersService: No auth token found.');
      return [];
    }

    debugPrint('UserScheduleRemindersService: Requesting check-ins from ${ApiEndpoints.mySchedules}');
    final response = await _networkCaller.getRequest(
      ApiEndpoints.mySchedules,
      token: authHeader,
    );

    debugPrint('[API Response] GET ${ApiEndpoints.mySchedules}');
    debugPrint('Status Code: ${response.statusCode}');
    debugPrint('Response Body: ${jsonEncode(response.responseData)}');
    if (!response.isSuccess) {
      throw Exception(
        response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to fetch check-ins',
      );
    }

    final dynamic responseData = response.responseData;
    List<dynamic> rawList = [];
    if (responseData is Map<String, dynamic>) {
      final dynamic data = responseData['data'];
      if (data is List) {
        rawList = data;
      } else if (data is Map && data['data'] is List) {
        rawList = data['data'];
      }
    } else if (responseData is List) {
      rawList = responseData;
    }

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(UserCheckinItemModel.fromJson)
        .toList();
  }

  Future<List<UserReminderItemModel>> fetchReminders() async {
    final String? authHeader = _authorizationToken;
    if (authHeader == null) {
      debugPrint('UserScheduleRemindersService: No auth token found.');
      return [];
    }

    debugPrint('UserScheduleRemindersService: Requesting reminders from ${ApiEndpoints.myReminders}');
    final response = await _networkCaller.getRequest(
      ApiEndpoints.myReminders,
      token: authHeader,
    );

    debugPrint('[API Response] GET ${ApiEndpoints.myReminders}');
    debugPrint('Status Code: ${response.statusCode}');
    debugPrint('Response Body: ${jsonEncode(response.responseData)}');
    if (!response.isSuccess) {
      throw Exception(
        response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to fetch reminders',
      );
    }

    final dynamic responseData = response.responseData;
    List<dynamic> rawList = [];
    if (responseData is Map<String, dynamic>) {
      final dynamic data = responseData['data'];
      if (data is List) {
        rawList = data;
      } else if (data is Map && data['data'] is List) {
        rawList = data['data'];
      }
    } else if (responseData is List) {
      rawList = responseData;
    }

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(UserReminderItemModel.fromJson)
        .toList();
  }
}
