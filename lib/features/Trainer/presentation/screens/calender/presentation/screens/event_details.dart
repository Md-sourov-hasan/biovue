import 'package:biovue/features/Landingpage/home/models/calender_activity.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/controllers/calender_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/presentation/screens/reshedule_event.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/presentation/screens/send_reminder.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_event_summary_card.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_form_field.dart';

class EventDetailsScreen extends StatelessWidget {
  final CalendarActivity activity;

  const EventDetailsScreen({
    super.key,
    required this.activity,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<CalenderController>()
        ? Get.find<CalenderController>()
        : Get.put(CalenderController());

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Event Details',
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            lineHeight: 22,
            color: AppColors.uiTitle,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.sp, 16.sp, 16.sp, 24.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CalendarEventSummaryCard(
              name: activity.clientName,
              typeLabel: activity.type,
              status: activity.status,
              avatarAsset: activity.avatarAsset,
            ),
            SizedBox(height: 16.sp),
            Text(
              'Timing',
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                lineHeight: 16,
                color: AppColors.uiMuted,
              ),
            ),
            SizedBox(height: 10.sp),
            _InfoRow(
              icon: Icons.calendar_today_outlined,
              value: activity.dateLabel,
            ),
            SizedBox(height: 8.sp),
            _InfoRow(
              icon: Icons.access_time,
              value: activity.timeLabel,
            ),
            SizedBox(height: 16.sp),
            Text(
              'Subject',
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                lineHeight: 16,
                color: AppColors.uiMuted,
              ),
            ),
            SizedBox(height: 6.sp),
            Text(
              activity.title,
              style: getTextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                lineHeight: 20,
                color: AppColors.uiBody,
              ),
            ),
            SizedBox(height: 16.sp),
            CalendarFormField(
              label: 'Trainer Notes',
              child: CalendarTextAreaField(
                controller: controller.trainerNotesController,
                hintText: 'Trainer Notes',
                maxLines: 4,
              ),
            ),
            SizedBox(height: 18.sp),
            Row(
              children: [
                Expanded(
                  child: CustomAppButton(
                    text: 'Send Reminder',
                    onPressed: () => _showSendReminder(context),
                    fillColor: Colors.white,
                    textColor: AppColors.uiBody,
                    borderColor: AppColors.uiBorder,
                    suffixIcon: null,
                    fontSize: 14,
                    radious: 12,
                  ),
                ),
                SizedBox(width: 10.sp),
                Expanded(
                  child: CustomAppButton(
                    text: 'Reschedule',
                    onPressed: () => _showReschedule(context),
                    fillColor: AppColors.primarybutton,
                    textColor: Colors.white,
                    suffixIcon: null,
                    fontSize: 14,
                    radious: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showSendReminder(BuildContext context) {
    Get.to(
      () => SendReminderScreen(
        clientId: activity.clientId,
        clientName: activity.clientName,
      ),
    );
  }

  void _showReschedule(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ResheduleEventSheet(activity: activity),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16.sp, color: AppColors.uiActionIcon),
        SizedBox(width: 8.sp),
        Text(
          value,
          style: getTextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            lineHeight: 16,
            color: AppColors.uiBody,
          ),
        ),
      ],
    );
  }
}
