import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/ai_observed_metrics_model.dart';
import 'package:flutter/material.dart';

class AiObservedMetricsService {
  AiObservedMetricsService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<AiObservedMetricsResponseModel> fetchAiObservedMetrics() async {
    final response = await _networkCaller.getRequest(
      ApiEndpoints.aiObservedMetrics,
      token: _authorizationToken,
    );
    debugPrint('AI observed metrics status: ${response.statusCode}');
    debugPrint('AI observed metrics body: ${response.responseData}');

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
        message.isNotEmpty ? message : 'AI observed metrics fetch failed',
      );
    }

    if (response.responseData is! Map<String, dynamic>) {
      return const AiObservedMetricsResponseModel(
        status: 'success',
        message: 'No observed metrics found.',
        items: <AiObservedMetricModel>[],
      );
    }

    return AiObservedMetricsResponseModel.fromJson(
      response.responseData as Map<String, dynamic>,
    );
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
