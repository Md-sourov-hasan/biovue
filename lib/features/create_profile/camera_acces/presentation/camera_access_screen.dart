import 'dart:io';

import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/create_profile/camera_acces/controller/camera_access_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CameraAccessScreen extends StatelessWidget {
  const CameraAccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<AccessController>()
        ? Get.find<AccessController>()
        : Get.put(AccessController());

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 16.h),
                const _BioVueLogo(),
                const _PageTitle("Let's personalize your journey"),
                SizedBox(height: 36.h),
                _AvatarCircle(controller: controller),
                SizedBox(height: 36.h),
                const _PermissionsCard(),
                SizedBox(height: 18.h),
                const _SkipHint(),
                SizedBox(height: 28.h),
                _ContinueButton(controller: controller),
                SizedBox(height: 18.h),
                _SkipAllButton(controller: controller),
                SizedBox(height: 32.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BioVueLogo extends StatelessWidget {
  const _BioVueLogo();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset(
          'assets/icons/logo.png',
          width: 90.w,
          height: 90.w,
        ),
      ],
    );
  }
}

class _PageTitle extends StatelessWidget {
  final String text;
  const _PageTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 22.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.uiTitle,
        height: 1.35,
      ),
    );
  }
}

class _AvatarCircle extends StatelessWidget {
  const _AvatarCircle({required this.controller});

  final AccessController controller;

  @override
  Widget build(BuildContext context) {
    final double size = 150.r;

    return Obx(
      () => GestureDetector(
        onTap: () => _showPickerSheet(context),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.cameraIcon,
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withValues(alpha: 0.38),
                blurRadius: 36.r,
                spreadRadius: 2.r,
                offset: Offset(0, 14.h),
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipOval(
                child: _buildAvatarImage(),
              ),
              Align(
                alignment: Alignment.bottomRight,
                child: Container(
                  width: 42.w,
                  height: 42.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Icon(
                    Icons.camera_alt_rounded,
                    size: 20.sp,
                    color: AppColors.cameraIcon,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarImage() {
    final File? imageFile = controller.selectedProfileImage.value;
    if (imageFile != null) {
      return Image.file(
        imageFile,
        fit: BoxFit.cover,
      );
    }

    return Icon(
      Icons.person_outline_rounded,
      size: 72.sp,
      color: Colors.white,
    );
  }

  void _showPickerSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PickerActionTile(
                  icon: Icons.camera_alt_outlined,
                  title: 'Take Photo',
                  subtitle: 'Capture a new profile image',
                  onTap: () {
                    Get.back<void>();
                    controller.pickFromCamera();
                  },
                ),
                SizedBox(height: 10.h),
                _PickerActionTile(
                  icon: Icons.photo_library_outlined,
                  title: 'Choose From Gallery',
                  subtitle: 'Upload an existing image',
                  onTap: () {
                    Get.back<void>();
                    controller.pickFromGallery();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PermissionsCard extends StatelessWidget {
  const _PermissionsCard();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AccessController>();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Column(
        children: [
          Obx(
            () => _PermissionRow(
              badgeColor: AppColors.subscriptionCheckBackground,
              icon: Icons.camera_alt_outlined,
              iconColor: AppColors.cameraIcon,
              title: 'Camera access',
              subtitle: 'For taking real-time progress photos',
              isGranted: controller.isCameraGranted.value,
              onTap: controller.toggleCamera,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Divider(height: 1.h, color: AppColors.subscriptionDivider),
          ),
          Obx(
            () => _PermissionRow(
              badgeColor: AppColors.uiSuccessBg,
              icon: Icons.image_outlined,
              iconColor: AppColors.success,
              title: 'Photo gallery access',
              subtitle: 'For uploading your favorite\nexisting photos',
              isGranted: controller.isGalleryGranted.value,
              onTap: controller.toggleGallery,
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  final Color badgeColor;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool isGranted;
  final Future<void> Function() onTap;

  const _PermissionRow({
    required this.badgeColor,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.isGranted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onTap(),
      borderRadius: BorderRadius.circular(14.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _IconBadge(
              color: badgeColor,
              icon: icon,
              iconColor: iconColor,
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.uiTitle,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.subscriptionMutedText,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 10.w),
            _CheckIndicator(isGranted: isGranted),
          ],
        ),
      ),
    );
  }
}

class _PickerActionTile extends StatelessWidget {
  const _PickerActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Ink(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.primaryBackground,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            Container(
              width: 46.w,
              height: 46.w,
              decoration: BoxDecoration(
                color: AppColors.iconBg,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Icon(icon, color: AppColors.cameraIcon, size: 22.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.uiTitle,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.subscriptionMutedText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  final Color color;
  final IconData icon;
  final Color iconColor;

  const _IconBadge({
    required this.color,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50.w,
      height: 50.w,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Icon(icon, color: iconColor, size: 24.sp),
    );
  }
}

class _CheckIndicator extends StatelessWidget {
  final bool isGranted;
  const _CheckIndicator({required this.isGranted});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: isGranted
          ? Icon(
              Icons.check_rounded,
              key: const ValueKey('granted'),
              color: AppColors.success,
              size: 26.sp,
            )
          : Icon(
              Icons.radio_button_unchecked_rounded,
              key: const ValueKey('empty'),
              color: AppColors.subscriptionMutedText.withValues(alpha: 0.4),
              size: 24.sp,
            ),
    );
  }
}

class _SkipHint extends StatelessWidget {
  const _SkipHint();

  @override
  Widget build(BuildContext context) {
    return Text(
      "Don't have a photo now? You can skip and add later.",
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 12.5.sp,
        color: AppColors.subscriptionMutedText,
        height: 1.5,
      ),
    );
  }
}

class _ContinueButton extends StatelessWidget {
  final AccessController controller;
  const _ContinueButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        height: 58.h,
        child: InkWell(
          onTap: controller.isSubmitting.value ? null : controller.onContinue,
          borderRadius: BorderRadius.circular(16.r),
          child: Container(
            decoration: BoxDecoration(
              color: controller.isSubmitting.value
                  ? AppColors.primarybutton.withValues(alpha: 0.7)
                  : AppColors.primarybutton,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  controller.isSubmitting.value ? 'Saving...' : 'Continue',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                    color: Colors.white,
                  ),
                ),
                if (!controller.isSubmitting.value) ...[
                  SizedBox(width: 8.w),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 20.sp,
                    color: Colors.white,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkipAllButton extends StatelessWidget {
  final AccessController controller;
  const _SkipAllButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: controller.onSkipAll,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 4.h),
        child: Text(
          'Skip All Permissions',
          style: TextStyle(
            fontSize: 13.sp,
            color: AppColors.subscriptionMutedText,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
