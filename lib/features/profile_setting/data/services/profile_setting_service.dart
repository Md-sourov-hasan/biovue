import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/profile_setting/data/profile_setting_models.dart';
import 'package:http/http.dart' as http;

class ProfileSettingService {
  ProfileSettingService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<ProfileSettingFetchResponseModel> fetchProfile() async {
    final String? token = _authorizationToken;
    if (token == null) {
      throw Exception('Please login again to load your profile');
    }

    final String? userId = StorageService.userId?.trim();
    final String profileUrl = userId != null && userId.isNotEmpty
        ? ApiEndpoints.getMyProfile(userId)
        : ApiEndpoints.profile;

    final response = await _networkCaller.getRequest(
      profileUrl,
      token: token,
    );

    if (!response.isSuccess) {
      throw Exception(
        _resolveErrorMessage(
          response.responseData,
          response.errorMessage,
          defaultMessage: 'Profile load failed',
        ),
      );
    }

    final Map<String, dynamic>? data =
        _extractProfileFetchPayload(response.responseData);
    if (data != null) {
      return ProfileSettingFetchResponseModel.fromJson(data);
    }

    return const ProfileSettingFetchResponseModel(
      status: true,
      message: 'Profile loaded successfully',
    );
  }

  Future<ProfileSettingUpdateResponseModel> updateProfile(
    ProfileSettingUpdateRequestModel request,
  ) async {
    final String? token = _authorizationToken;
    if (token == null) {
      throw Exception('Please login again to update your profile');
    }

    final response = request.hasImage
        ? await _networkCaller.multipartRequest(
            ApiEndpoints.profile,
            method: 'POST',
            token: token,
            headers: const <String, String>{'Accept': 'application/json'},
            fields: request.toMultipartFields(),
            files: await _buildFiles(request),
          )
        : await _networkCaller.postRequest(
            ApiEndpoints.profile,
            token: token,
            body: request.toJson(),
          );

    if (!response.isSuccess) {
      throw Exception(
        _resolveErrorMessage(
          response.responseData,
          response.errorMessage,
          defaultMessage: 'Profile update failed',
        ),
      );
    }

    final Map<String, dynamic>? data = _asStringKeyedMap(response.responseData);
    if (data != null) {
      return ProfileSettingUpdateResponseModel.fromJson(data);
    }

    return const ProfileSettingUpdateResponseModel(
      status: true,
      message: 'Profile updated successfully',
    );
  }

  Future<ChangePasswordResponseModel> changePassword(
    ChangePasswordRequestModel request,
  ) async {
    final String? token = _authorizationToken;
    if (token == null) {
      throw Exception('Please login again to change your password');
    }

    final response = await _networkCaller.postRequest(
      ApiEndpoints.changedPassword,
      token: token,
      body: request.toJson(),
    );

    if (!response.isSuccess) {
      throw Exception(
        _resolveErrorMessage(
          response.responseData,
          response.errorMessage,
          defaultMessage: 'Password change failed',
        ),
      );
    }

    final Map<String, dynamic>? data = _asStringKeyedMap(response.responseData);
    if (data != null) {
      return ChangePasswordResponseModel.fromJson(
        data,
      );
    }

    return const ChangePasswordResponseModel(
      status: true,
      message: 'Password changed successfully',
    );
  }

  Future<List<http.MultipartFile>?> _buildFiles(
    ProfileSettingUpdateRequestModel request,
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

  String _resolveErrorMessage(
    dynamic data,
    String fallback, {
    required String defaultMessage,
  }) {
    if (data is Map<String, dynamic>) {
      final dynamic apiMessage =
          data['message'] ?? data['error'] ?? data['detail'];
      if (apiMessage != null && apiMessage.toString().trim().isNotEmpty) {
        return apiMessage.toString().trim();
      }
    }

    return fallback.isNotEmpty ? fallback : defaultMessage;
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

Map<String, dynamic>? _extractProfileFetchPayload(dynamic value) {
  final Map<String, dynamic>? asMap = _asStringKeyedMap(value);
  if (asMap != null) {
    final dynamic data = asMap['data'];
    if (data is List && data.isNotEmpty) {
      return _asStringKeyedMap(data.first) ?? asMap;
    }
    return asMap;
  }

  if (value is List && value.isNotEmpty) {
    return _asStringKeyedMap(value.first);
  }

  return null;
}
