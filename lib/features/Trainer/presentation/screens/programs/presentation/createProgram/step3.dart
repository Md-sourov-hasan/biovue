import 'package:biovue/features/Trainer/presentation/screens/programs/controllers/program_create_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_form_fields.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_spinner_field.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_select_tile.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_step_scaffold.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/presentation/createProgram/setp4.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/presentation/dashboard_program.dart';

class ProgramStep3 extends StatelessWidget {
  const ProgramStep3({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProgramCreateController>();

    return ProgramStepScaffold(
      stepLabel: 'Step 3 Of 4',
      title: 'Nutrition & Supplements',
      subtitle: '',
      onBack: () => Get.back(),
      onNext: () => Get.to(() => const ProgramStep4()),
      onCancel: () => Get.offAll(() => const DashboardProgram()),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'A. Wellness Macros (Optional)',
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
            () => ProgramFormField(
              label: 'Calories (Kcal)',
              child: ProgramSpinnerField(
                value: controller.calories.value,
                hint: 'E.G. 2000',
                minValue: 0,
                maxValue: 3000,
                step: 50,
                onChanged: controller.updateCalories,
              ),
            ),
          ),
          Obx(
            () => ProgramFormField(
              label: 'Protein (G)',
              child: ProgramSpinnerField(
                value: controller.protein.value,
                hint: 'E.G. 160',
                minValue: 0,
                maxValue: 300,
                step: 5,
                onChanged: controller.updateProtein,
              ),
            ),
          ),
          Obx(
            () => ProgramFormField(
              label: 'Carbs (G)',
              child: ProgramSpinnerField(
                value: controller.carbs.value,
                hint: 'E.G. 200',
                minValue: 0,
                maxValue: 400,
                step: 10,
                onChanged: controller.updateCarbs,
              ),
            ),
          ),
          Obx(
            () => ProgramFormField(
              label: 'Fat (G)',
              child: ProgramSpinnerField(
                value: controller.fat.value,
                hint: 'E.G. 70',
                minValue: 0,
                maxValue: 150,
                step: 5,
                onChanged: controller.updateFat,
              ),
            ),
          ),
          SizedBox(height: 12.sp),
          Text(
            'B. Supplements (Optional)',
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
              children: controller.supplementItemOptions
                  .map(
                    (option) => ProgramSelectableTile(
                      label: option,
                      selected: controller.supplementItems.contains(option),
                      onTap: () => controller.toggleSupplementItem(option),
                      showCheckbox: true,
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
