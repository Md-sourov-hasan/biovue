import 'dart:io';

import 'package:biovue/core/core.dart';
import 'package:biovue/core/services/app_flow_service.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class TrainerCreateProfileController extends GetxController {
  final MeasurementSystemController _measurementController =
      MeasurementSystemController.ensureRegistered();
  final ImagePicker _picker = ImagePicker();
  Map<String, dynamic> _loadedProfileData = <String, dynamic>{};

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController sexController =
      TextEditingController(); // should be drop down male/female
  final TextEditingController heightController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController experienceController = TextEditingController();
  final TextEditingController zipcodeController = TextEditingController();

  final TextEditingController bioController = TextEditingController();
  final TextEditingController specialtyInputController =
      TextEditingController();
  final TextEditingController serviceInputController = TextEditingController();
  final Rxn<File> selectedProfileImage = Rxn<File>();
  final RxString profileImageUrl = ''.obs;
  final RxnInt profileId = RxnInt();

  final List<String> sexOptions = <String>['Male', 'Female', 'Other'];
  final List<String> specialtyOptions = <String>[
    'Fat Loss',
    'Habit Building',
    'Strength',
  ];
  final List<String> serviceOptions = <String>[
    'Monitor Progress',
    'Set Personalized Goal',
  ];
  final List<String> profServiceTypeOptions = <String>[
    'Local',
    'Remote',
    'Both',
  ];

  final RxList<String> specialties = <String>[]
      .obs; // should be drop down Fat Loss, Habit Building, Strength also dropdown and can write and all data in list

  final RxList<String> services = <String>[]
      .obs; // should be drop down monitor progress, set personalize goal also dropdown and can write and all data in list

  final RxInt bioLength = 0.obs;
  final RxBool isLoadingProfile = false.obs;
  final RxBool isSaving = false.obs;
  final RxnString selectedSexOption = RxnString();
  final RxnString selectedSpecialtyOption = RxnString();
  final RxnString selectedServiceOption = RxnString();
  final RxnString selectedProfServiceType = RxnString();
  final RxString selectedMeasurementSystem =
      MeasurementSystemController.ensureRegistered().currentSystem.obs;

  final NetworkCaller _networkCaller = NetworkCaller();

  String get fullName => fullNameController.text.trim();
  String get age => ageController.text.trim();
  String get sex => sexController.text.trim();
  String get heightCm => heightController.text.trim();
  String get weightKg => weightController.text.trim();
  List<String> get measurementSystemOptions => _measurementController.options;
  String get heightFieldLabel => _measurementController
      .heightFieldLabelFor(selectedMeasurementSystem.value)
      .toUpperCase();
  String get weightFieldLabel => _measurementController
      .weightFieldLabelFor(selectedMeasurementSystem.value)
      .toUpperCase();
  String get apiUnitValue =>
      selectedMeasurementSystem.value.trim().toLowerCase() ==
              MeasurementSystemController.imperial.toLowerCase()
          ? 'imperial'
          : 'metric';
  String get location => locationController.text.trim();
  String get experienceYears => experienceController.text.trim();
  String get zipcode => zipcodeController.text.trim();
  String get shortBio => bioController.text.trim();
  bool get openedFromSettings {
    final dynamic args = Get.arguments;
    return args is Map && args['editProfile'] == true;
  }

  bool get isUpdateMode {
    final bool hasProfileId = profileId.value != null;
    return openedFromSettings || hasProfileId;
  }

  void setMeasurementSystem(String value) {
    if (value == selectedMeasurementSystem.value) {
      return;
    }

    final String previousSystem = selectedMeasurementSystem.value;
    heightController.text = _measurementController.convertDisplayedHeight(
      heightController.text.trim(),
      fromSystem: previousSystem,
      toSystem: value,
    );
    weightController.text = _measurementController.convertDisplayedWeight(
      weightController.text.trim(),
      fromSystem: previousSystem,
      toSystem: value,
    );
    selectedMeasurementSystem.value = value;
    _measurementController.setSystem(value);
  }

  Future<void> pickProfileImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image == null) return;
      selectedProfileImage.value = File(image.path);
    } catch (_) {
      Get.snackbar(
        'Image Error',
        'Unable to pick image. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> loadMyProfile() async {
    final String? userId = StorageService.userId;
    final String? token = _authorizationToken;
    if (userId == null || userId.trim().isEmpty) {
      return;
    }
    if (token == null) {
      Get.snackbar(
        'Session Expired',
        'Please login again to load your profile.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isLoadingProfile.value = true;
    final response = await _networkCaller.getRequest(
      ApiEndpoints.getMyProfile(userId.trim()),
      token: token,
    );
    isLoadingProfile.value = false;

    if (!response.isSuccess) {
      Get.snackbar(
        'Load Failed',
        response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Unable to load profile data.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final Map<String, dynamic>? root = _asStringKeyedMap(response.responseData);
    final Map<String, dynamic>? data = _asStringKeyedMap(root?['data'] ?? root);
    if (data == null) return;

    final String resolvedName =
        (data['name'] ?? data['full_name'] ?? '').toString().trim();
    if (resolvedName.isNotEmpty) {
      fullNameController.text = resolvedName;
    }

    final Map<String, dynamic>? profile = _asStringKeyedMap(data['profile']);
    if (profile != null) {
      _loadedProfileData = Map<String, dynamic>.from(profile)
        ..['name'] = resolvedName;
      profileId.value = _asInt(profile['id']);
      selectedProfileImage.value = null;
      final String rawMeasurementSystem = _firstNonEmptyString(<dynamic>[
        profile['unit'],
        profile['measurement_system'],
        data['measurement_system'],
      ]);
      if (rawMeasurementSystem.isNotEmpty) {
        final String profileMeasurementSystem =
            _normalizeMeasurementSystem(rawMeasurementSystem);
        selectedMeasurementSystem.value = profileMeasurementSystem;
        await _measurementController.setSystem(profileMeasurementSystem);
      }
      profileImageUrl.value = _normalizeProfileImageUrl(
        _firstNonEmptyString(<dynamic>[
          profile['image'],
          profile['current_image'],
          data['image_url'],
        ]),
      );
      _setIfNotEmpty(ageController, profile['age']);
      _setIfNotEmpty(sexController, profile['sex']);
      if (sexController.text.isNotEmpty) {
        selectedSexOption.value = sexController.text;
      }
      _setIfNotEmpty(
        heightController,
        _measurementController.displayHeightFromMetric(
          (profile['height'] ?? '').toString(),
          system: selectedMeasurementSystem.value,
        ),
      );
      _setIfNotEmpty(
        weightController,
        _measurementController.displayWeightFromMetric(
          (profile['weight'] ?? '').toString(),
          system: selectedMeasurementSystem.value,
        ),
      );
      _setIfNotEmpty(locationController, profile['location']);
      _setIfNotEmpty(experienceController, profile['experience_years']);
      _setIfNotEmpty(zipcodeController, profile['zipcode']);
      _setIfNotEmpty(bioController, profile['bio']);
      _syncListFromProfile(profile['specialties'], specialties);
      _syncListFromProfile(profile['services'], services);
      selectedProfServiceType.value = _matchProfServiceTypeOption(
        _firstNonEmptyString(<dynamic>[
          profile['prof_service_type'],
          profile['service_type'],
        ]),
      );
    } else {
      _loadedProfileData = <String, dynamic>{'name': resolvedName};
      selectedProfileImage.value = null;
      profileImageUrl.value = _normalizeProfileImageUrl(
        _firstNonEmptyString(<dynamic>[data['image_url']]),
      );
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

  Map<String, dynamic> buildCreateProfilePayload() {
    final String userId = (StorageService.userId ?? '').trim();
    final bool isUpdating = profileId.value != null;
    final Map<String, dynamic> payload = <String, dynamic>{
      'user_id': userId,
      'user_type': 'professional',
      'profession_type': 'trainer_coach',
      'name': _resolveFieldValue(fullName, 'name', isUpdating: isUpdating),
      'age': _resolveFieldValue(age, 'age', isUpdating: isUpdating),
      'sex': _resolveFieldValue(sex, 'sex', isUpdating: isUpdating),
      'height': _resolveMetricFieldValue(
        rawDisplayedValue: heightCm,
        existingKey: 'height',
        isUpdating: isUpdating,
        converter: (String rawValue) => _measurementController
            .heightToMetricValue(
              rawValue,
              system: selectedMeasurementSystem.value,
            )
            ?.toString(),
      ),
      'weight': _resolveMetricFieldValue(
        rawDisplayedValue: weightKg,
        existingKey: 'weight',
        isUpdating: isUpdating,
        converter: (String rawValue) => _measurementController
            .weightToMetricValue(
              rawValue,
              system: selectedMeasurementSystem.value,
            )
            ?.toString(),
      ),
      'unit': apiUnitValue,
      'location': _resolveFieldValue(
        location,
        'location',
        isUpdating: isUpdating,
      ),
      'zipcode': _resolveFieldValue(
        zipcode,
        'zipcode',
        isUpdating: isUpdating,
      ),
      'experience_years': _resolveFieldValue(
        experienceYears,
        'experience_years',
        isUpdating: isUpdating,
      ),
      'prof_service_type': _resolveProfServiceTypeValue(
        isUpdating: isUpdating,
      ),
      'bio': _resolveFieldValue(shortBio, 'bio', isUpdating: isUpdating),
      'specialties': _resolveListValue(
        specialties,
        'specialties',
        isUpdating: isUpdating,
      ),
      'services': _resolveListValue(
        services,
        'services',
        isUpdating: isUpdating,
      ),
    };

    if (profileId.value != null) {
      payload['id'] = profileId.value;
    }

    if (selectedProfileImage.value != null) {
      payload['image'] = selectedProfileImage.value!.path;
    }

    return payload;
  }

  Future<void> submitProfile() async {
    if (isSaving.value) return;
    final String? token = _authorizationToken;
    if (token == null) {
      Get.snackbar(
        'Session Expired',
        'Please login again to update your profile.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final String userId = (StorageService.userId ?? '').trim();
    if (userId.isEmpty) {
      Get.snackbar(
        'Missing User',
        'User id is missing. Please login again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isSaving.value = true;
    EasyLoading.show(
      status: isUpdateMode ? 'Saving profile...' : 'Creating profile...',
      maskType: EasyLoadingMaskType.black,
    );

    final Map<String, dynamic> payload = buildCreateProfilePayload();
    final File? imageFile = selectedProfileImage.value;
    final bool isUpdateRequest = profileId.value != null;

    final ResponseData response = imageFile != null
        ? await _networkCaller.multipartRequest(
            ApiEndpoints.profile,
            method: 'POST',
            token: token,
            headers: const <String, String>{'Accept': 'application/json'},
            fields: _toMultipartFields(payload),
            files: await _buildMultipartParts(imageFile, payload),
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
            : 'Unable to update profile.',
      );
      Get.snackbar(
        'Update Failed',
        responseMessage.isNotEmpty
            ? responseMessage
            : 'Unable to update profile.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final String successMessage = isUpdateRequest
        ? 'Trainer profile updated successfully.'
        : 'Trainer profile created successfully.';
    await StorageService.setProfileCompletedMessage('complete');
    EasyLoading.showSuccess(successMessage);
    Get.snackbar(
      'Saved',
      successMessage,
      snackPosition: SnackPosition.BOTTOM,
    );

    if (isUpdateRequest) {
      Get.offAllNamed(AppRoute.getsettings());
      return;
    }
    Get.offAllNamed(
      AppFlowService.resolveDashboardRoute(),
    );
  }

  @override
  void onInit() {
    super.onInit();
    bioController.addListener(_onBioChanged);
    loadMyProfile();
  }

  void _onBioChanged() {
    if (bioController.text.length > 180) {
      bioController.text = bioController.text.substring(0, 180);
      bioController.selection =
          TextSelection.collapsed(offset: bioController.text.length);
    }
    bioLength.value = bioController.text.length;
  }

  void addSpecialty() {
    final String text = specialtyInputController.text.trim();
    if (text.isEmpty) return;
    if (specialties.any((item) => item.toLowerCase() == text.toLowerCase())) {
      specialtyInputController.clear();
      return;
    }
    specialties.add(text);
    specialtyInputController.clear();
  }

  void removeSpecialty(String value) {
    specialties.remove(value);
  }

  void addSpecialtyFromOption(String? value) {
    if (value == null || value.trim().isEmpty) return;
    specialtyInputController.text = value;
    addSpecialty();
    selectedSpecialtyOption.value = null;
  }

  void addService() {
    final String text = serviceInputController.text.trim();
    if (text.isEmpty) return;
    if (services.any((item) => item.toLowerCase() == text.toLowerCase())) {
      serviceInputController.clear();
      return;
    }
    services.add(text);
    serviceInputController.clear();
  }

  void addServiceFromOption(String? value) {
    if (value == null || value.trim().isEmpty) return;
    serviceInputController.text = value;
    addService();
    selectedServiceOption.value = null;
  }

  void setSex(String? value) {
    if (value == null || value.trim().isEmpty) return;
    sexController.text = value.trim();
    selectedSexOption.value = value.trim();
  }

  void setProfServiceType(String? value) {
    if (value == null || value.trim().isEmpty) return;
    selectedProfServiceType.value = value.trim();
  }

  void removeServiceAt(int index) {
    if (index < 0 || index >= services.length) return;
    services.removeAt(index);
  }

  void saveAndContinue() => submitProfile();

  String _resolveFieldValue(
    String currentValue,
    String profileKey, {
    required bool isUpdating,
  }) {
    final String current = currentValue.trim();
    if (current.isNotEmpty) {
      return current;
    }

    if (!isUpdating) {
      return current;
    }

    return (_loadedProfileData[profileKey] ?? '').toString().trim();
  }

  List<String> _resolveListValue(
    RxList<String> currentValues,
    String profileKey, {
    required bool isUpdating,
  }) {
    if (currentValues.isNotEmpty) {
      return currentValues.toList();
    }

    if (!isUpdating) {
      return currentValues.toList();
    }

    final dynamic existing = _loadedProfileData[profileKey];
    if (existing is! List) {
      return currentValues.toList();
    }

    return existing
        .map((dynamic item) => item.toString().trim())
        .where((String item) => item.isNotEmpty)
        .toList();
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

  dynamic _resolveMetricFieldValue({
    required String rawDisplayedValue,
    required String existingKey,
    required bool isUpdating,
    required String? Function(String rawValue) converter,
  }) {
    final String trimmed = rawDisplayedValue.trim();
    if (trimmed.isNotEmpty) {
      return converter(trimmed);
    }

    if (!isUpdating) {
      return '';
    }

    return _loadedProfileData[existingKey];
  }

  String _resolveProfServiceTypeValue({required bool isUpdating}) {
    final String? selected = _normalizeProfServiceTypeValue(
      selectedProfServiceType.value,
    );
    if (selected != null) {
      return selected;
    }

    if (!isUpdating) {
      return '';
    }

    return _normalizeProfServiceTypeValue(
          _firstNonEmptyString(<dynamic>[
            _loadedProfileData['prof_service_type'],
            _loadedProfileData['service_type'],
          ]),
        ) ??
        '';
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

  String _normalizeMeasurementSystem(dynamic value) {
    final String normalized = (value ?? '').toString().trim().toLowerCase();
    if (normalized == MeasurementSystemController.imperial.toLowerCase()) {
      return MeasurementSystemController.imperial;
    }
    return MeasurementSystemController.metric;
  }

  @override
  void onClose() {
    fullNameController.dispose();
    ageController.dispose();
    sexController.dispose();
    heightController.dispose();
    weightController.dispose();
    locationController.dispose();
    experienceController.dispose();
    zipcodeController.dispose();
    bioController.dispose();
    specialtyInputController.dispose();
    serviceInputController.dispose();
    super.onClose();
  }
}

void _setIfNotEmpty(TextEditingController controller, dynamic value) {
  final String text = (value ?? '').toString().trim();
  if (text.isEmpty) return;
  controller.text = text;
}

void _syncListFromProfile(dynamic value, RxList<String> target) {
  if (value is List) {
    final List<String> items = value
        .map((dynamic e) => e.toString().trim())
        .where((element) => element.isNotEmpty)
        .toList();
    target.assignAll(items);
  }
}

Map<String, String> _toMultipartFields(Map<String, dynamic> payload) {
  final Map<String, String> fields = <String, String>{};
  payload.forEach((String key, dynamic value) {
    if (key == 'image') return;
    if (value == null) return;
    if (value is List) return;
    fields[key] = value.toString();
  });
  return fields;
}

Future<List<http.MultipartFile>> _buildMultipartParts(
  File imageFile,
  Map<String, dynamic> payload,
) async {
  final List<http.MultipartFile> parts = <http.MultipartFile>[
    await http.MultipartFile.fromPath('image', imageFile.path),
  ];

  final List<dynamic> specialties =
      (payload['specialties'] as List<dynamic>? ?? const <dynamic>[]);
  for (final dynamic item in specialties) {
    final String value = item.toString().trim();
    if (value.isEmpty) continue;
    parts.add(http.MultipartFile.fromString('specialties[]', value));
  }

  final List<dynamic> services =
      (payload['services'] as List<dynamic>? ?? const <dynamic>[]);
  for (final dynamic item in services) {
    final String value = item.toString().trim();
    if (value.isEmpty) continue;
    parts.add(http.MultipartFile.fromString('services[]', value));
  }

  return parts;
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

String _firstNonEmptyString(List<dynamic> values) {
  for (final dynamic value in values) {
    final String text = (value ?? '').toString().trim();
    if (text.isNotEmpty && text.toLowerCase() != 'null') {
      return text;
    }
  }
  return '';
}

int? _asInt(dynamic value) {
  return int.tryParse((value ?? '').toString().trim());
}

String _normalizeProfileImageUrl(String value) {
  final String normalized = value.trim();
  if (normalized.isEmpty || normalized.toLowerCase() == 'null') {
    return '';
  }
  if (normalized.startsWith('http://') || normalized.startsWith('https://')) {
    return normalized;
  }

  final String host = ApiEndpoints.baseUrl.split('/api').first;
  if (normalized.startsWith('/')) {
    return '$host$normalized';
  }
  return '$host/$normalized';
}
