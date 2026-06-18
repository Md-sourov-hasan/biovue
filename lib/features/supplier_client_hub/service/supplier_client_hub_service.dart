import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/supplier_client_hub/model/supplier_client_hub_model.dart';

class SupplierClientHubService {
  SupplierClientHubService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<SupplierClientHubResponseModel> fetchClients() async {
    final String supplierId = (StorageService.userId ?? '').trim();
    if (supplierId.isEmpty) {
      throw Exception('Unable to identify supplier account');
    }

    final response = await _networkCaller.getRequest(
      ApiEndpoints.recommendSupplierClient(supplierId),
      token: _authorizationToken,
    );

    if (!response.isSuccess) {
      throw Exception(
        _resolveErrorMessage(response.responseData, response.errorMessage),
      );
    }

    if (response.responseData is Map<String, dynamic>) {
      SupplierClientHubResponseModel result =
          SupplierClientHubResponseModel.fromJson(
        response.responseData as Map<String, dynamic>,
      );

      if (!result.status && result.message.isNotEmpty) {
        throw Exception(result.message);
      }

      final List<SupplierClientHubItemModel> enrichedItems =
          await _enrichWithDirectoryClients(result.items);
      result = SupplierClientHubResponseModel(
        status: result.status,
        message: result.message,
        items: enrichedItems,
      );

      return result;
    }

    if (response.responseData is List) {
      final SupplierClientHubResponseModel result =
          SupplierClientHubResponseModel.fromJson(
        <String, dynamic>{'suggestions': response.responseData},
      );

      return SupplierClientHubResponseModel(
        status: result.status,
        message: result.message,
        items: await _enrichWithDirectoryClients(result.items),
      );
    }

    return const SupplierClientHubResponseModel(
      status: true,
      message: '',
      items: <SupplierClientHubItemModel>[],
    );
  }

  Future<List<SupplierClientHubItemModel>> _enrichWithDirectoryClients(
    List<SupplierClientHubItemModel> recommendations,
  ) async {
    if (recommendations.isEmpty) {
      return recommendations;
    }

    final String? token = _authorizationToken;
    if (token == null) {
      return recommendations;
    }

    try {
      final response = await _networkCaller.getRequest(
        ApiEndpoints.allUsersForSupplier,
        token: token,
      );

      if (!response.isSuccess) {
        return recommendations;
      }

      SupplierClientHubResponseModel directoryResponse;
      if (response.responseData is Map<String, dynamic>) {
        directoryResponse = SupplierClientHubResponseModel.fromJson(
          response.responseData as Map<String, dynamic>,
        );
      } else if (response.responseData is List) {
        directoryResponse = SupplierClientHubResponseModel.fromJson(
          <String, dynamic>{'data': response.responseData},
        );
      } else {
        return recommendations;
      }

      if (directoryResponse.items.isEmpty) {
        return recommendations;
      }

      final Map<String, SupplierClientHubItemModel> directoryMap =
          <String, SupplierClientHubItemModel>{
        for (final SupplierClientHubItemModel item in directoryResponse.items)
          if (item.id.trim().isNotEmpty) item.id.trim(): item,
      };

      return recommendations.map((SupplierClientHubItemModel recommendation) {
        final SupplierClientHubItemModel? directoryItem =
            directoryMap[recommendation.id.trim()];
        if (directoryItem == null) {
          return recommendation;
        }

        return recommendation.copyWith(
          name: recommendation.name.trim().isNotEmpty
              ? recommendation.name
              : directoryItem.name,
          email: recommendation.email.trim().isNotEmpty
              ? recommendation.email
              : directoryItem.email,
          dateLabel: recommendation.dateLabel.trim().toLowerCase() !=
                  'date unavailable'
              ? recommendation.dateLabel
              : directoryItem.dateLabel,
          badge: recommendation.badge.trim().isNotEmpty
              ? recommendation.badge
              : directoryItem.badge,
        );
      }).toList(growable: false);
    } catch (_) {
      return recommendations;
    }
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

    return fallback.isNotEmpty ? fallback : 'Client request failed';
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
