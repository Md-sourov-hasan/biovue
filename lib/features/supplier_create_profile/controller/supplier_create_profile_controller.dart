import 'dart:io';

import 'package:biovue/core/common/controllers/current_user_avatar_controller.dart';
import 'package:biovue/core/core.dart';
import 'package:biovue/core/services/app_flow_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class SupplierCreateProfileController extends GetxController {
  final ImagePicker _picker = ImagePicker();
  final NetworkCaller _networkCaller = NetworkCaller();

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController businessLocationController =
      TextEditingController();
  final TextEditingController zipcodeController = TextEditingController();

  final Rxn<File> selectedProfileImage = Rxn<File>();
  final RxString profileImageUrl = ''.obs;
  final RxBool isLoadingProfile = false.obs;
  final RxBool isSaving = false.obs;
  final RxnString selectedProfServiceType = RxnString();

  List<String> get profServiceTypeOptions => const <String>[
        'Local',
        'Remote',
        'Both',
      ];

  String get fullName => fullNameController.text.trim();
  String get businessLocation => businessLocationController.text.trim();
  String get zipcode => zipcodeController.text.trim();

  @override
  void onInit() {
    super.onInit();
    loadMyProfile();
  }

  Future<void> pickProfileImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1800,
      );
      if (image == null) return;

      final File file = File(image.path);
      final int fileSize = await file.length();
      if (fileSize > 2 * 1024 * 1024) {
        EasyLoading.showError('Please select an image smaller than 2MB.');
        return;
      }

      selectedProfileImage.value = file;
    } catch (_) {
      EasyLoading.showError('Unable to pick image. Please try again.');
    }
  }

  Future<void> loadMyProfile() async {
    final String userId = (StorageService.userId ?? '').trim();
    final String? token = _authorizationToken;
    if (userId.isEmpty || token == null) {
      return;
    }

    isLoadingProfile.value = true;
    final ResponseData response = await _networkCaller.getRequest(
      ApiEndpoints.getMyProfile(userId),
      token: token,
    );
    isLoadingProfile.value = false;

    if (!response.isSuccess) {
      return;
    }

    final Map<String, dynamic>? root = _asStringKeyedMap(response.responseData);
    final Map<String, dynamic>? data = _asStringKeyedMap(root?['data'] ?? root);
    if (data == null) {
      return;
    }

    final Map<String, dynamic>? user = _asStringKeyedMap(data['user']);
    final Map<String, dynamic>? profile = _asStringKeyedMap(data['profile']);

    final String resolvedName = _firstNonEmptyString(<dynamic>[
      user?['name'],
      data['name'],
      fullNameController.text,
    ]);
    if (resolvedName.isNotEmpty) {
      fullNameController.text = resolvedName;
    }

    final String resolvedLocation = _firstNonEmptyString(<dynamic>[
      profile?['location'],
      data['location'],
      businessLocationController.text,
    ]);
    if (resolvedLocation.isNotEmpty) {
      businessLocationController.text = resolvedLocation;
    }

    final String resolvedZipcode = _firstNonEmptyString(<dynamic>[
      profile?['zipcode'],
      data['zipcode'],
      zipcodeController.text,
    ]);
    if (resolvedZipcode.isNotEmpty) {
      zipcodeController.text = resolvedZipcode;
    }

    selectedProfServiceType.value = _matchProfServiceTypeOption(
      _firstNonEmptyString(<dynamic>[
        profile?['prof_service_type'],
        profile?['service_type'],
        data['prof_service_type'],
      ]),
    );

    final String resolvedImageUrl = _normalizeProfileImageUrl(
      _firstNonEmptyString(<dynamic>[
        profile?['image'],
        data['image_url'],
        user?['image_url'],
      ]),
    );
    if (resolvedImageUrl.isNotEmpty) {
      profileImageUrl.value = resolvedImageUrl;
      selectedProfileImage.value = null;
    }
  }

  Map<String, dynamic> buildCreateProfilePayload() {
    return <String, dynamic>{
      'user_id': (StorageService.userId ?? '').trim(),
      'user_type': 'professional',
      'profession_type': 'supplement_supplier',
      'name': fullName,
      'location': businessLocation,
      'zipcode': zipcode,
      'prof_service_type': _normalizeProfServiceTypeValue(
            selectedProfServiceType.value,
          ) ??
          '',
    };
  }

  Future<void> submitProfile() async {
    if (isSaving.value) return;

    if (fullName.isEmpty) {
      EasyLoading.showError('Full name is required.');
      return;
    }
    if (businessLocation.isEmpty) {
      EasyLoading.showError('Location is required.');
      return;
    }

    final String userId = (StorageService.userId ?? '').trim();
    final String? token = _authorizationToken;
    if (userId.isEmpty) {
      EasyLoading.showError('User id is missing. Please login again.');
      return;
    }
    if (token == null) {
      EasyLoading.showError('Session expired. Please login again.');
      return;
    }

    isSaving.value = true;
    EasyLoading.show(
      status: 'Saving profile...',
      maskType: EasyLoadingMaskType.black,
    );

    final Map<String, dynamic> payload = buildCreateProfilePayload();
    final File? imageFile = selectedProfileImage.value;

    final ResponseData response = imageFile != null
        ? await _networkCaller.multipartRequest(
            ApiEndpoints.profile,
            method: 'POST',
            token: token,
            headers: const <String, String>{'Accept': 'application/json'},
            fields: _toMultipartFields(payload),
            files: <http.MultipartFile>[
              await http.MultipartFile.fromPath('image', imageFile.path),
            ],
          )
        : await _networkCaller.postRequest(
            ApiEndpoints.profile,
            token: token,
            body: payload,
          );

    isSaving.value = false;
    EasyLoading.dismiss();

    final String responseMessage = _extractResponseMessage(response);
    if (!response.isSuccess || !_responseSuccessFlag(response.responseData)) {
      EasyLoading.showError(
        responseMessage.isNotEmpty
            ? responseMessage
            : 'Unable to create supplier profile.',
      );
      return;
    }

    final Map<String, dynamic>? root = _asStringKeyedMap(response.responseData);
    final Map<String, dynamic>? data = _asStringKeyedMap(root?['data'] ?? root);
    final Map<String, dynamic>? profile = _asStringKeyedMap(data?['profile']);
    final String savedImageUrl = _normalizeProfileImageUrl(
      _firstNonEmptyString(<dynamic>[
        profile?['image'],
        data?['image_url'],
      ]),
    );
    if (savedImageUrl.isNotEmpty) {
      profileImageUrl.value = savedImageUrl;
      if (Get.isRegistered<CurrentUserAvatarController>()) {
        Get.find<CurrentUserAvatarController>().updateImageUrl(savedImageUrl);
      }
    }

    await StorageService.setProfileCompletedMessage('complete');

    EasyLoading.showSuccess(
      responseMessage.isNotEmpty
          ? responseMessage
          : 'Supplier profile created successfully.',
    );

    Get.offAllNamed(AppFlowService.resolveDashboardRoute());
  }

  void saveAndContinue() {
    submitProfile();
  }

  void setProfServiceType(String? value) {
    if (value == null || value.trim().isEmpty) {
      return;
    }

    selectedProfServiceType.value = value.trim();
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

  bool _responseSuccessFlag(dynamic data) {
    final Map<String, dynamic>? map = _asStringKeyedMap(data);
    if (map == null) {
      return true;
    }

    final dynamic success = map['success'] ?? map['status'];
    if (success is bool) return success;
    if (success is String) return success.toLowerCase() == 'true';
    if (success is num) return success == 1;
    return true;
  }

  String _extractResponseMessage(ResponseData response) {
    final Map<String, dynamic>? map = _asStringKeyedMap(response.responseData);
    final dynamic apiMessage =
        map?['message'] ?? map?['error'] ?? map?['detail'];
    final String message = (apiMessage ?? '').toString().trim();
    if (message.isNotEmpty && message.toLowerCase() != 'null') {
      return message;
    }
    return response.errorMessage.trim();
  }

  String _normalizeProfileImageUrl(String rawValue) {
    final String raw = rawValue.trim();
    if (raw.isEmpty || raw.toLowerCase() == 'null') {
      return '';
    }

    final Uri? parsed = Uri.tryParse(raw);
    if (parsed != null && parsed.hasScheme) {
      return raw;
    }

    final Uri baseUri = Uri.parse(ApiEndpoints.baseUrl);
    final String path = raw.startsWith('/')
        ? raw
        : raw.startsWith('storage/')
            ? '/$raw'
            : '/storage/$raw';

    return baseUri.replace(path: path, query: null, fragment: null).toString();
  }

  String? _matchProfServiceTypeOption(dynamic value) {
    final String? normalized = _normalizeProfServiceTypeValue(value);
    if (normalized == null) {
      return null;
    }

    for (final String option in profServiceTypeOptions) {
      if (option.toLowerCase() == normalized) {
        return option;
      }
    }

    return null;
  }

  String? _normalizeProfServiceTypeValue(dynamic value) {
    final String normalized = (value ?? '').toString().trim().toLowerCase();
    if (normalized == 'local' ||
        normalized == 'remote' ||
        normalized == 'both') {
      return normalized;
    }
    return null;
  }

  @override
  void onClose() {
    fullNameController.dispose();
    businessLocationController.dispose();
    zipcodeController.dispose();
    super.onClose();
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

Map<String, String> _toMultipartFields(Map<String, dynamic> payload) {
  final Map<String, String> fields = <String, String>{};
  payload.forEach((String key, dynamic value) {
    if (key == 'image' || value == null) {
      return;
    }
    fields[key] = value.toString();
  });
  return fields;
}

String _firstNonEmptyString(List<dynamic> values) {
  for (final dynamic value in values) {
    final String text = (value ?? '').toString().trim();
    if (text.isNotEmpty && text.toLowerCase() != 'null') {
      return text;
    }
  }
  return '';
}
