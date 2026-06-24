import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/controllers/calender_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/presentation/screens/event_details.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/presentation/screens/shedule_checkin.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/presentation/screens/send_reminder.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_action_button.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_activity_card.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_add_card.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_filter_button.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_option_popup.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_section_header.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_segmented_control.dart';

class CalenderDashboard extends StatelessWidget {
  const CalenderDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<CalenderController>()
        ? Get.find<CalenderController>()
        : Get.put(CalenderController());

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      appBar: const GlobalAppBar(
        // showMenuIcon: true,
        showUserActions: true,
        hasNotification: true,
        notificationDestination: AppBarNotificationDestination.trainer,
      ),
      drawer: const GlobalAppDrawer(),
      body: RefreshIndicator(
        onRefresh: () => controller.fetchActivities(
          focusDate: controller.focusedDate.value,
        ),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16.sp, 12.sp, 16.sp, 24.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CalendarSectionHeader(
                title: 'Calendar',
                subtitle: 'Manage check-ins, workouts, and reminders',
              ),
              SizedBox(height: 14.sp),
              Wrap(
                spacing: 10.sp,
                runSpacing: 10.sp,
                children: [
                  CalendarActionButton(
                    label: 'Add Reminder',
                    onTap: () => Get.to(() => const SendReminderScreen()),
                  ),
                  CalendarActionButton(
                    label: 'Schedule Check-in',
                    onTap: () => Get.to(() => const SheduleCheckinScreen()),
                    isPrimary: true,
                  ),
                ],
              ),
              SizedBox(height: 12.sp),
              Obx(
                () => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      CalendarSegmentedControl(
                        options: CalenderController.viewOptions,
                        selected: controller.viewMode.value,
                        onChanged: controller.updateViewMode,
                      ),
                      SizedBox(width: 12.sp),
                      CalendarFilterButton(
                        label: 'Status',
                        icon: Icons.filter_alt_outlined,
                        onTap: () => showCalendarOptionPopup(
                          context: context,
                          title: 'Status',
                          options: CalenderController.statusOptions,
                          selected: controller.statusFilter.value,
                          onSelect: controller.updateStatusFilter,
                        ),
                      ),
                      SizedBox(width: 8.sp),
                      CalendarFilterButton(
                        label: 'Sort',
                        icon: Icons.swap_vert,
                        onTap: () => showCalendarOptionPopup(
                          context: context,
                          title: 'Sort',
                          options: CalenderController.sortOptions,
                          selected: controller.sortOption.value,
                          onSelect: controller.updateSortOption,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.sp),
              Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 12.sp, vertical: 12.sp),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.sp),
                  border: Border.all(color: AppColors.uiBorder),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: controller.goToPreviousRange,
                      icon: Icon(Icons.chevron_left, size: 18.sp),
                      visualDensity: VisualDensity.compact,
                      splashRadius: 18.sp,
                    ),
                    Expanded(
                      child: Center(
                        child: Obx(
                          () => Text(
                            controller.dateRangeLabel.value,
                            style: getTextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              lineHeight: 16,
                              color: AppColors.uiBody,
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: controller.goToNextRange,
                      icon: Icon(Icons.chevron_right, size: 18.sp),
                      visualDensity: VisualDensity.compact,
                      splashRadius: 18.sp,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.sp),
              Obx(
                () => Row(
                  children: [
                    Text(
                      'Activities',
                      style: getTextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        lineHeight: 22,
                        color: AppColors.uiTitle,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${controller.filteredActivities.length} Tasks',
                      style: getTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        lineHeight: 16,
                        color: AppColors.primarybutton,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.sp),
              Obx(
                () {
                  if (controller.isLoadingActivities.value) {
                    return const _CalendarLoadingList();
                  }

                  if (controller.activitiesError.value.isNotEmpty &&
                      controller.filteredActivities.isEmpty) {
                    return Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.sp),
                          child: Text(
                            controller.activitiesError.value,
                            style: getTextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              lineHeight: 16,
                              color: Colors.red.shade600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        TextButton(
                          onPressed: controller.fetchActivities,
                          child: const Text('Retry'),
                        ),
                        CalendarAddCard(
                          onTap: () =>
                              Get.to(() => const SheduleCheckinScreen()),
                        ),
                      ],
                    );
                  }

                  if (controller.filteredActivities.isEmpty) {
                    return Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(14.sp),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.sp),
                            border: Border.all(color: AppColors.uiBorder),
                          ),
                          child: Text(
                            'No activities found.',
                            textAlign: TextAlign.center,
                            style: getTextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              lineHeight: 16,
                              color: AppColors.uiMuted,
                            ),
                          ),
                        ),
                        SizedBox(height: 10.sp),
                        CalendarAddCard(
                          onTap: () =>
                              Get.to(() => const SheduleCheckinScreen()),
                        ),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      ...controller.filteredActivities.map(
                        (activity) => Padding(
                          padding: EdgeInsets.only(bottom: 10.sp),
                          child: CalendarActivityCard(
                            activity: activity,
                            onTap: () => Get.to(
                              () => EventDetailsScreen(activity: activity),
                            ),
                          ),
                        ),
                      ),
                      CalendarAddCard(
                        onTap: () => Get.to(() => const SheduleCheckinScreen()),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarLoadingList extends StatelessWidget {
  const _CalendarLoadingList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _ShimmerCard(height: 88),
        SizedBox(height: 10.sp),
        const _ShimmerCard(height: 88),
        SizedBox(height: 10.sp),
        const _ShimmerCard(height: 88),
      ],
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height.sp,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: const _ShimmerBlock(),
    );
  }
}

class _ShimmerBlock extends StatelessWidget {
  const _ShimmerBlock();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Padding(
        padding: EdgeInsets.all(12.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _ShimmerLine(widthFactor: 0.5, height: 12),
            SizedBox(height: 8),
            _ShimmerLine(widthFactor: 0.85, height: 10),
            SizedBox(height: 8),
            _ShimmerLine(widthFactor: 0.7, height: 10),
          ],
        ),
      ),
    );
  }
}

class _ShimmerLine extends StatelessWidget {
  const _ShimmerLine({required this.widthFactor, required this.height});

  final double widthFactor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: constraints.maxWidth * widthFactor,
          height: height.sp,
          decoration: BoxDecoration(
            color: AppColors.shimmerBase,
            borderRadius: BorderRadius.circular(10.sp),
          ),
        );
      },
    );
  }
}
