import 'package:biovue/core/common/widgets/contact_sales_dialog_controller.dart';
import 'package:biovue/core/core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

Future<bool?> showContactSalesDialog({
  String initialEmail = '',
  String initialMessage = '',
}) async {
  final String tag = 'contact_sales_${DateTime.now().microsecondsSinceEpoch}';
  Get.put(
    ContactSalesDialogController(
      initialEmail: initialEmail,
      initialMessage: initialMessage,
    ),
    tag: tag,
  );

  final bool? result = await Get.dialog<bool>(
    PopScope<void>(
      canPop: false,
      child: ContactSalesDialog(controllerTag: tag),
    ),
    barrierDismissible: false,
  );

  await Future<void>.delayed(const Duration(milliseconds: 250));
  if (Get.isRegistered<ContactSalesDialogController>(tag: tag)) {
    Get.delete<ContactSalesDialogController>(tag: tag, force: true);
  }

  return result;
}

class ContactSalesDialog extends StatelessWidget {
  const ContactSalesDialog({
    super.key,
    required this.controllerTag,
  });

  final String controllerTag;

  @override
  Widget build(BuildContext context) {
    final ContactSalesDialogController controller =
        Get.find<ContactSalesDialogController>(tag: controllerTag);
    final double maxHeight = MediaQuery.of(context).size.height * 0.72;

    return Dialog(
      insetPadding: EdgeInsets.all(20.sp),
      backgroundColor: AppColors.uiModalSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.sp),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.sp),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SingleChildScrollView(
            child: Form(
              key: controller.formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          'Contact Sales',
                          style: getTextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            lineHeight: 22,
                            color: AppColors.uiTitle,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.sp),
                      InkWell(
                        onTap: controller.closeDialog,
                        borderRadius: BorderRadius.circular(20.sp),
                        child: Container(
                          width: 28.sp,
                          height: 28.sp,
                          decoration: BoxDecoration(
                            color: AppColors.uiSurface,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.uiBorder),
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            size: 16.sp,
                            color: AppColors.uiMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.sp),
                  Text(
                    'Reach our team for custom pricing or enterprise setup.',
                    style: getTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      lineHeight: 17,
                      color: AppColors.uiBody,
                    ),
                  ),
                  SizedBox(height: 12.sp),
                  Text(
                    'EMAIL ADDRESS',
                    style: getTextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      lineHeight: 14,
                      color: AppColors.uiMuted,
                    ).copyWith(letterSpacing: 0.4),
                  ),
                  SizedBox(height: 8.sp),
                  TextFormField(
                    controller: controller.emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      prefixIcon: Icon(
                        Icons.email_outlined,
                        color: AppColors.uiBulletMuted,
                        size: 18.sp,
                      ),
                      hintText: 'client@email.com',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.sp),
                        borderSide: const BorderSide(color: AppColors.uiBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.sp),
                        borderSide: const BorderSide(color: AppColors.uiBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.sp),
                        borderSide: const BorderSide(
                          color: AppColors.primarybutton,
                        ),
                      ),
                    ),
                    validator: controller.validateEmail,
                  ),
                  SizedBox(height: 12.sp),
                  Text(
                    'DESCRIPTION',
                    style: getTextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      lineHeight: 14,
                      color: AppColors.uiMuted,
                    ).copyWith(letterSpacing: 0.4),
                  ),
                  SizedBox(height: 8.sp),
                  TextFormField(
                    controller: controller.messageController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Tell us what you need',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.sp),
                        borderSide: const BorderSide(color: AppColors.uiBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.sp),
                        borderSide: const BorderSide(color: AppColors.uiBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.sp),
                        borderSide: const BorderSide(
                          color: AppColors.primarybutton,
                        ),
                      ),
                    ),
                    validator: controller.validateMessage,
                  ),
                  SizedBox(height: 14.sp),
                  Obx(() {
                    final bool isEnabled = controller.isEnabled;
                    final bool isSubmitting = controller.isSubmitting.value;

                    return InkWell(
                      onTap: isEnabled ? controller.submit : null,
                      borderRadius: BorderRadius.circular(10.sp),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 12.sp),
                        decoration: BoxDecoration(
                          color: isEnabled
                              ? AppColors.primarybutton
                              : AppColors.primarybutton.withValues(
                                  alpha: 0.35,
                                ),
                          borderRadius: BorderRadius.circular(10.sp),
                        ),
                        child: Text(
                          isSubmitting ? 'Submitting...' : 'Send Request',
                          textAlign: TextAlign.center,
                          style: getTextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            lineHeight: 16,
                            color: Colors.white.withValues(
                              alpha: isEnabled ? 1 : 0.6,
                            ),
                          ),
                        ),
                      ),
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
}
