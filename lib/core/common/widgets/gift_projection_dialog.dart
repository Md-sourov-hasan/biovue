import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/controllers/overview_stats_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

Future<void> showGiftProjectionDialog({
  required BuildContext context,
  required int userId,
  required String clientName,
}) {
  final TextEditingController amountController = TextEditingController(text: '1');
  final OverviewStatsController statsController = Get.find<OverviewStatsController>();
  final String clientEmail = '${clientName.toLowerCase().replaceAll(' ', '')}@example.com';
  final String avatarChar = clientName.trim().isNotEmpty ? clientName.trim()[0].toUpperCase() : 'U';

  return Get.dialog<void>(
    Dialog(
      insetPadding: EdgeInsets.all(20.sp),
      backgroundColor: AppColors.uiModalSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.sp),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.sp),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Gift Projection',
                  style: getTextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    lineHeight: 22,
                    color: AppColors.uiTitle,
                  ),
                ),
                GestureDetector(
                  onTap: () => Get.back<void>(),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18.sp,
                    color: AppColors.uiMuted,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.sp),

            // Gifting To Card
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.sp),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12.sp),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GIFTING TO',
                    style: getTextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF94A3B8),
                    ),
                  ),
                  SizedBox(height: 8.sp),
                  Row(
                    children: [
                      Container(
                        width: 38.sp,
                        height: 38.sp,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFE0F2FE),
                        ),
                        child: Center(
                          child: Text(
                            avatarChar,
                            style: getTextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0284C7),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.sp),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              clientName,
                              style: getTextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.uiTitle,
                              ),
                            ),
                            SizedBox(height: 2.sp),
                            Text(
                              clientEmail,
                              style: getTextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w400,
                                color: AppColors.uiMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.sp),

            // Projection Amount Label
            Text(
              'Projection Amount',
              style: getTextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.uiTitle,
              ),
            ),
            SizedBox(height: 8.sp),

            // Numeric Input Field
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 10.sp),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.sp),
                  borderSide: const BorderSide(color: Color(0xFFD0D5DD)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.sp),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.sp),
                  borderSide: const BorderSide(color: Color(0xFF18A0A8), width: 1.5),
                ),
              ),
              style: getTextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.uiTitle,
              ),
            ),
            SizedBox(height: 20.sp),

            // Confirm Gift Button
            SizedBox(
              width: double.infinity,
              child: InkWell(
                onTap: () async {
                  final String text = amountController.text.trim();
                  if (text.isEmpty) {
                    EasyLoading.showInfo('Please enter a valid amount.');
                    return;
                  }
                  final int? parsedAmount = int.tryParse(text);
                  if (parsedAmount == null || parsedAmount <= 0) {
                    EasyLoading.showInfo('Amount must be a positive integer.');
                    return;
                  }

                  // Hit gift credit API
                  final bool success = await statsController.giftCredit(
                    receiverId: userId,
                    amount: parsedAmount,
                  );

                  if (success) {
                    Get.back<void>();
                  }
                },
                borderRadius: BorderRadius.circular(12.sp),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12.sp),
                  decoration: BoxDecoration(
                    color: const Color(0xFF18A0A8),
                    borderRadius: BorderRadius.circular(12.sp),
                  ),
                  child: Text(
                    'Confirm Gift',
                    textAlign: TextAlign.center,
                    style: getTextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      lineHeight: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    barrierDismissible: true,
  );
}
