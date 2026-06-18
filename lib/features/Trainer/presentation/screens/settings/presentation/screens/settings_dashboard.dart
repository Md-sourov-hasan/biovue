import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/controllers/professional_plan_access_controller.dart';
import 'package:biovue/core/common/widgets/app_drawer_components.dart';
import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/controllers/measurement_system_controller.dart';
import 'package:biovue/core/common/widgets/app_cached_network_image.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/settings/controllers/settings_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/settings/widgets/settings_widgets/settings_bullet_row.dart';
import 'package:biovue/features/Trainer/presentation/screens/settings/widgets/settings_widgets/settings_info_card.dart';
import 'package:biovue/features/Trainer/presentation/screens/settings/widgets/settings_widgets/settings_section_header.dart';
import 'package:biovue/features/Trainer/presentation/screens/settings/widgets/settings_widgets/settings_select_field.dart';
import 'package:biovue/features/Trainer/presentation/screens/settings/widgets/settings_widgets/settings_subscription_billing_card.dart';
import 'package:biovue/features/Trainer/presentation/screens/settings/widgets/settings_widgets/settings_toggle_tile.dart';
import 'package:biovue/routes/app_routes.dart';

class SettingsDashboard extends StatelessWidget {
  const SettingsDashboard({super.key});

  TimeOfDay _parseReminderTime(String value) {
    final RegExpMatch? match = RegExp(
      r'(\d{1,2}):(\d{2})\s?(AM|PM)',
      caseSensitive: false,
    ).firstMatch(value);

    if (match == null) {
      return TimeOfDay.now();
    }

    int hour = int.parse(match.group(1)!);
    final int minute = int.parse(match.group(2)!);
    final String meridiem = match.group(3)!.toUpperCase();

    if (meridiem == 'PM' && hour != 12) {
      hour += 12;
    } else if (meridiem == 'AM' && hour == 12) {
      hour = 0;
    }

    return TimeOfDay(hour: hour, minute: minute);
  }

  String _formatReminderTime(TimeOfDay time) {
    final int hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final String minute = time.minute.toString().padLeft(2, '0');
    final String meridiem = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $meridiem';
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SettingsController());
    final MeasurementSystemController measurementController =
        MeasurementSystemController.ensureRegistered();
    final ProfessionalPlanAccessController professionalPlanAccess =
        ProfessionalPlanAccessController.ensureRegistered();
    professionalPlanAccess.refreshIfNeeded();

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      appBar: const GlobalAppBar(
        // showMenuIcon: true,
        showUserActions: true,
        hasNotification: true,
        notificationDestination: AppBarNotificationDestination.trainer,
      ),
      drawer: const GlobalAppDrawer(),
      body: Obx(
        () => controller.isInitialLoading
            ? const _SettingsDashboardShimmer()
            : SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16.sp, 12.sp, 16.sp, 24.sp),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SettingsSectionHeader(
                      title: 'Profile & Preferences',
                      actionLabel: 'Save Changes',
                      onActionTap: () async {
                        Get.dialog(
                          const Center(child: CircularProgressIndicator()),
                          barrierDismissible: false,
                        );

                        final response = await controller.postSettings();

                        if (Get.isDialogOpen ?? false) Get.back();

                        final dynamic data = response.responseData;
                        final String apiMessage = (data is Map<String, dynamic>)
                            ? (data['message'] ?? '').toString()
                            : '';

                        if (response.isSuccess) {
                          Get.snackbar(
                            'Success',
                            apiMessage.trim().isNotEmpty
                                ? apiMessage
                                : 'Settings updated successfully',
                            snackPosition: SnackPosition.BOTTOM,
                          );
                          return;
                        }

                        Get.snackbar(
                          'Error',
                          response.errorMessage.isNotEmpty
                              ? response.errorMessage
                              : (apiMessage.trim().isNotEmpty
                                  ? apiMessage
                                  : 'Update failed'),
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                    ),
                    SizedBox(height: 12.sp),
                    Text(
                      'TRAINER DETAILS',
                      style: getTextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        lineHeight: 14,
                        color: AppColors.uiMuted,
                      ),
                    ),
                    SizedBox(height: 8.sp),
                    Obx(
                      () {
                        final String imageUrl =
                            controller.trainerImageUrl.value.trim();
                        final ImageProvider<Object>? profileImage =
                            buildAppCachedNetworkImageProvider(imageUrl);
                        final String ageSexLine = [
                          if (controller.trainerAge.value.trim().isNotEmpty)
                            'Age: ${controller.trainerAge.value}',
                          if (controller.trainerSex.value.trim().isNotEmpty)
                            'Sex: ${controller.trainerSex.value}',
                        ].join('  |  ');
                        final String heightWeightLine = [
                          if (controller.trainerHeight.value.trim().isNotEmpty)
                            'Height: ${measurementController.displayHeightFromMetric(controller.trainerHeight.value.trim())} ${measurementController.heightUnitLabel}',
                          if (controller.trainerWeight.value.trim().isNotEmpty)
                            'Weight: ${measurementController.displayWeightFromMetric(controller.trainerWeight.value.trim())} ${measurementController.weightUnitLabel}',
                        ].join('  |  ');

                        return SettingsInfoCard(
                          leading: CircleAvatar(
                            radius: 18.sp,
                            backgroundColor: Colors.white,
                            backgroundImage: profileImage,
                            child: profileImage == null
                                ? Icon(
                                    Icons.person_outline,
                                    size: 18.sp,
                                    color: AppColors.primarybutton,
                                  )
                                : null,
                          ),
                          title: controller.trainerName.value,
                          subtitle: controller.trainerEmail.value,
                          details: <String>[
                            ageSexLine,
                            heightWeightLine,
                            if (controller.trainerLocation.value
                                .trim()
                                .isNotEmpty)
                              'Location: ${controller.trainerLocation.value}',
                            if (controller.trainerExperienceYears.value
                                .trim()
                                .isNotEmpty)
                              'Experience: ${controller.trainerExperienceYears.value} years',
                            if (controller.trainerBio.value.trim().isNotEmpty)
                              'Bio: ${controller.trainerBio.value}',
                            if (controller.trainerSpecialties.isNotEmpty)
                              'Specialties: ${controller.trainerSpecialties.join(', ')}',
                            if (controller.trainerServices.isNotEmpty)
                              'Services: ${controller.trainerServices.join(', ')}',
                          ],
                          actionLabel: 'Edit Profile',
                          onActionTap: () async {
                            final dynamic result = await Get.toNamed(
                              AppRoute.getTrainerCreateProfile(),
                              arguments: const <String, dynamic>{
                                'editProfile': true,
                              },
                            );

                            if (result == true) {
                              await controller.loadMyProfile();
                            }
                          },
                        );
                      },
                    ),
                    SizedBox(height: 10.sp),
                    Obx(
                      () => SettingsSubscriptionBillingCard(
                        title: controller.subscriptionBillingTitle,
                        subtitle: professionalPlanAccess.subscriptionSummary,
                        statusCard: AppDrawerStatusCard(
                          creditsLabel: professionalPlanAccess
                              .compactProjectionCreditsLabel,
                          creditsCount:
                              professionalPlanAccess.statusCreditsCount,
                          expiryLabel: professionalPlanAccess
                              .compactExpiryCountdownLabel,
                          daysLeft:
                              professionalPlanAccess.cycleExpiresAt.value ==
                                      null
                                  ? null
                                  : professionalPlanAccess.cycleDaysLeft.value,
                          totalCycleDays:
                              professionalPlanAccess.effectiveCycleTotalDays > 0
                                  ? professionalPlanAccess
                                      .effectiveCycleTotalDays
                                  : null,
                          isExpired: professionalPlanAccess.isPlanExpired.value,
                        ),
                        onTap: controller.openSubscriptionBilling,
                      ),
                    ),
                    SizedBox(height: 12.sp),
                    Text(
                      'These settings affect scheduling, reminders, and client communications.',
                      style: getTextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        lineHeight: 14,
                        color: AppColors.accent,
                      ),
                    ),
                    SizedBox(height: 18.sp),
                    Text(
                      'Notifications',
                      style: getTextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        lineHeight: 20,
                        color: AppColors.uiTitle,
                      ),
                    ),
                    SizedBox(height: 6.sp),
                    Obx(
                      () => Column(
                        children: [
                          SettingsToggleTile(
                            title: 'New client message alerts',
                            subtitle:
                                'Get notified immediately when a client sends a message.',
                            value: controller.notifyNewMessages.value,
                            onChanged: (value) =>
                                controller.notifyNewMessages.value = value,
                          ),
                          SettingsToggleTile(
                            title: 'Missed check-in alerts',
                            subtitle:
                                'Alerts when a client misses a scheduled weekly or daily check-in.',
                            value: controller.notifyMissedCheckins.value,
                            onChanged: (value) =>
                                controller.notifyMissedCheckins.value = value,
                          ),
                          SettingsToggleTile(
                            title: 'Program milestone updates',
                            subtitle:
                                'Know when clients complete key program goals or phases.',
                            value: controller.notifyProgramMilestones.value,
                            onChanged: (value) => controller
                                .notifyProgramMilestones.value = value,
                          ),
                          SettingsToggleTile(
                            title: 'AI insight notifications',
                            subtitle:
                                'Receive automated suggestions based on client biometric data.',
                            value: controller.notifyAiInsights.value,
                            onChanged: (value) =>
                                controller.notifyAiInsights.value = value,
                          ),
                          SettingsToggleTile(
                            title: 'Weekly summary email',
                            subtitle:
                                'Receive automated updates based on client biometric data.',
                            value: controller.notifyWeeklySummary.value,
                            onChanged: (value) =>
                                controller.notifyWeeklySummary.value = value,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 6.sp),
                    Text(
                      'Notifications help you stay updated on client progress and engagement.',
                      style: getTextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        lineHeight: 14,
                        color: AppColors.accent,
                      ),
                    ),
                    SizedBox(height: 16.sp),
                    Text(
                      'Reminders & Automation',
                      style: getTextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        lineHeight: 20,
                        color: AppColors.uiTitle,
                      ),
                    ),
                    SizedBox(height: 6.sp),
                    Obx(
                      () => Column(
                        children: [
                          SettingsToggleTile(
                            title: 'Auto-remind clients on missed check-ins',
                            value: controller.autoRemindMissed.value,
                            onChanged: (value) =>
                                controller.autoRemindMissed.value = value,
                          ),
                          SettingsToggleTile(
                            title: 'Allow bulk reminders to multiple clients',
                            value: controller.allowBulkReminders.value,
                            onChanged: (value) =>
                                controller.allowBulkReminders.value = value,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 8.sp),
                    Text(
                      'DEFAULT REMINDER TIME',
                      style: getTextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        lineHeight: 14,
                        color: AppColors.uiMuted,
                      ),
                    ),
                    SizedBox(height: 6.sp),
                    Obx(
                      () => SettingsSelectField(
                        text: controller.defaultReminderTime.value,
                        hintText: 'Select reminder time',
                        trailingIcon: Icons.access_time,
                        onTap: () async {
                          final TimeOfDay? pickedTime = await showTimePicker(
                            context: context,
                            initialTime: _parseReminderTime(
                              controller.defaultReminderTime.value,
                            ),
                          );

                          if (pickedTime != null) {
                            controller.defaultReminderTime.value =
                                _formatReminderTime(pickedTime);
                          }
                        },
                      ),
                    ),
                    SizedBox(height: 6.sp),
                    Text(
                      'Notifications help you stay updated on client progress and engagement.',
                      style: getTextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        lineHeight: 14,
                        color: AppColors.accent,
                      ),
                    ),
                    SizedBox(height: 16.sp),
                    SettingsInfoCard(
                      leading: Container(
                        width: 34.sp,
                        height: 34.sp,
                        decoration: BoxDecoration(
                          color: AppColors.assentmint,
                          borderRadius: BorderRadius.circular(12.sp),
                        ),
                        child: Icon(Icons.lock_outline,
                            color: AppColors.primarybutton, size: 18.sp),
                      ),
                      title: 'Privacy & Data',
                      subtitle: 'Client data is private and encrypted',
                    ),
                    SizedBox(height: 10.sp),
                    const SettingsBulletRow(
                      text: 'Client data is private and encrypted',
                    ),
                    SizedBox(height: 6.sp),
                    const SettingsBulletRow(
                      text: 'Wellness-only (non-medical) usage',
                    ),
                    SizedBox(height: 18.sp),
                    SettingsInfoCard(
                      leading: Container(
                        width: 34.sp,
                        height: 34.sp,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF7F8),
                          borderRadius: BorderRadius.circular(12.sp),
                        ),
                        child: Icon(Icons.person_outline,
                            color: AppColors.primarybutton, size: 18.sp),
                      ),
                      title: 'Account Management',
                      subtitle:
                          'Deactivating your account will remove client access and pause all programs. This action is not reversible without admin support.',
                    ),
                    SizedBox(height: 12.sp),
                    Row(
                      children: [
                        Expanded(
                          child: CustomAppButton(
                            prefixIcon: LucideIcons.logOut,
                            text: 'Sign Out',
                            onPressed: () async {
                              await StorageService.logoutUser();
                              Get.offAllNamed(AppRoute.getLoginscreen());
                            },
                            fillColor: AppColors.primarybutton,
                            textColor: Colors.white,
                            suffixIcon: null,
                            fontSize: 12,
                            radious: 12,
                          ),
                        ),
                        // SizedBox(width: 10.sp),
                        // Expanded(
                        //   child: CustomAppButton(
                        //     prefixIcon: LucideIcons.userMinus2,
                        //     text: 'Deactivate ',
                        //     onPressed: () {},
                        //     fillColor: const Color(0xFFF7F4F3),
                        //     textColor: AppColors.uiBody,
                        //     borderColor: AppColors.uiBorder,
                        //     suffixIcon: null,
                        //     fontSize: 12,
                        //     radious: 8,
                        //   ),
                        // ),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _SettingsDashboardShimmer extends StatelessWidget {
  const _SettingsDashboardShimmer();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.sp, 12.sp, 16.sp, 24.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _shimmerBox(height: 18.sp, width: 46.w, radius: 10),
          SizedBox(height: 12.sp),
          _shimmerBox(height: 10.sp, width: 28.w, radius: 8),
          SizedBox(height: 8.sp),
          _shimmerCard(
            child: Row(
              children: [
                _shimmerBox(height: 36.sp, width: 36.sp, radius: 18.sp),
                SizedBox(width: 10.sp),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _shimmerBox(height: 12.sp, width: 34.w, radius: 8),
                      SizedBox(height: 5.sp),
                      _shimmerBox(height: 10.sp, width: 44.w, radius: 8),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 18.sp),
          _shimmerBox(height: 14.sp, width: 30.w, radius: 8),
          SizedBox(height: 8.sp),
          const _ShimmerToggleTile(),
          const _ShimmerToggleTile(),
          const _ShimmerToggleTile(),
          SizedBox(height: 18.sp),
          _shimmerBox(height: 14.sp, width: 38.w, radius: 8),
          SizedBox(height: 8.sp),
          const _ShimmerToggleTile(),
          const _ShimmerToggleTile(),
          SizedBox(height: 10.sp),
          _shimmerBox(height: 10.sp, width: 36.w, radius: 8),
          SizedBox(height: 6.sp),
          _shimmerCard(child: _shimmerBox(height: 18.sp, radius: 10)),
          SizedBox(height: 18.sp),
          _shimmerCard(child: _shimmerBox(height: 56.sp, radius: 12)),
          SizedBox(height: 12.sp),
          _shimmerBox(height: 42.sp, radius: 12),
        ],
      ),
    );
  }

  Widget _shimmerCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: child,
    );
  }

  Widget _shimmerBox({
    required double height,
    double? width,
    double radius = 10,
  }) {
    return AppShimmer(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

class _ShimmerToggleTile extends StatelessWidget {
  const _ShimmerToggleTile();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.sp),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppShimmer(
                  child: Container(
                    height: 12.sp,
                    decoration: BoxDecoration(
                      color: AppColors.shimmerBase,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                SizedBox(height: 5.sp),
                AppShimmer(
                  child: Container(
                    height: 10.sp,
                    width: 60.w,
                    decoration: BoxDecoration(
                      color: AppColors.shimmerBase,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.sp),
          AppShimmer(
            child: Container(
              width: 44,
              height: 22,
              decoration: BoxDecoration(
                color: AppColors.shimmerBase,
                borderRadius: BorderRadius.circular(22),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
