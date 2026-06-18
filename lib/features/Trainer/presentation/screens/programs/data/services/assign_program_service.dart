import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/assign_program_model.dart';

class AssignProgramService {
  AssignProgramService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<AssignableClientsResponseModel> fetchClients() async {
    final response = await _networkCaller.getRequest(
      ApiEndpoints.individualClients,
      token: _authorizationToken,
    );

    if (!response.isSuccess) {
      throw Exception(_extractMessage(response.responseData, response.errorMessage));
    }

    if (response.responseData is Map<String, dynamic>) {
      final AssignableClientsResponseModel result =
          AssignableClientsResponseModel.fromJson(
        response.responseData as Map<String, dynamic>,
      );
      if (!result.status && result.message.isNotEmpty) {
        throw Exception(result.message);
      }
      return result;
    }

    if (response.responseData is List) {
      return AssignableClientsResponseModel.fromJson(
        <String, dynamic>{'status': true, 'data': response.responseData},
      );
    }

    return const AssignableClientsResponseModel(
      status: true,
      message: 'No clients found.',
      items: <AssignableClientModel>[],
    );
  }

  Future<AssignProgramUsersResponseModel> assignUsers(
    AssignProgramUsersRequestModel request,
  ) async {
    final response = await _networkCaller.postRequest(
      ApiEndpoints.assignProgramUsers,
      token: _authorizationToken,
      body: request.toJson(),
    );

    if (!response.isSuccess) {
      throw Exception(_extractMessage(response.responseData, response.errorMessage));
    }

    if (response.responseData is Map<String, dynamic>) {
      final AssignProgramUsersResponseModel result =
          AssignProgramUsersResponseModel.fromJson(
        response.responseData as Map<String, dynamic>,
      );
      if (!result.status && result.message.isNotEmpty) {
        throw Exception(result.message);
      }
      return result;
    }

    return const AssignProgramUsersResponseModel(
      status: true,
      message: 'Program assigned successfully.',
    );
  }

  String _extractMessage(dynamic data, String fallback) {
    if (data is Map<String, dynamic>) {
      final dynamic message = data['message'] ?? data['error'];
      if (message != null && message.toString().trim().isNotEmpty) {
        return message.toString();
      }
    }

    return fallback.isEmpty ? 'Request failed' : fallback;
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
