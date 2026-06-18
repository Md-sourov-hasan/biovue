import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/models/card_data_model.dart';

class CardDataApiService {
  CardDataApiService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<CardDataResponse> getCardData() async {
    final token = StorageService.token;
    if (token == null) {
      throw Exception('Authentication token not found. Please login again.');
    }

    final response = await _networkCaller.getRequest(
      ApiEndpoints.cardData,
      token: 'Bearer $token',
    );

    if (!response.isSuccess) {
      final message = response.errorMessage.isEmpty
          ? 'Failed to fetch card data'
          : response.errorMessage;
      throw Exception(message);
    }

    if (response.responseData is! Map<String, dynamic>) {
      throw Exception('Invalid card data response');
    }

    return CardDataResponse.fromJson(response.responseData as Map<String, dynamic>);
  }
}
