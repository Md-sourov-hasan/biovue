import 'package:biovue/features/Trainer/presentation/screens/calender/controllers/schedule_checkin_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_form_field.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_option_popup.dart';

class SheduleCheckinScreen extends StatelessWidget {
  const SheduleCheckinScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ScheduleCheckinController>()
        ? Get.find<ScheduleCheckinController>()
        : Get.put(ScheduleCheckinController());

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Schedule Check-in',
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
            Text(
              'Set up a one-on-one session with your client.',
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                lineHeight: 16,
                color: AppColors.uiSubtitle,
              ),
            ),
            SizedBox(height: 16.sp),
            CalendarFormField(
              label: 'Clients',
              child: Obx(
                () {
                  final bool isLoading = controller.isLoadingClients.value;
                  final List<String> options = controller.clientOptions;
                  final bool canSelect = !isLoading && options.isNotEmpty;
                  final String displayText =
                      isLoading ? 'Loading clients...' : controller.selectedClient.value;
                  final String hintText = isLoading
                      ? 'Loading clients...'
                      : options.isEmpty
                          ? 'No clients available'
                          : 'Select client';

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CalendarSelectField(
                        text: displayText,
                        hintText: hintText,
                        trailingIcon:
                            canSelect ? Icons.keyboard_arrow_down : null,
                        onTap: canSelect
                            ? () => showCalendarOptionPopup(
                                  context: context,
                                  title: 'Clients',
                                  options: options,
                                  selected: controller.selectedClient.value,
                                  onSelect: controller.updateClient,
                                )
                            : null,
                      ),
                      if (controller.clientsError.value.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: 6.sp),
                          child: Text(
                            controller.clientsError.value,
                            style: getTextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              lineHeight: 14,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            SizedBox(height: 12.sp),
            CalendarFormField(
              label: 'Date',
              child: Obx(
                () => CalendarSelectField(
                  text: controller.scheduleDate.value,
                  hintText: 'mm/dd/yy',
                  trailingIcon: Icons.calendar_today_outlined,
                  onTap: () => _selectDate(context, controller),
                ),
              ),
            ),
            SizedBox(height: 12.sp),
            CalendarFormField(
              label: 'Time',
              child: Obx(
                () => CalendarSelectField(
                  text: controller.scheduleTime.value,
                  hintText: 'Select time',
                  trailingIcon: Icons.access_time,
                  onTap: () => _selectTime(context, controller),
                ),
              ),
            ),
            SizedBox(height: 12.sp),
            CalendarFormField(
              label: 'Check - in Type',
              child: Obx(
                () => CalendarSelectField(
                  text: controller.selectedCheckinType.value,
                  hintText: 'Select type',
                  trailingIcon: Icons.keyboard_arrow_down,
                  onTap: () => showCalendarOptionPopup(
                    context: context,
                    title: 'Check-in Type',
                    options: ScheduleCheckinController.checkinTypes,
                    selected: controller.selectedCheckinType.value,
                    onSelect: controller.updateCheckinType,
                  ),
                ),
              ),
            ),
            SizedBox(height: 12.sp),
            CalendarFormField(
              label: 'Private Note  (Trainer Only)',
              child: CalendarTextAreaField(
                controller: controller.scheduleNoteController,
                hintText: 'Type your motivation message here...',
                maxLines: 4,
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
              ],
            ),
            SizedBox(height: 10.sp),
            Obx(
              () => SizedBox(
                width: double.infinity,
                child: CustomAppButton(
                  text: controller.isSubmitting.value
                      ? 'Submitting...'
                      : controller.isLoadingClients.value
                          ? 'Loading Clients...'
                          : 'Schedule Check-in',
                  onPressed: controller.isSubmitting.value ||
                          controller.isLoadingClients.value
                      ? () {}
                      : controller.submitScheduleCheckin,
                  fillColor: controller.isSubmitting.value ||
                          controller.isLoadingClients.value
                      ? AppColors.uiBorder
                      : AppColors.primarybutton,
                  textColor: controller.isSubmitting.value ||
                          controller.isLoadingClients.value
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
      ),
    );
  }

  Future<void> _selectDate(
    BuildContext context,
    ScheduleCheckinController controller,
  ) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      controller.updateScheduleDate(DateFormat('MM/dd/yy').format(picked));
    }
  }

  Future<void> _selectTime(
    BuildContext context,
    ScheduleCheckinController controller,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      controller.updateScheduleTime(picked.format(context));
    }
  }
}
