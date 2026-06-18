import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';

import 'dashboard_models.dart';

class DashboardService {
  DashboardService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<DashboardDataWrapper> getDashboardData() async {
    final response = await _networkCaller.getRequest(
      ApiEndpoints.supplierDashboard,
      token: _authorizationToken,
    );

    if (!response.isSuccess) {
      throw Exception(_resolveErrorMessage(response.responseData, response.errorMessage));
    }

    final Map<String, dynamic>? json = _asStringKeyedMap(response.responseData);
    if (json == null) {
      throw Exception('Invalid dashboard response');
    }

    final dynamic successValue = json['success'] ?? json['status'];
    if (successValue != null && !_toBool(successValue)) {
      throw Exception(_resolveErrorMessage(json, response.errorMessage));
    }

    return DashboardDataWrapper.fromJson(json);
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

  String _resolveErrorMessage(dynamic data, String fallback) {
    final Map<String, dynamic>? json = _asStringKeyedMap(data);
    final dynamic apiMessage =
        json?['message'] ?? json?['error'] ?? json?['detail'];

    if (apiMessage != null && apiMessage.toString().trim().isNotEmpty) {
      return apiMessage.toString().trim();
    }

    return fallback.isNotEmpty ? fallback : 'Dashboard request failed';
  }
}

Map<String, dynamic>? _asStringKeyedMap(dynamic value) {
  if (value is Map<String, dynamic>) {
    return value;
  }

  if (value is Map) {
    return value.map(
      (dynamic key, dynamic mapValue) => MapEntry(key.toString(), mapValue),
    );
  }

  return null;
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
