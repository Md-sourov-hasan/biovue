import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/User/presentation/insights/models/insights_model.dart';

class InsightsApiService {
  InsightsApiService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<InsightsViewModel> getInsights() async {
    final token = StorageService.token;
    if (token == null || token.trim().isEmpty) {
      throw Exception('Authentication token not found. Please login again.');
    }

    final response = await _networkCaller.getRequest(
      ApiEndpoints.insights,
      token: 'Bearer $token',
      headers: const {'ngrok-skip-browser-warning': 'true'},
    );

    if (!response.isSuccess) {
      final status = response.statusCode;
      final message = response.errorMessage.trim().isNotEmpty
          ? response.errorMessage
          : 'Failed to fetch insights';
      throw Exception('API Error ($status): $message');
    }

    final dynamic body = response.responseData;
    if (body is! Map) {
      throw Exception('Invalid response format');
    }

    final Map<String, dynamic> json =
        body.map((key, value) => MapEntry(key.toString(), value));
    return InsightsViewModel.fromApiJson(json);
  }

  Future<FutureInsightsViewModel> getFutureInsights() async {
    final token = StorageService.token;
    if (token == null || token.trim().isEmpty) {
      throw Exception('Authentication token not found. Please login again.');
    }

    final response = await _networkCaller.getRequest(
      ApiEndpoints.futureInsights,
      token: 'Bearer $token',
      headers: const {'ngrok-skip-browser-warning': 'true'},
    );

    if (!response.isSuccess) {
      final status = response.statusCode;
      final message = response.errorMessage.trim().isNotEmpty
          ? response.errorMessage
          : 'Failed to fetch future insights';
      throw Exception('API Error ($status): $message');
    }

    final dynamic body = response.responseData;
    if (body is! Map) {
      throw Exception('Invalid response format');
    }

    final Map<String, dynamic> json =
        body.map((key, value) => MapEntry(key.toString(), value));
    return FutureInsightsViewModel.fromApiJson(json);
  }
}

