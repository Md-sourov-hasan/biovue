import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_set_create_model.dart';

class ProgramSetCreateService {
  ProgramSetCreateService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<ProgramSetCreateResponseModel> createProgramSet(
    ProgramSetCreateRequestModel request,
  ) async {
    final response = await _networkCaller.postRequest(
      ApiEndpoints.programSetspost,
      token: _authorizationToken,
      body: request.toJson(),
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
        message.isNotEmpty ? message : 'Program create failed',
      );
    }

    if (response.responseData is Map<String, dynamic>) {
      return ProgramSetCreateResponseModel.fromJson(
        response.responseData as Map<String, dynamic>,
      );
    }

    return const ProgramSetCreateResponseModel(
      status: true,
      message: 'Program created successfully',
      programId: null,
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
