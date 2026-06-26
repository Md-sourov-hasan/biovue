import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/dashboard_metrics_model.dart';

class DashboardMetricsService {
  DashboardMetricsService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<DashboardMetricsResponseModel> fetchDashboardMetrics(
    int userId,
  ) async {
    final String endpoint = userId > 0
        ? ApiEndpoints.dashboardMetricsByUserId(userId.toString())
        : ApiEndpoints.dashboardMetrics;
    final response = await _networkCaller.getRequest(
      endpoint,
      token: _authorizationToken,
    );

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
        message.isNotEmpty ? message : 'Dashboard metrics fetch failed',
      );
    }

    if (response.responseData is! Map<String, dynamic>) {
      if (response.responseData is List) {
        return DashboardMetricsResponseModel.fromJson(
          <String, dynamic>{'data': response.responseData},
        );
      }

      return const DashboardMetricsResponseModel(
        status: 'success',
        message: 'No dashboard metrics found.',
        items: <DashboardMetricModel>[],
      );
    }

    return DashboardMetricsResponseModel.fromJson(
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
