import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';

import '../models/reset_password_model.dart';

class ResetPasswordApiService {
  ResetPasswordApiService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<ResetPasswordResponseModel> resetPassword(
    ResetPasswordRequestModel request,
  ) async {
    final response = await _networkCaller.postRequest(
      ApiEndpoints.resetPassword,
      body: request.toJson(),
    );

    if (!response.isSuccess) {
      String message = response.errorMessage;
      final dynamic data = response.responseData;
      if (data is Map<String, dynamic>) {
        final dynamic apiMessage = data['message'];
        if (apiMessage != null && apiMessage.toString().trim().isNotEmpty) {
          message = apiMessage.toString();
        }
      }
      throw Exception(message.isNotEmpty ? message : 'Reset password failed');
    }

    if (response.responseData is! Map<String, dynamic>) {
      throw Exception('Unexpected response format');
    }

    final model = ResetPasswordResponseModel.fromJson(
      response.responseData as Map<String, dynamic>,
    );

    if (!model.success) {
      throw Exception(
          model.message.isNotEmpty ? model.message : 'Reset password failed');
    }

    return model;
  }
}
