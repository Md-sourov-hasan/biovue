import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/core.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/controllers/habit_controller.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/habit_log_dropdown_field.dart';
import 'package:biovue/features/User/widgets/user_appbar.dart';
import 'package:biovue/features/User/widgets/user_plan_feature_gate.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HabitLoggingScreen extends StatelessWidget {
  const HabitLoggingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<HabitController>()
        ? Get.find<HabitController>()
        : Get.put(HabitController());
    final detail = controller.currentDetail;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: UserSectionAppBar(
        backLabel: 'Back to Habit',
        onBack: Get.back,
      ),
      body: SafeArea(
        child: UserPlanFeatureGate(
          feature: UserPlanFeature.habits,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFD7E3F5)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 52,
                        width: 52,
                        decoration: BoxDecoration(
                          color: detail.title == 'Nutrition' ||
                                  detail.title == 'Stress'
                              ? const Color(0xFFE6F7F7)
                              : const Color(0xFFEAF1FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: detail.title == 'Nutrition' ||
                                    detail.title == 'Stress'
                                ? const Color(0xFFBEE8EA)
                                : const Color(0xFFCFE0FA),
                          ),
                        ),
                        child: Icon(
                          detail.icon,
                          size: 24,
                          color: detail.title == 'Nutrition' ||
                                  detail.title == 'Stress'
                              ? const Color(0xFF0EA5A8)
                              : const Color(0xFF2563EB),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          detail.logTitle,
                          style: appBoldStyle(
                            fontSize: 18,
                            lineHeight: 24,
                            color: const Color(0xFF17324D),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: Get.back,
                        child: const Icon(
                          Icons.close,
                          size: 22,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                if (controller.canSyncCurrentHabitFromDevice) ...[
                  Obx(
                    () => SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: controller.isSyncingFromDevice.value
                            ? null
                            : controller.syncCurrentHabitFromDevice,
                        icon: controller.isSyncingFromDevice.value
                            ? const SizedBox(
                                height: 16,
                                width: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF2563EB),
                                ),
                              )
                            : const Icon(
                                Icons.watch_outlined,
                                color: Color(0xFF2563EB),
                              ),
                        label: Text(
                          controller.isSyncingFromDevice.value
                              ? 'Syncing from device...'
                              : 'Sync from device',
                          style: appMediumStyle(
                            fontSize: 14,
                            lineHeight: 20,
                            color: const Color(0xFF2563EB),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFFCFE0FA)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF7FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFCFE2FF)),
                  ),
                  child: Text(
                    'Fill in what you remember today. You can sync device data first, then edit anything before saving.',
                    style: appRegularStyle(
                      fontSize: 12.5,
                      lineHeight: 18,
                      color: const Color(0xFF3D5F84),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ...detail.logFields.map(
                  (field) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: HabitLogTextField(
                      field: field,
                      controller:
                          controller.controllerForLogField(field.keyName),
                      maxLines: field.keyName == 'description' ? 4 : 1,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: CustomAppButton(
                    text: detail.logButtonText,
                    onPressed: controller.saveTodayHabit,
                    fillColor: const Color(0xFF3A6ECF),
                    textColor: Colors.white,
                    suffixIcon: null,
                    fontSize: 15.5,
                    radious: 11,
                    showShadow: false,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
