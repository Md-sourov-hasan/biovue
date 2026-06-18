import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/app_text_field.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/app_texts.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/authentication/controllers/recover_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

class RecoverScreen extends StatelessWidget {
  const RecoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String emailFromArgs = (Get.arguments is Map<String, dynamic>)
        ? ((Get.arguments as Map<String, dynamic>)['email'] ?? '')
            .toString()
            .trim()
        : '';
    final RecoverController controller = Get.find<RecoverController>();
    controller.setInitialEmail(emailFromArgs);

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.2.h),
          child: Column(
            children: [
              SizedBox(height: 0.8.h),
              Image.asset(
                "assets/icons/logo.png",
                height: 5.2.h,
                fit: BoxFit.contain,
              ),
              SizedBox(height: 2.4.h),
              _Card(
                child: Column(
                  children: [
                    Text(
                      "Recover Password",
                      style: AppTextStyles.titleBold.copyWith(
                        fontSize: AppTextSizes.xxl,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 0.8.h),
                    Text(
                      "Once verified, the next time you log in, you'll be required to enter the verification code.",
                      textAlign: TextAlign.center,
                      style: getTextStyle(
                        fontSize: AppTextSizes.sm,
                        fontWeight: FontWeight.w400,
                        lineHeight: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 2.2.h),
                    _Label("Email address"),
                    SizedBox(height: 0.6.h),
                    AppTextField(
                      hint: "Enter your email",
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      controller: controller.emailController,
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
                              ? "Sending..."
                              : "Verify",
                          fillColor: controller.isSubmitting.value
                              ? AppColors.primarybutton.withValues(alpha: 0.75)
                              : AppColors.primarybutton,
                          onPressed: controller.submitRecoverPassword,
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
