import 'dart:io';

import 'package:biovue/core/core.dart';
import 'package:biovue/features/create_profile/steps/controller/create_profile_controller.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class AccessController extends GetxController {
  late final CreateProfileController _profileController;

  final RxBool isCameraGranted = StorageService.cameraAccessGranted.obs;
  final RxBool isGalleryGranted = StorageService.galleryAccessGranted.obs;
  final RxBool isSubmitting = false.obs;

  Rxn<File> get selectedProfileImage => _profileController.selectedProfileImage;

  @override
  void onInit() {
    super.onInit();
    _profileController = Get.isRegistered<CreateProfileController>()
        ? Get.find<CreateProfileController>()
        : Get.put(CreateProfileController(), permanent: true);
    isCameraGranted.value = _profileController.isCameraGranted.value;
    isGalleryGranted.value = _profileController.isGalleryGranted.value;
  }

  Future<void> toggleCamera() async {
    final Permission permission =
        Platform.isIOS ? Permission.camera : Permission.camera;
    final bool granted = await _requestPermission(permission);
    await _profileController.setCameraPermission(granted);
    isCameraGranted.value = granted;
  }

  Future<void> toggleGallery() async {
    final bool granted = await _requestGalleryPermission();
    await _profileController.setGalleryPermission(granted);
    isGalleryGranted.value = granted;
  }

  Future<void> pickFromCamera() async {
    if (!isCameraGranted.value) {
      await toggleCamera();
    }
    if (!isCameraGranted.value) return;
    await _profileController.pickProfileImage(source: ImageSource.camera);
  }

  Future<void> pickFromGallery() async {
    if (!isGalleryGranted.value) {
      await toggleGallery();
    }
    if (!isGalleryGranted.value) return;
    await _profileController.pickProfileImage(source: ImageSource.gallery);
  }

  Future<void> onContinue() async {
    isSubmitting.value = true;

    try {
      await _profileController.setCameraPermission(isCameraGranted.value);
      await _profileController.setGalleryPermission(isGalleryGranted.value);
      EasyLoading.show(
        status: 'Saving your preferences...',
        maskType: EasyLoadingMaskType.black,
      );
      await Future.delayed(const Duration(milliseconds: 150));

      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          EasyLoading.showSuccess('Your preferences have been saved.');
          Get.offAndToNamed(AppRoute.getVisualizeScreen());
        } catch (_) {
          _showError('We could not open the next screen. Please try again.');
        }
      });
    } catch (_) {
      _showError('We could not save your preferences. Please try again.');
    } finally {
      EasyLoading.dismiss();
    }
  }

  void onSkipAll() {
    isCameraGranted.value = false;
    isGalleryGranted.value = false;
    _profileController.selectedProfileImage.value = null;
    _profileController.setCameraPermission(false);
    _profileController.setGalleryPermission(false);
    EasyLoading.showInfo('You can add permissions and a photo later.');
    Get.offAndToNamed('/visualizeScreen');
  }

  void _showError(String message) {
    EasyLoading.showError(message);
  }

  Future<bool> _requestPermission(Permission permission) async {
    final PermissionStatus status = await permission.request();
    if (status.isGranted || status.isLimited) {
      return true;
    }

    if (status.isPermanentlyDenied) {
      _showError('Please allow access from your device settings to continue.');
      await openAppSettings();
    } else {
      _showError('Permission was not allowed.');
    }
    return false;
  }

  Future<bool> _requestGalleryPermission() async {
    if (Platform.isIOS) {
      return _requestPermission(Permission.photos);
    }

    final PermissionStatus photosStatus = await Permission.photos.request();
    if (photosStatus.isGranted || photosStatus.isLimited) {
      return true;
    }

    final PermissionStatus storageStatus = await Permission.storage.request();
    if (storageStatus.isGranted || storageStatus.isLimited) {
      return true;
    }

    if (photosStatus.isPermanentlyDenied || storageStatus.isPermanentlyDenied) {
      _showError('Please allow photo access from your device settings.');
      await openAppSettings();
    } else {
      _showError('Photo access was not allowed.');
    }
    return false;
  }

  @override
  void onClose() {
    super.onClose();
  }
}
