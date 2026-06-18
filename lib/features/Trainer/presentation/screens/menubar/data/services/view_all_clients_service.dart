import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/view_all_clients_model.dart';

class ViewAllClientsService {
  ViewAllClientsService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<ViewAllClientsResponseModel> fetchClients() async {
    final response = await _networkCaller.getRequest(
      ApiEndpoints.allClients,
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

      throw Exception(message.isNotEmpty ? message : 'Clients fetch failed');
    }

    if (response.responseData is Map<String, dynamic>) {
      return ViewAllClientsResponseModel.fromJson(
        response.responseData as Map<String, dynamic>,
      );
    }

    if (response.responseData is List) {
      return ViewAllClientsResponseModel.fromJson(
        <String, dynamic>{'data': response.responseData},
      );
    }

    return const ViewAllClientsResponseModel(
      status: 'success',
      message: 'No clients found.',
      items: <ClientModel>[],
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
