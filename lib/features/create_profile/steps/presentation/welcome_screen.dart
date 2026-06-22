import 'package:biovue/features/create_profile/steps/controller/welcome_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<WelcomeController>()
        ? Get.find<WelcomeController>()
        : Get.put(WelcomeController());
    final String email = (Get.arguments is Map)
        ? ((Get.arguments as Map)['email'] ?? '').toString()
        : '';

    return Scaffold(
      backgroundColor: const Color(0xFFF6FBFC),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 28.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 90.w,
                  width: 90.w,
                  decoration: const BoxDecoration(
                    color: Color(0xFFDEF2F4),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Container(
                      height: 44.w,
                      width: 44.w,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEAFBFC),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Color(0xFF12A6A2),
                        size: 24,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 22.h),
                Text(
                  controller.title,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0E1C2A),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  controller.subtitleLine1,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.sp,
                    height: 1.5,
                    color: const Color(0xFF7A8796),
                  ),
                ),
                Obx(() {
                  if (!controller.isPreparing.value) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: EdgeInsets.only(top: 10.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          height: 14,
                          width: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF12A6A2),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Preparing insights...',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: const Color(0xFF5F6B78),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                if (email.trim().isNotEmpty) ...[
                  SizedBox(height: 8.h),
                  Text(
                    email.trim(),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0E1C2A),
                    ),
                  ),
                ],
                SizedBox(height: 26.h),
                Obx(() {
                  final loading = controller.isLoading.value;
                  final preparing = controller.isPreparing.value;
                  final isDisabled = loading || preparing;
                  return SizedBox(
                    width: double.infinity,
                    height: 52.h,
                    child: TextButton(
                      onPressed: isDisabled ? null : controller.onGoToDashboard,
                      style: TextButton.styleFrom(
                        backgroundColor: isDisabled
                            ? const Color(0xFF12A6A2).withValues(alpha: 0.5)
                            : const Color(0xFF12A6A2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        loading
                            ? controller.buttonLoadingLabel
                            : controller.buttonLabel,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
