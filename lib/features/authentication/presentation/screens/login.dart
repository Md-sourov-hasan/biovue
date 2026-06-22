import 'package:biovue/core/common/widgets/app_text_field.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/app_texts.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/authentication/controllers/login_controller.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sizer/sizer.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LoginController controller = Get.find<LoginController>();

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
                      'Welcome',
                      style: AppTextStyles.titleBold.copyWith(
                        fontSize: AppTextSizes.xxl,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.4.h),
                    const _Label('Login as'),
                    SizedBox(height: 0.6.h),
                    _LoginAsDropdown(controller: controller),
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
                    SizedBox(height: 1.2.h),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => Get.toNamed(
                          AppRoute.getRecoverScreen(),
                          arguments: <String, dynamic>{
                            'email': controller.emailController.text.trim(),
                          },
                        ),
                        child: Text(
                          'Forgot Password?',
                          style: AppTextStyles.captionSemiBold.copyWith(
                            color: const Color(0xFFE74C3C),
                          ),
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
                              ? 'Logging in...'
                              : 'Log In',
                          fillColor: controller.isSubmitting.value
                              ? AppColors.primarybutton.withValues(alpha: 0.75)
                              : AppColors.primarybutton,
                          onPressed: controller.submitLogin,
                        ),
                      ),
                    ),
                    SizedBox(height: 1.8.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.w,
                        vertical: 1.6.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3FBFA),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.info.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'New here?',
                            style: AppTextStyles.bodySemiBold.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 0.4.h),
                          Text(
                            'If you have not registered yet, start with account type selection.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          // SizedBox(height: .2.h),
                          TextButton(
                            onPressed: () =>
                                Get.toNamed(AppRoute.getRoleselection()),
                            child: Text(
                              'Create an account',
                              style: TextStyle(
                                color: AppColors.primarybutton,
                              ),
                            ),
                          ),
                        ],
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
        border: Border.all(
          color: AppColors.info.withValues(alpha: 0.25),
          width: 1,
        ),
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

class _LoginAsDropdown extends StatelessWidget {
  final LoginController controller;

  const _LoginAsDropdown({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selectedValue = controller.selectedLoginRole.value;
      final selectedOption = LoginController.roleOptions.firstWhere(
        (opt) => opt.value == selectedValue,
        orElse: () => LoginController.roleOptions.first,
      );

      return LayoutBuilder(
        builder: (context, constraints) {
          return PopupMenuButton<String>(
            initialValue: selectedValue,
            onSelected: (val) {
              controller.selectedLoginRole.value = val;
            },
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
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: AppColors.info.withValues(alpha: 0.15),
                width: 1,
              ),
            ),
            itemBuilder: (context) {
              return LoginController.roleOptions.map((option) {
                final bool isSelected = option.value == selectedValue;
                return PopupMenuItem<String>(
                  value: option.value,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: option.iconBgColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          option.icon,
                          color: option.iconColor,
                          size: 18,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Text(
                          option.label,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: isSelected
                                ? AppColors.primarybutton
                                : AppColors.textPrimary,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (isSelected)
                        const Icon(
                          Icons.circle,
                          color: AppColors.primarybutton,
                          size: 8,
                        ),
                    ],
                  ),
                );
              }).toList();
            },
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: 4.w,
                vertical: 1.2.h,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF3FBFA),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.info.withValues(alpha: 0.15),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: selectedOption.iconBgColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      selectedOption.icon,
                      color: selectedOption.iconColor,
                      size: 20,
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Text(
                      selectedOption.label,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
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
    });
  }
}
