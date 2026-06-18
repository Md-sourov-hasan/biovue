import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/My_product_screen/data/my_product_models.dart';

class MyProductService {
  MyProductService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<MyProductListResponseModel> fetchProducts() async {
    final response = await _networkCaller.getRequest(
      ApiEndpoints.products,
      token: _authorizationToken,
    );

    if (!response.isSuccess) {
      throw Exception(
          _resolveErrorMessage(response.responseData, response.errorMessage));
    }

    final dynamic data = response.responseData;
    if (data is List) {
      return MyProductListResponseModel(
        status: true,
        message: '',
        items: data
            .map(_asStringKeyedMap)
            .whereType<Map<String, dynamic>>()
            .map(MyProductItemModel.fromJson)
            .where((MyProductItemModel item) => item.id.isNotEmpty)
            .toList(growable: false),
      );
    }

    final Map<String, dynamic>? json = _asStringKeyedMap(data);
    if (json != null) {
      return MyProductListResponseModel.fromJson(json);
    }

    return const MyProductListResponseModel(
      status: true,
      message: '',
      items: <MyProductItemModel>[],
    );
  }

  Future<MyProductUpdateResponseModel> updateProduct(
    String productId,
    MyProductUpdateRequestModel request,
  ) async {
    final String? token = _authorizationToken;
    if (token == null) {
      throw Exception('Please login again to update the product');
    }

    final response = await _networkCaller.multipartRequest(
      ApiEndpoints.productById(productId),
      method: 'POST',
      token: token,
      headers: const <String, String>{
        'Accept': 'application/json',
      },
      fields: request.toMultipartFields(),
    );

    if (!response.isSuccess) {
      throw Exception(
          _resolveErrorMessage(response.responseData, response.errorMessage));
    }

    final Map<String, dynamic>? json = _asStringKeyedMap(response.responseData);
    if (json != null) {
      return MyProductUpdateResponseModel.fromJson(json);
    }

    return const MyProductUpdateResponseModel(
      status: true,
      message: 'Product updated successfully',
    );
  }

  Future<MyProductStatusUpdateResponseModel> updateProductStatus(
    String productId,
    MyProductStatusUpdateRequestModel request,
  ) async {
    final String? token = _authorizationToken;
    if (token == null) {
      throw Exception('Please login again to update the product status');
    }

    final response = await _networkCaller.postRequest(
      ApiEndpoints.productStatusById(productId),
      token: token,
      body: request.toJson(),
    );

    if (!response.isSuccess) {
      throw Exception(
        _resolveErrorMessage(response.responseData, response.errorMessage),
      );
    }

    final Map<String, dynamic>? json = _asStringKeyedMap(response.responseData);
    if (json != null) {
      return MyProductStatusUpdateResponseModel.fromJson(json);
    }

    return const MyProductStatusUpdateResponseModel(
      status: true,
      message: 'Product status updated successfully',
    );
  }

  Future<MyProductDeleteResponseModel> deleteProduct(String productId) async {
    final String? token = _authorizationToken;
    if (token == null) {
      throw Exception('Please login again to delete the product');
    }

    final response = await _networkCaller.deleteRequest(
      ApiEndpoints.productById(productId),
      token: token,
    );

    if (!response.isSuccess) {
      throw Exception(
        _resolveErrorMessage(response.responseData, response.errorMessage),
      );
    }

    final Map<String, dynamic>? json = _asStringKeyedMap(response.responseData);
    if (json != null) {
      return MyProductDeleteResponseModel.fromJson(json);
    }

    return const MyProductDeleteResponseModel(
      status: true,
      message: 'Product deleted successfully',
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

  String _resolveErrorMessage(dynamic data, String fallback) {
    final Map<String, dynamic>? json = _asStringKeyedMap(data);
    final dynamic apiMessage =
        json?['message'] ?? json?['error'] ?? json?['detail'];
    if (apiMessage != null && apiMessage.toString().trim().isNotEmpty) {
      return apiMessage.toString().trim();
    }

    return fallback.isNotEmpty ? fallback : 'Product request failed';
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
