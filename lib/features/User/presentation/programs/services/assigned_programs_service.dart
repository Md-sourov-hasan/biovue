import 'package:flutter/foundation.dart';
import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/User/presentation/programs/models/assigned_program_model.dart';

class AssignedProgramsService {
  final NetworkCaller _networkCaller = NetworkCaller();

  Future<List<AssignedProgramModel>> fetchAssignedPrograms() async {
    final String? token = StorageService.token;
    if (token == null) {
      debugPrint('AssignedProgramsService: No token found in storage.');
      return [];
    }

    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    final String authorizationToken =
        '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';

    debugPrint('AssignedProgramsService: Requesting user-programs from ${ApiEndpoints.userPrograms}');
    final response = await _networkCaller.getRequest(
      ApiEndpoints.userPrograms,
      token: authorizationToken,
    );

    debugPrint('AssignedProgramsService: Response status code = ${response.statusCode}, isSuccess = ${response.isSuccess}');
    if (!response.isSuccess) {
      debugPrint('AssignedProgramsService Error: ${response.errorMessage}');
      throw Exception(
        response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to fetch assigned programs',
      );
    }

    final dynamic responseData = response.responseData;
    debugPrint('AssignedProgramsService: Response data = $responseData');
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
