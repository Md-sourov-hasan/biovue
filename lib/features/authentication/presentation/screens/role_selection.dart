import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/app_texts.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/authentication/controllers/role_selection_controller.dart';
import 'package:biovue/features/authentication/data/models/role_selection_option_model.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class RoleSelection extends StatelessWidget {
  const RoleSelection({super.key});

  @override
  Widget build(BuildContext context) {
    final RoleSelectionController controller =
        Get.isRegistered<RoleSelectionController>()
            ? Get.find<RoleSelectionController>()
            : Get.put(RoleSelectionController());

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Image.asset(
                'assets/icons/logo.png',
                height: 46,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 20),
              Text(
                'How will you use BioVue?',
                textAlign: TextAlign.center,
                style: AppTextStyles.titleBold.copyWith(
                  fontSize: AppTextSizes.xxl,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose the account type that best fits your needs.',
                textAlign: TextAlign.center,
                style: getTextStyle(
                  lineHeight: AppTextSizes.md,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 28),
              Obx(
                () => Column(
                  children: List<Widget>.generate(
                    controller.roleOptions.length,
                    (int index) {
                      final RoleSelectionOptionModel option =
                          controller.roleOptions[index];
                      final bool selected =
                          controller.selectedOption.value?.role == option.role;

                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index == controller.roleOptions.length - 1
                              ? 0
                              : 16,
                        ),
                        child: _AccountCard(
                          icon: option.icon,
                          title: option.title,
                          subtitle: option.subtitle,
                          selected: selected,
                          onTap: () => controller.selectOption(option),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: CustomAppButton(
                  suffixIcon: Icons.arrow_forward,
                  text: 'Next',
                  onPressed: controller.onNextTap,
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Get.toNamed(AppRoute.getLoginscreen()),
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    children: [
                      TextSpan(
                        text: 'Already registered? ',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const TextSpan(
                        text: 'Login',
                        style: TextStyle(
                          color: AppColors.primarybutton,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _AccountCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor =
        selected ? AppColors.primarybutton : AppColors.surfaceLight;
    final iconBg = selected
        ? AppColors.primarybutton.withValues(alpha: 0.2)
        : AppColors.surfaceLight.withValues(alpha: 0.6);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        width: 340.w,
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
        decoration: BoxDecoration(
          color: AppColors.primaryBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.info, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: AppTextStyles.bodyBold.copyWith(
                fontSize: AppTextSizes.lg,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
