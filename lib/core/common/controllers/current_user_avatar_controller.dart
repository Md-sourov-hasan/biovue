import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:get/get.dart';

class CurrentUserAvatarController extends GetxController {
  CurrentUserAvatarController({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  final RxnString imageUrl = RxnString();
  final RxBool isLoading = false.obs;

  bool _hasFetched = false;

  @override
  void onInit() {
    super.onInit();
    fetchProfileImage();
  }

  Future<void> fetchProfileImage({bool force = false}) async {
    if (isLoading.value || (_hasFetched && !force)) {
      return;
    }

    final String userId = (StorageService.userId ?? '').trim();
    final String? authorizationToken = _authorizationToken;
    if (userId.isEmpty || authorizationToken == null) {
      return;
    }

    isLoading.value = true;

    try {
      final response = await _networkCaller.getRequest(
        ApiEndpoints.getMyProfile(userId),
        token: authorizationToken,
      );

      if (!response.isSuccess) {
        return;
      }

      final String? resolvedImageUrl =
          _extractProfileImageUrl(response.responseData);
      if (resolvedImageUrl != null) {
        imageUrl.value = resolvedImageUrl;
      }
    } finally {
      _hasFetched = true;
      isLoading.value = false;
    }
  }

  void updateImageUrl(String? value) {
    final String normalized = (value ?? '').trim();
    imageUrl.value = normalized.isEmpty ? null : normalized;
    _hasFetched = true;
  }

  String? get _authorizationToken {
    final String token = (StorageService.token ?? '').trim();
    if (token.isEmpty) {
      return null;
    }

    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    if (tokenType.isEmpty) {
      return 'Bearer $token';
    }

    return '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';
  }

  String? _extractProfileImageUrl(dynamic responseData) {
    final Map<String, dynamic>? rootMap = _asStringKeyedMap(responseData);
    if (rootMap == null) {
      return null;
    }

    final Map<String, dynamic>? dataMap = _asStringKeyedMap(rootMap['data']);
    final Map<String, dynamic>? profileMap =
        _asStringKeyedMap(dataMap?['profile']);

    final List<dynamic> candidates = <dynamic>[
      profileMap?['image'],
      profileMap?['current_image'],
      dataMap?['image_url'],
      rootMap['image_url'],
    ];

    for (final dynamic candidate in candidates) {
      final String value = (candidate ?? '').toString().trim();
      if (value.isNotEmpty && value.toLowerCase() != 'null') {
        return value;
      }
    }

    return null;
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
}
