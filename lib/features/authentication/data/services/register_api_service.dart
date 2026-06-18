import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';

import '../models/register_model.dart';

class RegisterApiService {
  RegisterApiService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<RegisterResponseModel> register(RegisterRequestModel request) async {
    final response = await _networkCaller.postRequest(
      ApiEndpoints.register,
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
      throw Exception(message.isNotEmpty ? message : 'Registration failed');
    }

    if (response.responseData is! Map<String, dynamic>) {
      throw Exception('Unexpected response format');
    }

    final model = RegisterResponseModel.fromJson(
      response.responseData as Map<String, dynamic>,
    );

    if (!model.success) {
      throw Exception(
        model.message.isNotEmpty ? model.message : 'Registration failed',
      );
    }

    return model;
  }
}
