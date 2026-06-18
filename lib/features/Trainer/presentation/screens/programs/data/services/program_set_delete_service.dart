import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_set_delete_model.dart';

class ProgramSetDeleteService {
  ProgramSetDeleteService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<ProgramSetDeleteResponseModel> deleteProgramSet(
      int programSetId) async {
    final response = await _networkCaller.deleteRequest(
      ApiEndpoints.programSetById(programSetId),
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
        message.isNotEmpty ? message : 'Program delete failed',
      );
    }

    if (response.responseData is Map<String, dynamic>) {
      return ProgramSetDeleteResponseModel.fromJson(
        response.responseData as Map<String, dynamic>,
      );
    }

    return const ProgramSetDeleteResponseModel(
      status: true,
      message: 'Program deleted successfully',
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
