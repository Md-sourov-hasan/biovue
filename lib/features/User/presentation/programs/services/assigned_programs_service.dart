import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/User/presentation/programs/models/assigned_program_model.dart';

class AssignedProgramsService {
  final NetworkCaller _networkCaller = NetworkCaller();

  Future<List<AssignedProgramModel>> fetchAssignedPrograms() async {
    final String? token = StorageService.token;
    if (token == null) {
      return [];
    }

    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    final String authorizationToken =
        '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';

    final response = await _networkCaller.getRequest(
      ApiEndpoints.programSets,
      token: authorizationToken,
    );

    if (!response.isSuccess) {
      throw Exception(
        response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to fetch assigned programs',
      );
    }

    final dynamic responseData = response.responseData;
    List<dynamic> rawList = [];

    if (responseData is Map<String, dynamic>) {
      final dynamic data = responseData['data'];
      if (data is List) {
        rawList = data;
      } else if (data is Map && data['data'] is List) {
        rawList = data['data'];
      }
    } else if (responseData is List) {
      rawList = responseData;
    }

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(AssignedProgramModel.fromJson)
        .toList();
  }
}
