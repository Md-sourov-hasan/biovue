import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/addnew_product_screen/data/addnew_product_model.dart';
import 'package:http/http.dart' as http;

class AddNewProductService {
  AddNewProductService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<AddNewProductResponseModel> createProduct(
    AddNewProductModel request,
  ) async {
    final String? token = _authorizationToken;
    if (token == null) {
      throw Exception('Please login again to create a product');
    }

    final response = await _networkCaller.multipartRequest(
      ApiEndpoints.products,
      method: 'POST',
      token: token,
      headers: const <String, String>{
        'Accept': 'application/json',
      },
      fields: request.toMultipartFields(),
      files: await _buildFiles(request),
    );

    if (!response.isSuccess) {
      String message = response.errorMessage;
      final Map<String, dynamic>? data = _asStringKeyedMap(response.responseData);
      if (data != null) {
        final dynamic apiMessage = data['message'] ?? data['error'] ?? data['detail'];
        if (apiMessage != null && apiMessage.toString().trim().isNotEmpty) {
          message = apiMessage.toString().trim();
        }
      }

      throw Exception(
        message.isNotEmpty ? message : 'Product create failed',
      );
    }

    final Map<String, dynamic>? data = _asStringKeyedMap(response.responseData);
    if (data != null) {
      return AddNewProductResponseModel.fromJson(data);
    }

    return const AddNewProductResponseModel(
      status: true,
      message: 'Product created successfully',
    );
  }

  Future<List<http.MultipartFile>?> _buildFiles(
    AddNewProductModel request,
  ) async {
    if (!request.hasImage) {
      return null;
    }

    return <http.MultipartFile>[
      await http.MultipartFile.fromPath('image', request.imagePath!.trim()),
    ];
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
