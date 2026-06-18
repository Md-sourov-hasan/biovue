import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/supplier_match_suggestion/model/supplier_match_suggestion_model.dart';

class SupplierMatchSuggestionService {
  SupplierMatchSuggestionService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<SupplierMatchSuggestionResponseModel> fetchMatches({
    required String userId,
    required String supplierId,
  }) async {
    final String normalizedUserId = userId.trim();
    final String normalizedSupplierId = supplierId.trim();

    final response = await _networkCaller.getRequest(
      ApiEndpoints.recommendSupplierClientMatch,
      token: _authorizationToken,
      queryParams: <String, dynamic>{
        'user_id': normalizedUserId,
        'supplier_id': normalizedSupplierId,
      },
    );

    if (response.statusCode == 404) {
      final String message = _resolveErrorMessage(
        response.responseData,
        response.errorMessage,
      );

      return SupplierMatchSuggestionResponseModel(
        status: true,
        message: message,
        userId: normalizedUserId,
        supplierId: normalizedSupplierId,
        supplierName: '',
        matchedProducts: const <SupplierMatchSuggestionItemModel>[],
        recommendationSummary: '',
        profileCompleteness: 0,
        completenessWarning: message,
        totalProductsAnalysed: 0,
        matchQuality: '',
      );
    }

    if (!response.isSuccess) {
      throw Exception(
        _resolveErrorMessage(response.responseData, response.errorMessage),
      );
    }

    final Map<String, dynamic>? json = _asStringKeyedMap(response.responseData);
    if (json == null) {
      throw Exception('Invalid match response');
    }

    final SupplierMatchSuggestionResponseModel result =
        SupplierMatchSuggestionResponseModel.fromJson(json);

    if (!result.status) {
      throw Exception(
        result.message.isNotEmpty ? result.message : 'Unable to load matches',
      );
    }

    return result;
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

  String _resolveErrorMessage(dynamic data, String fallback) {
    final Map<String, dynamic>? json = _asStringKeyedMap(data);
    final dynamic apiMessage =
        json?['message'] ?? json?['error'] ?? json?['detail'];
    if (apiMessage != null && apiMessage.toString().trim().isNotEmpty) {
      return apiMessage.toString().trim();
    }

    return fallback.isNotEmpty ? fallback : 'Find match request failed';
  }
}

Map<String, dynamic>? _asStringKeyedMap(dynamic value) {
  if (value is Map<String, dynamic>) {
    return value;
  }

  if (value is Map) {
    return value.map(
      (dynamic key, dynamic mapValue) => MapEntry(key.toString(), mapValue),
    );
  }

  return null;
}
