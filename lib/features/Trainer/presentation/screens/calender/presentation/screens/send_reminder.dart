import 'package:biovue/features/Trainer/presentation/screens/calender/controllers/send_reminder_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/colors.dart';

import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_delivery_option.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_form_field.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_option_card.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_option_popup.dart';

class SendReminderScreen extends StatelessWidget {
  final int? clientId;
  final String? clientName;

  const SendReminderScreen({super.key, this.clientId, this.clientName});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<SendReminderController>()
        ? Get.find<SendReminderController>()
        : Get.put(SendReminderController(initialClientId: clientId));
    controller.setInitialClientId(clientId, clientName: clientName);

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Send Reminder',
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
      body: Padding(
        padding: EdgeInsets.all(16.sp),
        child: SendReminderForm(controller: controller),
      ),
    );
  }
}

class SendReminderSheet extends StatelessWidget {
  final int? clientId;
  final String? clientName;

  const SendReminderSheet({super.key, this.clientId, this.clientName});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<SendReminderController>()
        ? Get.find<SendReminderController>()
        : Get.put(SendReminderController(initialClientId: clientId));
    controller.setInitialClientId(clientId, clientName: clientName);
    final double sheetHeight = MediaQuery.of(context).size.height * 0.85;

    return Container(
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
                    'Send Reminder',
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
            Expanded(child: SendReminderForm(controller: controller)),
          ],
        ),
      ),
    );
  }
}

class SendReminderForm extends StatelessWidget {
  final SendReminderController controller;

  const SendReminderForm({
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
            'Nudge your clients toward their goals.',
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              lineHeight: 16,
              color: AppColors.uiSubtitle,
            ),
          ),
          SizedBox(height: 14.sp),
          CalendarFormField(
            label: 'Clients',
            child: Obx(
              () {
                final bool isLoading = controller.isLoadingClients.value;
                final bool isLocked = controller.isClientLocked.value;
                final List<String> options = controller.clientOptions;
                final bool canSelect =
                    !isLocked && !isLoading && options.isNotEmpty;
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
                      trailingIcon: canSelect
                          ? Icons.keyboard_arrow_down
                          : null,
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
          Text(
            'REMINDER TYPE',
            style: getTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              lineHeight: 14,
              color: AppColors.uiMuted,
            ),
          ),
          SizedBox(height: 8.sp),
          Obx(
            () => Column(
              children: SendReminderController.reminderTypes
                  .map(
                    (type) => Padding(
                      padding: EdgeInsets.only(bottom: 8.sp),
                      child: CalendarOptionCard(
                        label: type,
                        selected: controller.selectedReminderType.value == type,
                        onTap: () => controller.updateReminderType(type),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          SizedBox(height: 12.sp),
          CalendarFormField(
            label: 'Message',
            child: CalendarTextAreaField(
              controller: controller.reminderMessageController,
              hintText: 'Type your motivation message here...',
              maxLines: 4,
            ),
          ),
          SizedBox(height: 12.sp),
          Text(
            'DELIVERY METHOD',
            style: getTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              lineHeight: 14,
              color: AppColors.uiMuted,
            ),
          ),
          SizedBox(height: 8.sp),
          Obx(
            () => Wrap(
              spacing: 16.sp,
              runSpacing: 8.sp,
              children: SendReminderController.deliveryOptions
                  .map(
                    (option) => CalendarDeliveryOption(
                      label: option,
                      selected: controller.deliveryMethods.contains(option),
                      onTap: () => controller.toggleDeliveryMethod(option),
                    ),
                  )
                  .toList(),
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
                    ? 'Sending...'
                    : controller.isLoadingClients.value
                        ? 'Loading Clients...'
                        : 'Send Reminder',
                onPressed: controller.isSubmitting.value ||
                        controller.isLoadingClients.value
                    ? () {}
                    : controller.submitSendReminder,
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
    );
  }
}
