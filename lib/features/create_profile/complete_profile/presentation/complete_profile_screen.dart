import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/create_profile/complete_profile/controller/complete_profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CompleteProfileScreen extends StatelessWidget {
  const CompleteProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<CompleteProfileController>()
        ? Get.find<CompleteProfileController>()
        : Get.put(CompleteProfileController());

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 22.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),
              const _BioVueLogo(),
              SizedBox(height: 40.h),
              _ProfileCard(controller: controller),
              const Spacer(flex: 3),
            ],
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
    return Image.asset(
      'assets/icons/logo.png',
      width: 150.w,
      fit: BoxFit.contain,
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final CompleteProfileController controller;
  const _ProfileCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 24.r,
            spreadRadius: 0,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _CardTitle(text: controller.pageTitle),
          SizedBox(height: 12.h),
          _CardSubtitle(text: controller.pageSubtitle),
          SizedBox(height: 28.h),
          _StartOnboardingButton(controller: controller),
        ],
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  final String text;
  const _CardTitle({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 20.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.titleColor,
        height: 1.3,
      ),
    );
  }
}

class _CardSubtitle extends StatelessWidget {
  final String text;
  const _CardSubtitle({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 13.sp,
        color: AppColors.subtitleGrey,
        height: 1.55,
      ),
    );
  }
}

class _StartOnboardingButton extends StatelessWidget {
  final CompleteProfileController controller;
  const _StartOnboardingButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => GestureDetector(
        onTap: controller.isLoading.value ? null : controller.onStartOnboarding,
        child: SizedBox(
          width: double.infinity,
          height: 56.h,
          child: Container(
            decoration: BoxDecoration(
              color: controller.isLoading.value
                  ? AppColors.teal.withOpacity(0.7)
                  : AppColors.teal,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  controller.isLoading.value
                      ? controller.buttonLoadingLabel
                      : controller.buttonLabel,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                    color: Colors.white,
                  ),
                ),
                if (!controller.isLoading.value) ...[
                  SizedBox(width: 10.w),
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
