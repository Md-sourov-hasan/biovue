import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/User/presentation/menubar/user_menubar.dart';
import 'package:biovue/features/User/presentation/schedule_reminders/controllers/user_schedule_reminders_controller.dart';
import 'package:biovue/features/User/presentation/schedule_reminders/models/user_checkin_model.dart';
import 'package:biovue/features/User/presentation/schedule_reminders/models/user_reminder_model.dart';
import 'package:biovue/features/User/widgets/user_plan_feature_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class UserScheduleRemindersScreen extends StatelessWidget {
  const UserScheduleRemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UserScheduleRemindersController());

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: GlobalAppBar(
        showMenuIcon: true,
        showUserActions: true,
        hasNotification: false,
      ),
      drawer: const UserMenuBar(selectedIndex: 6),
      body: SafeArea(
        child: UserPlanFeatureGate(
          feature: UserPlanFeature.scheduleReminders,
          child: RefreshIndicator(
            color: const Color(0xFF15A7A5),
            onRefresh: controller.fetchData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Title
                Text(
                  'Schedule & Reminders',
                  style: appBoldStyle(
                    fontSize: 22,
                    color: const Color(0xFF1F2D2E),
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Keep track of your training sessions and daily reminders.',
                  style: appRegularStyle(
                    fontSize: 13,
                    color: const Color(0xFF6B7A7B),
                  ),
                ),
                SizedBox(height: 24.h),

                Obx(() {
                  if (controller.isLoading.value &&
                      controller.checkins.isEmpty &&
                      controller.reminders.isEmpty) {
                    return SizedBox(
                      height: MediaQuery.sizeOf(context).height * 0.5,
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF15A7A5),
                        ),
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Section 1: Upcoming Check-ins
                      _buildSectionHeader(
                        icon: LucideIcons.calendar,
                        title: 'Upcoming Check-ins',
                      ),
                      SizedBox(height: 12.h),
                      if (controller.checkins.isEmpty)
                        _buildEmptyState('No upcoming check-ins scheduled.')
                      else ...[
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: controller.showAllCheckins.value
                              ? controller.checkins.length
                              : (controller.checkins.length > 2
                                  ? 2
                                  : controller.checkins.length),
                          itemBuilder: (context, index) {
                            return _buildCheckinCard(
                              context,
                              controller.checkins[index],
                            );
                          },
                        ),
                        if (controller.checkins.length > 2) ...[
                          SizedBox(height: 8.h),
                          Align(
                            alignment: Alignment.center,
                            child: TextButton(
                              onPressed: () {
                                controller.showAllCheckins.value =
                                    !controller.showAllCheckins.value;
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFF15A7A5),
                                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                              ),
                              child: Text(
                                controller.showAllCheckins.value
                                    ? 'Show Less'
                                    : 'View All',
                                style: appSemiBoldStyle(
                                  fontSize: 13,
                                  color: const Color(0xFF15A7A5),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                      SizedBox(height: 28.h),

                      // Section 2: Last 5 Reminders
                      _buildSectionHeader(
                        icon: LucideIcons.bell,
                        title: 'Last 5 Reminders',
                      ),
                      SizedBox(height: 12.h),
                      if (controller.reminders.isEmpty)
                        _buildEmptyState('No reminders found.')
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: controller.reminders.length,
                          separatorBuilder: (_, __) => SizedBox(height: 12.h),
                          itemBuilder: (context, index) {
                            return _buildReminderCard(
                              context,
                              controller.reminders[index],
                            );
                          },
                        ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildSectionHeader({required IconData icon, required String title}) {
    return Row(
      children: [
        Icon(
          icon,
          color: const Color(0xFF15A7A5),
          size: 20.w,
        ),
        SizedBox(width: 8.w),
        Text(
          title,
          style: appSemiBoldStyle(
            fontSize: 16,
            color: const Color(0xFF1F2D2E),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE1E8F0)),
      ),
      child: Center(
        child: Text(
          message,
          style: appRegularStyle(
            fontSize: 13,
            color: const Color(0xFF6B7A7B),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckinCard(BuildContext context, UserCheckinItemModel checkin) {
    final String formattedDate = DateFormat('MMM dd, yyyy').format(checkin.startAt);
    final String formattedTime = DateFormat('hh:mm a').format(checkin.startAt);

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE1E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10243E).withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                checkin.checkInType,
                style: appSemiBoldStyle(
                  fontSize: 14,
                  color: const Color(0xFF1F2D2E),
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(6.r),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Text(
                  checkin.status,
                  style: appSemiBoldStyle(
                    fontSize: 11,
                    color: const Color(0xFFD97706),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 14.w,
                color: const Color(0xFF8A9A9B),
              ),
              SizedBox(width: 6.w),
              Text(
                formattedDate,
                style: appRegularStyle(
                  fontSize: 12,
                  color: const Color(0xFF6B7A7B),
                ),
              ),
              SizedBox(width: 14.w),
              Icon(
                Icons.access_time_outlined,
                size: 14.w,
                color: const Color(0xFF8A9A9B),
              ),
              SizedBox(width: 6.w),
              Text(
                formattedTime,
                style: appRegularStyle(
                  fontSize: 12,
                  color: const Color(0xFF6B7A7B),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Text(
                'Scheduled By: ',
                style: appRegularStyle(
                  fontSize: 12,
                  color: const Color(0xFF8A9A9B),
                ),
              ),
              Text(
                checkin.scheduledBy,
                style: appMediumStyle(
                  fontSize: 12,
                  color: const Color(0xFF1F2D2E),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _showCheckinDetails(context, checkin),
                child: Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Icon(
                    Icons.visibility_outlined,
                    color: const Color(0xFF15A7A5),
                    size: 16.w,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard(BuildContext context, UserReminderItemModel reminder) {
    final String formattedDate = DateFormat('MMM dd').format(reminder.startAt);

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE1E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10243E).withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: const BoxDecoration(
              color: Color(0xFFE6F5F5),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                LucideIcons.quote,
                color: const Color(0xFF15A7A5),
                size: 18.w,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      reminder.category.toUpperCase(),
                      style: appBoldStyle(
                        fontSize: 12,
                        color: const Color(0xFF15A7A5),
                      ).copyWith(letterSpacing: 0.5),
                    ),
                    const Spacer(),
                    Text(
                      formattedDate,
                      style: appRegularStyle(
                        fontSize: 11,
                        color: const Color(0xFF8A9A9B),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Text(
                  reminder.message,
                  style: appRegularStyle(
                    fontSize: 13,
                    color: const Color(0xFF2C3E50),
                    lineHeight: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCheckinDetails(BuildContext context, UserCheckinItemModel checkin) {
    final String formattedDate = DateFormat('MMMM dd, yyyy').format(checkin.startAt);
    final String formattedTime = DateFormat('hh:mm a').format(checkin.startAt);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            checkin.checkInType,
            style: appBoldStyle(fontSize: 16, color: const Color(0xFF1F2D2E)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Date', formattedDate),
              SizedBox(height: 8.h),
              _buildDetailRow('Time', formattedTime),
              SizedBox(height: 8.h),
              _buildDetailRow('Status', checkin.status),
              SizedBox(height: 8.h),
              _buildDetailRow('Scheduled By', checkin.scheduledBy),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Close',
                style: appSemiBoldStyle(
                  fontSize: 14,
                  color: const Color(0xFF15A7A5),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100.w,
          child: Text(
            '$label:',
            style: appRegularStyle(fontSize: 13, color: const Color(0xFF6B7A7B)),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: appMediumStyle(fontSize: 13, color: const Color(0xFF1F2D2E)),
          ),
        ),
      ],
    );
  }
}
