import 'package:biovue/core/common/controllers/professional_plan_access_controller.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/app_drawer_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:biovue/routes/app_routes.dart';
import '../controller/profile_setting_controller.dart';
import '../data/profile_setting_models.dart';
import '../data/profile_setting_variables.dart';
import '../widgets/profile_setting_avatar_upload.dart';
import '../widgets/profile_setting_form_section.dart';
import '../widgets/profile_setting_password_section.dart';
import '../widgets/profile_setting_save_button.dart';

class ProfileSettingScreen extends StatelessWidget {
  const ProfileSettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileSettingController controller =
        Get.isRegistered<ProfileSettingController>()
            ? Get.find<ProfileSettingController>()
            : Get.put(ProfileSettingController());
    final ProfessionalPlanAccessController professionalPlanAccess =
        ProfessionalPlanAccessController.ensureRegistered();
    professionalPlanAccess.refreshIfNeeded();

    final List<ProfileSettingSectionConfig> sections = controller.sections;

    return Scaffold(
      backgroundColor: ProfileSettingVariables.pageBackground,
      appBar: GlobalAppBar(
        showMenuIcon: false,
        leadingIcon: Icons.arrow_back_rounded,
        onLeadingPressed: Get.back,
        showLogoBadge: false,
        titleText: ProfileSettingVariables.pageTitle,
        subtitleText: 'Business profile, password, and billing',
        showUserActions: true,
        hasNotification: false,
        onNotificationPressed: () =>
            Get.toNamed(AppRoute.getSupplierNotification()),
      ),
      body: Obx(
        () {
          if (controller.isLoadingProfile.value &&
              !controller.hasCompletedInitialLoad.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.loadError.value.isNotEmpty &&
              !controller.hasAnyProfileValue) {
            return _buildInitialErrorState(controller);
          }

          return LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double contentWidth =
                  constraints.maxWidth > ProfileSettingVariables.maxContentWidth
                      ? ProfileSettingVariables.maxContentWidth
                      : constraints.maxWidth;

              return Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: contentWidth,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      ProfileSettingVariables.pageHorizontalPadding.w,
                      ProfileSettingVariables.pageVerticalPadding.h,
                      ProfileSettingVariables.pageHorizontalPadding.w,
                      20.h,
                    ),
                    child: Column(
                      children: <Widget>[
                        if (controller.loadError.value.isNotEmpty) ...<Widget>[
                          _buildInlineErrorBanner(controller),
                          SizedBox(height: 14.h),
                        ],
                        Obx(
                          () => Padding(
                            padding: EdgeInsets.only(bottom: 14.h),
                            child: _SupplierSubscriptionAccessCard(
                              summary:
                                  professionalPlanAccess.subscriptionSummary,
                              statusCard: AppDrawerStatusCard(
                                creditsLabel: professionalPlanAccess
                                    .compactProjectionCreditsLabel,
                                creditsCount:
                                    professionalPlanAccess.statusCreditsCount,
                                expiryLabel: professionalPlanAccess
                                    .compactExpiryCountdownLabel,
                                daysLeft: professionalPlanAccess
                                            .cycleExpiresAt.value ==
                                        null
                                    ? null
                                    : professionalPlanAccess
                                        .cycleDaysLeft.value,
                                totalCycleDays: professionalPlanAccess
                                            .effectiveCycleTotalDays >
                                        0
                                    ? professionalPlanAccess
                                        .effectiveCycleTotalDays
                                    : null,
                                isExpired:
                                    professionalPlanAccess.isPlanExpired.value,
                              ),
                              onTap: () async {
                                await Get.toNamed(
                                  AppRoute.getSupplierSubscriptionBilling(),
                                );
                                await professionalPlanAccess.refresh(
                                  force: true,
                                );
                              },
                            ),
                          ),
                        ),
                        ...List<Widget>.generate(sections.length, (int index) {
                          final section = sections[index];
                          return Padding(
                            padding: EdgeInsets.only(bottom: 14.h),
                            child: ProfileSettingFormSection(
                              section: section,
                              controller: controller,
                              topChild: index == 0
                                  ? Obx(
                                      () => ProfileSettingAvatarUpload(
                                        initials:
                                            controller.profileInitials.value,
                                        imageUrl:
                                            controller.profileImageUrl.value,
                                        imagePath:
                                            controller.selectedImagePath.value,
                                        onTap: () =>
                                            controller.onTapUploadImage(),
                                      ),
                                    )
                                  : null,
                            ),
                          );
                        }),
                        Padding(
                          padding: EdgeInsets.only(bottom: 16.h),
                          child: ProfileSettingPasswordSection(
                            controller: controller,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        ProfileSettingSaveButton(
                          onPressed: () => controller.onTapSaveChanges(),
                          isSubmitting: controller.isSubmitting.value,
                        ),
                        SizedBox(height: 50.h),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInitialErrorState(ProfileSettingController controller) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              'Unable to load your profile',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: ProfileSettingVariables.titleColor,
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              controller.loadError.value,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: ProfileSettingVariables.subtitleColor,
              ),
            ),
            SizedBox(height: 18.h),
            ElevatedButton(
              onPressed: controller.loadProfile,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInlineErrorBanner(ProfileSettingController controller) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3F2),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFF4B4B0)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.error_outline, color: Color(0xFFD92D20)),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              controller.loadError.value,
              style: TextStyle(
                fontSize: 13.sp,
                color: const Color(0xFFB42318),
              ),
            ),
          ),
          TextButton(
            onPressed: controller.loadProfile,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _SupplierSubscriptionAccessCard extends StatelessWidget {
  const _SupplierSubscriptionAccessCard({
    required this.summary,
    required this.onTap,
    this.statusCard,
  });

  final String summary;
  final VoidCallback onTap;
  final AppDrawerStatusCard? statusCard;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: const Color(0xFFDCE4F4)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 42.w,
                  height: 42.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F7FC),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: const Icon(
                    Icons.credit_card_outlined,
                    size: 20,
                    color: Color(0xFF667085),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Subscription & Billing',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: ProfileSettingVariables.titleColor,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        summary,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                          color: ProfileSettingVariables.subtitleColor,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: Color(0xFF667085),
                ),
              ],
            ),
            if (statusCard != null) ...<Widget>[
              SizedBox(height: 12.h),
              statusCard!,
            ],
          ],
        ),
      ),
    );
  }
}
