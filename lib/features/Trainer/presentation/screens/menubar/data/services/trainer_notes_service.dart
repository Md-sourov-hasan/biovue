import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/core/utils/logging/logger.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/trainer_notes_model.dart';

class TrainerNotesService {
  TrainerNotesService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<TrainerNotesResponse> fetchTrainerNotes(int userId) async {
    final response = await _networkCaller.getRequest(
      ApiEndpoints.getTrainerNotes(userId.toString()),
      token: _authorizationToken,
    );
    AppLoggerHelper.debug(
      'Trainer notes GET response: ${response.responseData}',
    );

    if (response.responseData is Map<String, dynamic>) {
      return TrainerNotesResponse.fromJson(
        response.responseData as Map<String, dynamic>,
      );
    }
    return const TrainerNotesResponse(success: false, notes: []);
  }

  Future<bool> submitTrainerNote({
    required int userId,
    required String note,
  }) async {
    final response = await _networkCaller.postRequest(
      ApiEndpoints.trainerNotes,
      token: _authorizationToken,
      body: {
        'user_id': userId,
        'note': note,
      },
    );
    AppLoggerHelper.debug(
      'Trainer notes POST response: ${response.responseData}',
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
      throw Exception(message.isNotEmpty ? message : 'Failed to save note');
    }
    return true;
  }

  Future<bool> deleteTrainerNote(int noteId) async {
    final response = await _networkCaller.deleteRequest(
      ApiEndpoints.deleteTrainerNoteById(noteId.toString()),
      token: _authorizationToken,
    );
    AppLoggerHelper.debug(
      'Trainer notes DELETE response: ${response.responseData}',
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
      throw Exception(message.isNotEmpty ? message : 'Failed to delete note');
    }
    return true;
  }

  String? get _authorizationToken {
    final String? token = StorageService.token;
    if (token == null || token.isEmpty) return null;
    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    if (tokenType.isEmpty) return 'Bearer $token';
    return '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';
  }
}
