import 'package:biovue/features/Landingpage/home/models/calender_activity.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/controllers/reshedule_event_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_event_summary_card.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_form_field.dart';

class ResheduleEventScreen extends StatelessWidget {
  final CalendarActivity activity;

  const ResheduleEventScreen({
    super.key,
    required this.activity,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ResheduleEventController>()
        ? Get.find<ResheduleEventController>()
        : Get.put(ResheduleEventController(activity: activity));

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Reschedule Event',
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
      body: ResheduleEventContent(controller: controller),
    );
  }
}

class ResheduleEventSheet extends StatelessWidget {
  final CalendarActivity activity;

  const ResheduleEventSheet({
    super.key,
    required this.activity,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ResheduleEventController>()
        ? Get.find<ResheduleEventController>()
        : Get.put(ResheduleEventController(activity: activity));
    final double sheetHeight = MediaQuery.of(context).size.height * 0.55;

    return Container(
      height: sheetHeight,
      margin: EdgeInsets.all(16.sp),
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sp),
        boxShadow: [
          BoxShadow(
            color: AppColors.uiModalShadow,
            blurRadius: 12.sp,
            offset: Offset(0, 8.sp),
          ),
        ],
      ),
      child: SizedBox(
        height: sheetHeight,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Reschedule Event',
                    style: getTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      lineHeight: 22,
                      color: AppColors.uiTitle,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Expanded(child: ResheduleEventContent(controller: controller)),
          ],
        ),
      ),
    );
  }
}

class ResheduleEventContent extends StatelessWidget {
  final ResheduleEventController controller;

  const ResheduleEventContent({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(top: 6.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose a new time for this session.',
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              lineHeight: 16,
              color: AppColors.uiSubtitle,
            ),
          ),
          SizedBox(height: 12.sp),
          CalendarEventSummaryCard(
            name: controller.activity.clientName,
            typeLabel: controller.activity.type,
            status: controller.activity.status,
            avatarAsset: '',
          ),
          SizedBox(height: 14.sp),
          CalendarFormField(
            label: 'New Date',
            child: Obx(
              () => CalendarSelectField(
                text: controller.rescheduleDate.value,
                hintText: 'mm/dd/yy',
                trailingIcon: Icons.calendar_today_outlined,
                onTap: () => _selectDate(context, controller),
                backgroundColor: const Color(0xFFF6E8E3),
                borderColor: const Color(0xFFE3B4A4),
              ),
            ),
          ),
          SizedBox(height: 12.sp),
          CalendarFormField(
            label: 'New Time',
            child: Obx(
              () => CalendarSelectField(
                text: controller.rescheduleTime.value,
                hintText: 'Select time',
                trailingIcon: Icons.access_time,
                onTap: () => _selectTime(context, controller),
                backgroundColor: const Color(0xFFF6E8E3),
                borderColor: const Color(0xFFE3B4A4),
              ),
            ),
          ),
          SizedBox(height: 16.sp),
          Row(
            children: [
              Expanded(
                child: CustomAppButton(
                  text: 'Cancel',
                  onPressed: () => Get.back(),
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
                child: Obx(
                  () => CustomAppButton(
                    text: controller.isSubmitting.value
                        ? 'Submitting...'
                        : 'Confirm',
                    onPressed: controller.isSubmitting.value
                        ? () {}
                        : controller.submitReschedule,
                    fillColor: controller.isSubmitting.value
                        ? AppColors.uiBorder
                        : AppColors.primarybutton,
                    textColor: controller.isSubmitting.value
                        ? AppColors.uiMuted
                        : Colors.white,
                    suffixIcon: null,
                    fontSize: 14,
                    radious: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate(
    BuildContext context,
    ResheduleEventController controller,
  ) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      controller.updateRescheduleDate(DateFormat('MM/dd/yy').format(picked));
    }
  }

  Future<void> _selectTime(
    BuildContext context,
    ResheduleEventController controller,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      controller.updateRescheduleTime(picked.format(context));
    }
  }
}
