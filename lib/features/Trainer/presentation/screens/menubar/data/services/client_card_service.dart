import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/client_card_model.dart';

class ClientCardService {
  ClientCardService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<ClientCardResponseModel?> fetchClientCard(int userId) async {
    final response = await _networkCaller.getRequest(
      ApiEndpoints.getClient,
      token: _authorizationToken,
      queryParams: <String, dynamic>{
        'user_id': userId,
      },
    );

    if (!response.isSuccess) {
      return null;
    }

    if (response.responseData is Map<String, dynamic>) {
      return ClientCardResponseModel.fromJson(
        response.responseData as Map<String, dynamic>,
      );
    }

    return null;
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
