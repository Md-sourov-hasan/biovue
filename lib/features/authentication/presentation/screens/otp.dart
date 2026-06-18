import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/app_texts.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/authentication/controllers/otp_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> args = (Get.arguments is Map<String, dynamic>)
        ? Get.arguments as Map<String, dynamic>
        : <String, dynamic>{};
    final String email = (args['email'] ?? 'your email').toString();
    final int otpLength = (args['otp_length'] is num
            ? (args['otp_length'] as num).toInt()
            : int.tryParse('${args['otp_length']}') ?? 5)
        .clamp(4, 8)
        .toInt();
    final OtpController controller;
    if (Get.isRegistered<OtpController>()) {
      final existingController = Get.find<OtpController>();
      if (existingController.length == otpLength) {
        controller = existingController;
      } else {
        Get.delete<OtpController>(force: true);
        controller = Get.put(
          OtpController(
            length: otpLength,
            initialEmail: email,
          ),
        );
      }
    } else {
      controller = Get.put(
        OtpController(
          length: otpLength,
          initialEmail: email,
        ),
      );
    }
    controller.setEmail(email);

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
                      'Enter the code we sent to $email',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.titleBold.copyWith(
                        fontSize: AppTextSizes.xl,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 0.8.h),
                    Text(
                      "We sent an OTP code to your email address.",
                      textAlign: TextAlign.center,
                      style: getTextStyle(
                        fontSize: AppTextSizes.sm,
                        fontWeight: FontWeight.w400,
                        lineHeight: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 2.0.h),
                    _OtpCard(
                      child: Column(
                        children: [
                          Text(
                            "OTP Required",
                            style: AppTextStyles.bodySemiBold.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 0.8.h),
                          Text(
                            'Enter the OTP code we’ve sent\\nfor $email',
                            textAlign: TextAlign.center,
                            style: getTextStyle(
                              fontSize: AppTextSizes.sm,
                              fontWeight: FontWeight.w400,
                              lineHeight: 18,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          SizedBox(height: 1.6.h),
                          _OtpRow(controller: controller),
                        ],
                      ),
                    ),
                    SizedBox(height: 2.4.h),
                    SizedBox(
                      width: double.infinity,
                      child: Obx(
                        () => CustomAppButton(
                          suffixIcon: controller.isVerifying.value
                              ? null
                              : Icons.arrow_forward,
                          text: controller.isVerifying.value
                              ? 'Verifying...'
                              : 'Verify',
                          fillColor: controller.isVerifying.value
                              ? AppColors.primarybutton.withValues(alpha: 0.75)
                              : AppColors.primarybutton,
                          onPressed: controller.verifySubmittedOtp,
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

class _OtpCard extends StatelessWidget {
  final Widget child;

  const _OtpCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.5.w, vertical: 2.0.h),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.info.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: child,
    );
  }
}

class _OtpRow extends StatelessWidget {
  final OtpController controller;
  static const double _otpGap = 9;

  const _OtpRow({required this.controller});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth =
            constraints.maxWidth.isFinite ? constraints.maxWidth : 100.w;
        final totalGaps = (controller.length - 1) * _otpGap;
        final calculatedWidth = (maxWidth - totalGaps) / controller.length;
        final boxWidth = calculatedWidth.clamp(0.0, 10.w).toDouble();

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            controller.length,
            (index) => Padding(
              padding: EdgeInsets.only(
                right: index == controller.length - 1 ? 0 : _otpGap,
              ),
              child: _OtpBox(
                controller: controller,
                index: index,
                width: boxWidth,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OtpBox extends StatelessWidget {
  final OtpController controller;
  final int index;
  final double width;

  const _OtpBox({
    required this.controller,
    required this.index,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isFocused = controller.focusedIndex.value == index;
      final hasValue = controller.controllers[index].text.isNotEmpty;
      final borderColor = isFocused || hasValue
          ? AppColors.primarybutton
          : AppColors.surfaceLight;

      return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        height: 5.h,
        width: width,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surfaceLight.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: borderColor,
            width: isFocused ? 2.0 : 1.2,
          ),
        ),
        child: Center(
          child: TextField(
            controller: controller.controllers[index],
            focusNode: controller.focusNodes[index],
            inputFormatters: controller.formatters,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            textAlignVertical: TextAlignVertical.center,
            maxLength: 1,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textPrimary,
              height: 1.0, // Ensures proper vertical centering
            ),
            decoration: const InputDecoration(
              counterText: '', // Hides character counter
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              isDense: true, // Removes extra padding
            ),
            onChanged: (val) => controller.onChanged(index, val),
          ),
        ),
      );
    });
  }
}
