import 'package:biovue/features/Trainer/presentation/screens/programs/controllers/program_create_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_info_banner.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_select_tile.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_step_scaffold.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/presentation/createProgram/step3.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/presentation/dashboard_program.dart';

class ProgramStep2 extends StatelessWidget {
  const ProgramStep2({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProgramCreateController>();

    return ProgramStepScaffold(
      stepLabel: 'Step 2 Of 4',
      title: 'Goals & Focus',
      subtitle: '',
      onBack: () => Get.back(),
      onNext: () {
        if (controller.validateStep2()) {
          Get.to(() => const ProgramStep3());
        }
      },
      onCancel: () => Get.offAll(() => const DashboardProgram()),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'A. Habit Focus Areas',
            style: getTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              lineHeight: 18,
              color: AppColors.uiTitle,
            ),
          ),
          SizedBox(height: 4.sp),
          Text(
            'Select Up To 3',
            style: getTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              lineHeight: 14,
              color: AppColors.uiSubtitle,
            ),
          ),
          SizedBox(height: 8.sp),
          Obx(
            () => Column(
              children: controller.habitFocusOptions
                  .map(
                    (option) => ProgramSelectableTile(
                      label: option,
                      selected: controller.habitFocusAreas.contains(option),
                      onTap: () => controller.toggleHabitFocus(option),
                    ),
                  )
                  .toList(),
            ),
          ),
          SizedBox(height: 12.sp),
          Text(
            'B. Program Focus',
            style: getTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              lineHeight: 18,
              color: AppColors.uiTitle,
            ),
          ),
          SizedBox(height: 8.sp),
          Obx(
            () => Column(
              children: controller.programFocusOptions
                  .map(
                    (option) => ProgramSelectableTile(
                      label: option,
                      selected: controller.programFocus.value == option,
                      onTap: () => controller.updateProgramFocus(option),
                    ),
                  )
                  .toList(),
            ),
          ),
          SizedBox(height: 12.sp),
          Text(
            'C. Focus Areas',
            style: getTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              lineHeight: 18,
              color: AppColors.uiTitle,
            ),
          ),
          SizedBox(height: 8.sp),
          Obx(
            () => Column(
              children: controller.focusAreaOptions
                  .map(
                    (option) => ProgramSelectableTile(
                      label: option,
                      selected: controller.focusAreas.contains(option),
                      onTap: () => controller.toggleFocusArea(option),
                      showCheckbox: true,
                    ),
                  )
                  .toList(),
            ),
          ),
          SizedBox(height: 12.sp),
          Text(
            'D. Habit Focus',
            style: getTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              lineHeight: 18,
              color: AppColors.uiTitle,
            ),
          ),
          SizedBox(height: 8.sp),
          Obx(
            () => Column(
              children: controller.habitFocusDetailOptions
                  .map(
                    (option) => ProgramSelectableTile(
                      label: option,
                      selected: controller.habitFocus.contains(option),
                      onTap: () => controller.toggleHabitFocusDetail(option),
                      showCheckbox: true,
                    ),
                  )
                  .toList(),
            ),
          ),
          SizedBox(height: 12.sp),
          const ProgramInfoBanner(
            text:
                'These goals guide insights and progress tracking. Clients can view goals but cannot edit them.',
          ),
        ],
      ),
    );
  }
}
