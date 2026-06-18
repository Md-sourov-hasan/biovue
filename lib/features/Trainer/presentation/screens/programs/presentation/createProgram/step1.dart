import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_form_fields.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_select_tile.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_step_scaffold.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/presentation/createProgram/step2.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/presentation/dashboard_program.dart';

import '../../controllers/program_create_controller.dart';

class ProgramStep1 extends StatelessWidget {
  const ProgramStep1({super.key});

  String _formatIntensityLabel(String value) {
    if (value.isEmpty) {
      return value;
    }
    return value[0].toUpperCase() + value.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProgramCreateController());
    return ProgramStepScaffold(
      stepLabel: 'Step 1 Of 4',
      title: 'Program Basics',
      subtitle: '',
      onBack: () => Get.back(),
      onNext: () {
        if (controller.validateStep1()) {
          Get.to(() => const ProgramStep2());
        }
      },
      onCancel: () => Get.offAll(() => const DashboardProgram()),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProgramFormField(
            label: 'Program Name',
            child: ProgramTextField(
              controller: controller.nameController,
              hint: '12-Week Fat Loss Accelerator',
              onChanged: (v) => controller.nameController.text = v,
            ),
          ),
          Obx(
            () => ProgramFormField(
              label: 'Duration',
              child: ProgramDropdownField(
                value: controller.durationOptions
                        .contains(controller.durationValue.value)
                    ? controller.durationValue.value
                    : null,
                hint: 'Select duration',
                options: controller.durationOptions,
                onChanged: controller.updateDuration,
              ),
            ),
          ),
          Obx(
            () => ProgramFormField(
              label: 'Primary Goal',
              child: ProgramDropdownField(
                value: controller.goalOptions
                        .contains(controller.primaryGoal.value)
                    ? controller.primaryGoal.value
                    : null,
                hint: 'Select primary goal',
                options: controller.goalOptions,
                onChanged: controller.updatePrimaryGoal,
              ),
            ),
          ),
          ProgramFormField(
            label: 'Primary Focus Area',
            uppercase: true,
            child: Container(
              padding: EdgeInsets.all(10.sp),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F6F4),
                borderRadius: BorderRadius.circular(12.sp),
              ),
              child: Obx(
                () => Column(
                  children: controller.intensityOptions
                      .map(
                        (option) => ProgramSelectableTile(
                          label: _formatIntensityLabel(option),
                          selected: controller.intensity.value == option,
                          onTap: () => controller.updateIntensity(option),
                          selectedColor: Colors.white,
                          unselectedColor: Colors.transparent,
                          selectedBorderColor: Colors.white,
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Icon(LucideIcons.info, size: 14.sp, color: Colors.orange),
              SizedBox(width: 6.sp),
              Expanded(
                child: Text(
                  'THIS OVERRIDES THE TEMPLATE INTENSITY',
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: Colors.orange,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
