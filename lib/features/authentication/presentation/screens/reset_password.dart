import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/app_text_field.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/app_texts.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/authentication/controllers/reset_password_controller.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sizer/sizer.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ResetPasswordController controller =
        Get.find<ResetPasswordController>();

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.2.h),
          child: Column(
            children: [
              SizedBox(height: 0.8.h),
              Image.asset(
                'assets/icons/logo.png',
                height: 5.2.h,
                fit: BoxFit.contain,
              ),
              SizedBox(height: 2.4.h),
              _Card(
                child: Column(
                  children: [
                    _BackToLogin(
                      onTap: () => Get.toNamed(AppRoute.getLoginscreen()),
                    ),
                    SizedBox(height: 1.6.h),
                    Text(
                      'Reset Your Password',
                      style: AppTextStyles.titleBold.copyWith(
                        fontSize: AppTextSizes.xxl,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 0.6.h),
                    Text(
                      'Enter your new password below.',
                      style: getTextStyle(
                        fontSize: AppTextSizes.md,
                        fontWeight: FontWeight.w400,
                        lineHeight: 20,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 2.6.h),
                    const _Label('New Password'),
                    SizedBox(height: 0.6.h),
                    Obx(
                      () => AppTextField(
                        hint: '••••••',
                        prefixIcon: Iconsax.lock,
                        controller: controller.newPasswordController,
                        obscureText: controller.hideNewPassword.value,
                        suffix: IconButton(
                          icon: Icon(
                            controller.hideNewPassword.value
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                          onPressed: controller.toggleNewPasswordVisibility,
                        ),
                      ),
                    ),
                    SizedBox(height: 1.6.h),
                    const _Label('Confirm Password'),
                    SizedBox(height: 0.6.h),
                    Obx(
                      () => AppTextField(
                        hint: '••••••',
                        prefixIcon: Iconsax.lock,
                        controller: controller.confirmPasswordController,
                        obscureText: controller.hideConfirmPassword.value,
                        suffix: IconButton(
                          icon: Icon(
                            controller.hideConfirmPassword.value
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                          onPressed: controller.toggleConfirmPasswordVisibility,
                        ),
                      ),
                    ),
                    SizedBox(height: 2.2.h),
                    SizedBox(
                      width: double.infinity,
                      child: Obx(
                        () => CustomAppButton(
                          suffixIcon: controller.isSubmitting.value
                              ? null
                              : Icons.arrow_forward,
                          text: controller.isSubmitting.value
                              ? 'Resetting...'
                              : 'Reset Password',
                          fillColor: controller.isSubmitting.value
                              ? AppColors.primarybutton.withValues(alpha: 0.75)
                              : AppColors.primarybutton,
                          onPressed: controller.submitResetPassword,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.2.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.6.h),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceLight, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _BackToLogin extends StatelessWidget {
  final VoidCallback onTap;

  const _BackToLogin({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.arrow_back, size: 18, color: Color(0xFF1E7AF2)),
          SizedBox(width: 2.w),
          Text(
            'BACK TO LOGIN',
            style: AppTextStyles.captionSemiBold.copyWith(
              color: const Color(0xFF1E7AF2),
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;

  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
