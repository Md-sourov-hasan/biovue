import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:flutter/foundation.dart';

class PushNotificationService {
  PushNotificationService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<void> updateFcmToken({
    required String deviceToken,
    String? userId,
    String? deviceType,
  }) async {
    final String trimmedToken = deviceToken.trim();
    if (trimmedToken.isEmpty) {
      return;
    }

    final String resolvedUserId =
        (userId ?? StorageService.userId ?? '').trim();
    if (resolvedUserId.isEmpty) {
      throw Exception('User id not found. Please login again.');
    }

    final String? authorizationToken = _authorizationToken;
    if (authorizationToken == null) {
      throw Exception('Authentication token not found. Please login again.');
    }

    final response = await _networkCaller.postRequest(
      ApiEndpoints.pushNotification,
      token: authorizationToken,
      body: <String, dynamic>{
        'user_id': int.tryParse(resolvedUserId) ?? resolvedUserId,
        'device_token': trimmedToken,
        'device_type': deviceType ?? _defaultDeviceType,
      },
    );

    if (!response.isSuccess) {
      throw Exception(
        response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to update FCM token.',
      );
    }
  }

  String get _defaultDeviceType {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return 'ios';
      case TargetPlatform.android:
        return 'android';
      default:
        return 'unknown';
    }
  }

  String? get _authorizationToken {
    final String token = (StorageService.token ?? '').trim();
    if (token.isEmpty) {
      return null;
    }

    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    if (tokenType.isEmpty) {
      return 'Bearer $token';
    }

    return '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';
  }
}
