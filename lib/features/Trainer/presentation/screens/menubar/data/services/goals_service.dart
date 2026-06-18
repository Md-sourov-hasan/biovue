import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/core/utils/logging/logger.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/goals_model.dart';

class GoalsService {
  GoalsService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<GoalsResponseModel?> fetchGoals(int userId) async {
    final response = await _networkCaller.getRequest(
      ApiEndpoints.goalsByUserId(userId.toString()),
      token: _authorizationToken,
    );
    AppLoggerHelper.debug('Goals GET response: ${response.responseData}');

    if (!response.isSuccess) {
      return null;
    }

    if (response.responseData is Map<String, dynamic>) {
      return GoalsResponseModel.fromJson(
        response.responseData as Map<String, dynamic>,
      );
    }

    return null;
  }

  Future<GoalsResponseModel> submitGoals(GoalsRequestModel request) async {
    final response = await _networkCaller.postRequest(
      ApiEndpoints.goals,
      token: _authorizationToken,
      body: request.toJson(),
    );
    AppLoggerHelper.debug('Goals POST response: ${response.responseData}');

    if (!response.isSuccess) {
      String message = response.errorMessage;
      final dynamic data = response.responseData;
      if (data is Map<String, dynamic>) {
        final dynamic apiMessage = data['message'] ?? data['error'];
        if (apiMessage != null && apiMessage.toString().trim().isNotEmpty) {
          message = apiMessage.toString();
        }
      }
      throw Exception(message.isNotEmpty ? message : 'Goals save failed');
    }

    if (response.responseData is Map<String, dynamic>) {
      return GoalsResponseModel.fromJson(
        response.responseData as Map<String, dynamic>,
      );
    }

    return const GoalsResponseModel(
      success: true,
      message: 'Goals saved successfully',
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
