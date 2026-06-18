import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/app_text_field.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/app_texts.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/authentication/controllers/register_controller.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sizer/sizer.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterController controller = Get.find<RegisterController>();
    controller.applyRouteArguments(Get.arguments);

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
                    _BackToAccountType(
                      onTap: () => Get.toNamed(AppRoute.getRoleselection()),
                    ),
                    SizedBox(height: 1.6.h),
                    Text(
                      'Create Your Account',
                      style: AppTextStyles.titleBold.copyWith(
                        fontSize: AppTextSizes.xxl,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 0.6.h),
                    Text(
                      controller.isProfessionalAccount
                          ? 'Setting up your business profile.'
                          : 'Setting up your individual profile.',
                      style: getTextStyle(
                        fontSize: AppTextSizes.md,
                        fontWeight: FontWeight.w400,
                        lineHeight: 20,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 0.8.h),
                    Obx(
                      () => Text(
                        'Selected Role: ${controller.selectedAccountTypeLabel.value}',
                        style: AppTextStyles.captionSemiBold.copyWith(
                          color: AppColors.primarybutton,
                        ),
                      ),
                    ),
                    SizedBox(height: 2.6.h),
                    const _Label('Full Name'),
                    SizedBox(height: 0.6.h),
                    AppTextField(
                      hint: 'Enter your full name',
                      prefixIcon: Icons.person_outline,
                      controller: controller.nameController,
                    ),
                    SizedBox(height: 1.6.h),
                    const _Label('Email address'),
                    SizedBox(height: 0.6.h),
                    AppTextField(
                      hint: 'Enter your email',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      controller: controller.emailController,
                    ),
                    SizedBox(height: 1.6.h),
                    const _Label('Password'),
                    SizedBox(height: 0.6.h),
                    Obx(
                      () => AppTextField(
                        hint: '••••••',
                        prefixIcon: Iconsax.lock,
                        controller: controller.passwordController,
                        obscureText: controller.hidePassword.value,
                        suffix: IconButton(
                          icon: Icon(
                            controller.hidePassword.value
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                          onPressed: controller.togglePasswordVisibility,
                        ),
                      ),
                    ),
                    SizedBox(height: 1.6.h),
                    const _Label('Confirm password'),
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
                          onPressed: controller.toggleConfirmVisibility,
                        ),
                      ),
                    ),
                    SizedBox(height: 1.6.h),
                    Obx(
                      () => controller.isProfessionalAccount
                          ? Column(
                              children: [
                                const _Label('Select Profession Type'),
                                SizedBox(height: 0.6.h),
                                _DropdownField(
                                  hint: 'Select profession type',
                                  value: controller.selectedProfessionLabel,
                                  options: controller.professionOptions
                                      .map((option) => option.label)
                                      .toList(growable: false),
                                  onChanged: controller.selectProfession,
                                ),
                                SizedBox(height: 1.6.h),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
                    Obx(
                      () => Row(
                        children: [
                          SizedBox(
                            height: 20,
                            width: 20,
                            child: Checkbox(
                              activeColor: AppColors.primarybutton,
                              value: controller.agreed.value,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              side: BorderSide(
                                color: AppColors.surfaceLight,
                                width: 1.2,
                              ),
                              onChanged: (val) =>
                                  controller.toggleAgreed(val ?? false),
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'I agree to the ',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  TextSpan(
                                    text: 'Terms & Privacy Policy',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF1E7AF2),
                                      fontWeight: FontWeight.w600,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () => Get.toNamed(
                                            AppRoute.getTermsAndConditions(),
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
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
                              ? 'Processing...'
                              : 'Continue',
                          fillColor: controller.isSubmitting.value
                              ? AppColors.primarybutton.withValues(alpha: 0.75)
                              : AppColors.primarybutton,
                          onPressed: controller.submitRegistration,
                        ),
                      ),
                    ),
                    SizedBox(height: 1.6.h),
                    GestureDetector(
                      onTap: () => Get.toNamed(AppRoute.getLoginscreen()),
                      child: RichText(
                        text: TextSpan(
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          children: const [
                            TextSpan(
                              text: 'Already have an account? ',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            TextSpan(
                              text: 'Sign in',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF1E7AF2),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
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

class _BackToAccountType extends StatelessWidget {
  final VoidCallback onTap;

  const _BackToAccountType({required this.onTap});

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
            'BACK TO ACCOUNT TYPE',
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

class _DropdownField extends StatelessWidget {
  final String hint;
  final String? value;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  const _DropdownField({
    required this.hint,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return PopupMenuButton<String>(
          initialValue: value,
          onSelected: onChanged,
          position: PopupMenuPosition.under,
          offset: const Offset(0, 4),
          color: AppColors.primaryBackground,
          surfaceTintColor: AppColors.primaryBackground,
          elevation: 4,
          constraints: BoxConstraints(
            minWidth: constraints.maxWidth,
            maxWidth: constraints.maxWidth,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: AppColors.surfaceLight, width: 1),
          ),
          itemBuilder: (context) {
            return options
                .map(
                  (option) => PopupMenuItem<String>(
                    value: option,
                    child: Text(
                      option,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                )
                .toList();
          },
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: 3.4.w,
              vertical: 1.6.h,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.surfaceLight.withValues(alpha: 0.55),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value ?? hint,
                    style: AppTextStyles.body.copyWith(
                      color: value == null
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
