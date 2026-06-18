import 'dart:io';

import 'package:biovue/core/common/controllers/current_user_avatar_controller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'profile_setting_password_controller.dart';
import '../data/profile_setting_models.dart';
import '../data/services/profile_setting_service.dart';
import '../data/profile_setting_variables.dart';

class ProfileSettingController extends GetxController {
  ProfileSettingController({ProfileSettingService? profileSettingService})
      : _profileSettingService =
            profileSettingService ?? ProfileSettingService();

  final Map<String, TextEditingController> _controllers =
      <String, TextEditingController>{};
  final ProfileSettingService _profileSettingService;
  final ProfileSettingPasswordController passwordController =
      ProfileSettingPasswordController();
  final ImagePicker _imagePicker = ImagePicker();

  final RxString profileInitials = 'SP'.obs;
  final RxBool isLoadingProfile = false.obs;
  final RxBool hasCompletedInitialLoad = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxString loadError = ''.obs;
  final RxnString profileImageUrl = RxnString();
  final RxnString selectedImagePath = RxnString();
  final RxnString profileRecordId = RxnString();

  static const List<ProfileSettingSectionConfig> _sections =
      <ProfileSettingSectionConfig>[
    ProfileSettingSectionConfig(
      title: ProfileSettingVariables.personalSectionTitle,
      fields: <ProfileSettingFieldConfig>[
        ProfileSettingFieldConfig(
          key: ProfileSettingVariables.supplierNameKey,
          label: 'Supplier Name',
          hint: 'Enter supplier name',
          type: ProfileSettingFieldType.text,
        ),
        ProfileSettingFieldConfig(
          key: ProfileSettingVariables.emailKey,
          label: 'Email',
          hint: 'Enter your email address',
          type: ProfileSettingFieldType.email,
          readOnly: true,
        ),
      ],
    ),
    ProfileSettingSectionConfig(
      title: ProfileSettingVariables.businessSectionTitle,
      fields: <ProfileSettingFieldConfig>[
        ProfileSettingFieldConfig(
          key: ProfileSettingVariables.businessNameKey,
          label: 'Business Name',
          hint: 'Enter business name',
          type: ProfileSettingFieldType.text,
          readOnly: true,
        ),
        ProfileSettingFieldConfig(
          key: ProfileSettingVariables.businessAddressKey,
          label: 'Location',
          hint: 'Enter location',
          type: ProfileSettingFieldType.multiline,
          maxLines: 4,
        ),
        ProfileSettingFieldConfig(
          key: ProfileSettingVariables.zipcodeKey,
          label: 'Zipcode',
          hint: 'Enter zipcode',
          type: ProfileSettingFieldType.text,
        ),
        ProfileSettingFieldConfig(
          key: ProfileSettingVariables.profServiceTypeKey,
          label: 'Pro Service Type',
          hint: 'Select service type',
          type: ProfileSettingFieldType.select,
          options: const <String>['Local', 'Remote', 'Both'],
        ),
      ],
    ),
  ];

  List<ProfileSettingSectionConfig> get sections => _sections;

  @override
  void onInit() {
    super.onInit();
    _initializeControllers();
    _watchSupplierName();
    loadProfile();
  }

  TextEditingController controllerOf(String key) {
    return _controllers[key] ??= TextEditingController();
  }

  Map<String, String> formValues() {
    return _controllers.map(
      (key, value) => MapEntry<String, String>(key, value.text.trim()),
    );
  }

  bool get hasAnyProfileValue {
    return controllerOf(ProfileSettingVariables.supplierNameKey)
            .text
            .trim()
            .isNotEmpty ||
        controllerOf(ProfileSettingVariables.emailKey).text.trim().isNotEmpty ||
        controllerOf(
                ProfileSettingVariables.businessNameKey)
            .text
            .trim()
            .isNotEmpty ||
        controllerOf(ProfileSettingVariables.businessAddressKey)
            .text
            .trim()
            .isNotEmpty ||
        controllerOf(
                ProfileSettingVariables.zipcodeKey)
            .text
            .trim()
            .isNotEmpty ||
        controllerOf(ProfileSettingVariables.profServiceTypeKey)
            .text
            .trim()
            .isNotEmpty ||
        (profileImageUrl.value ?? '').trim().isNotEmpty ||
        (selectedImagePath.value ?? '').trim().isNotEmpty;
  }

  Future<void> onTapUploadImage() async {
    final ImageSource? source = await Get.bottomSheet<ImageSource>(
      SafeArea(
        child: Wrap(
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Gallery'),
              onTap: () => Get.back(result: ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Camera'),
              onTap: () => Get.back(result: ImageSource.camera),
            ),
          ],
        ),
      ),
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );

    if (source == null) {
      return;
    }

    try {
      final XFile? pickedImage = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1800,
      );

      if (pickedImage == null) {
        return;
      }

      final File imageFile = File(pickedImage.path);
      final int imageSizeInBytes = await imageFile.length();
      if (imageSizeInBytes > 2 * 1024 * 1024) {
        _showValidationError('Please select an image smaller than 2MB.');
        return;
      }

      selectedImagePath.value = pickedImage.path;
    } catch (e) {
      _showError(_normalizeErrorMessage(e), title: 'Image Upload Failed');
    }
  }

  Future<void> loadProfile() async {
    if (!hasAnyProfileValue) {
      hasCompletedInitialLoad.value = false;
    }

    isLoadingProfile.value = true;
    loadError.value = '';

    try {
      final ProfileSettingFetchResponseModel response =
          await _profileSettingService.fetchProfile();

      final ProfileSettingProfileModel? profile = response.profile;
      if (profile != null) {
        _applyProfile(profile);
      }
    } catch (e) {
      loadError.value = _normalizeErrorMessage(e);
    } finally {
      isLoadingProfile.value = false;
      hasCompletedInitialLoad.value = true;
    }
  }

  Future<void> onTapSaveChanges() async {
    if (isSubmitting.value) {
      return;
    }

    final values = formValues();
    final String? profileValidationMessage = _validateProfileForm(values);
    if (profileValidationMessage != null) {
      _showValidationError(profileValidationMessage);
      return;
    }

    final bool shouldChangePassword = passwordController.hasChanges(values);
    final String? passwordValidationMessage =
        shouldChangePassword ? passwordController.validate(values) : null;
    if (passwordValidationMessage != null) {
      _showValidationError(passwordValidationMessage);
      return;
    }

    final String profileId = (profileRecordId.value ?? '').trim();
    final String userId = (StorageService.userId ?? '').trim();
    final String userType =
        (StorageService.userType ?? StorageService.role ?? '').trim();
    if (profileId.isEmpty) {
      _showError('Missing profile id. Please refresh and try again.');
      return;
    }
    if (userId.isEmpty) {
      _showError('Missing user id. Please login again.');
      return;
    }
    if (userType.isEmpty) {
      _showError('Missing user type. Please login again.');
      return;
    }

    isSubmitting.value = true;
    EasyLoading.show(
      status: 'Saving changes...',
      maskType: EasyLoadingMaskType.black,
    );

    try {
      final ProfileSettingUpdateResponseModel profileResponse =
          await _profileSettingService.updateProfile(
        ProfileSettingUpdateRequestModel(
          profileId: profileId,
          userId: userId,
          userType: userType,
          name: values[ProfileSettingVariables.supplierNameKey] ?? '',
          email: values[ProfileSettingVariables.emailKey] ?? '',
          businessName: values[ProfileSettingVariables.businessNameKey] ?? '',
          businessAddress:
              values[ProfileSettingVariables.businessAddressKey] ?? '',
          zipcode: values[ProfileSettingVariables.zipcodeKey] ?? '',
          profServiceType:
              values[ProfileSettingVariables.profServiceTypeKey] ?? '',
          imagePath: selectedImagePath.value,
        ),
      );

      if (profileResponse.profile != null) {
        _applyProfile(profileResponse.profile!);
      }

      final List<String> successMessages = <String>[
        profileResponse.message.isNotEmpty
            ? profileResponse.message
            : 'Profile updated successfully.',
      ];

      if ((profileResponse.profile?.imageUrl ?? '').trim().isNotEmpty) {
        selectedImagePath.value = null;
      }

      if (shouldChangePassword) {
        final ChangePasswordResponseModel passwordResponse =
            await _profileSettingService.changePassword(
          passwordController.buildRequest(values),
        );

        passwordController.clearFields(_controllers);
        successMessages.add(
          passwordResponse.message.isNotEmpty
              ? passwordResponse.message
              : 'Password changed successfully.',
        );
      }

      EasyLoading.dismiss();
      _showSuccess(successMessages.join('\n'));
    } catch (e) {
      EasyLoading.dismiss();
      _showError(_normalizeErrorMessage(e));
    } finally {
      isSubmitting.value = false;
    }
  }

  void _showValidationError(String message) {
    _showError(message, title: 'Validation Error');
  }

  void _initializeControllers() {
    for (final ProfileSettingSectionConfig section in sections) {
      for (final ProfileSettingFieldConfig field in section.fields) {
        _controllers[field.key] = TextEditingController();
      }
    }
  }

  void _watchSupplierName() {
    final supplierController =
        controllerOf(ProfileSettingVariables.supplierNameKey);
    profileInitials.value = _buildInitials(supplierController.text);
    supplierController.addListener(() {
      profileInitials.value = _buildInitials(supplierController.text);
    });
  }

  String _buildInitials(String raw) {
    final parts = raw
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return 'SP';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts[1].substring(0, 1)}'
        .toUpperCase();
  }

  void _applyProfile(ProfileSettingProfileModel profile) {
    profileRecordId.value = profile.profileId.trim();
    controllerOf(ProfileSettingVariables.supplierNameKey).text = profile.name;
    controllerOf(ProfileSettingVariables.emailKey).text = profile.email;
    controllerOf(ProfileSettingVariables.businessNameKey).text =
        profile.professionType.isNotEmpty
            ? profile.professionType
            : profile.businessName;
    controllerOf(ProfileSettingVariables.businessAddressKey).text =
        profile.businessAddress;
    controllerOf(ProfileSettingVariables.zipcodeKey).text = profile.zipcode;
    controllerOf(ProfileSettingVariables.profServiceTypeKey).text =
        profile.profServiceType;

    if (profile.imageUrl.trim().isNotEmpty) {
      profileImageUrl.value = profile.imageUrl.trim();
      selectedImagePath.value = null;
      if (Get.isRegistered<CurrentUserAvatarController>()) {
        Get.find<CurrentUserAvatarController>()
            .updateImageUrl(profile.imageUrl.trim());
      }
    }
  }

  String? _validateProfileForm(Map<String, String> values) {
    final String name = values[ProfileSettingVariables.supplierNameKey] ?? '';
    final String email = values[ProfileSettingVariables.emailKey] ?? '';

    if (name.isEmpty) {
      return 'Supplier name is required.';
    }

    if (email.isEmpty) {
      return 'Email is required.';
    }

    if (!GetUtils.isEmail(email)) {
      return 'Please enter a valid email address.';
    }

    return null;
  }

  String _normalizeErrorMessage(Object error) {
    final String raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw.trim();
  }

  void _showSuccess(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  void _showError(String message, {String title = 'Update Failed'}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  void onClose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.onClose();
  }
}
