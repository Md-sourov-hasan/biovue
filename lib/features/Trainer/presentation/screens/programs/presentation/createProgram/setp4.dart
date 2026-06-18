import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/controllers/program_create_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_info_banner.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_created_dialog.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_step_scaffold.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/presentation/assign_program.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/presentation/dashboard_program.dart';
import 'package:biovue/routes/app_routes.dart';

class ProgramStep4 extends StatelessWidget {
  const ProgramStep4({super.key});

  ProgramCreateController _controller() {
    if (Get.isRegistered<ProgramCreateController>()) {
      return Get.find<ProgramCreateController>();
    }
    return Get.put(ProgramCreateController());
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller();

    return Obx(
      () => ProgramStepScaffold(
        stepLabel: 'Step 4 Of 4',
        title: 'Review Program',
        subtitle: '',
        onBack: () => Get.back(),
        onNext: () async {
          final bool isSuccess = await controller.submitProgram();
          if (!isSuccess) {
            return;
          }

          final String programName = controller.nameController.text.trim();
          await showProgramCreatedDialog(
            context: context,
            programName: programName.isEmpty ? 'Program' : programName,
            onAssign: () => Get.to(
              () => AssignProgram(
                programId: controller.createdProgramId.value,
                programName: programName.isEmpty ? 'Program' : programName,
              ),
            ),
            onReturn: () => Get.offAllNamed(AppRoute.programs),
          );

          if (Get.isRegistered<ProgramCreateController>()) {
            Get.delete<ProgramCreateController>();
          }
        },
        onCancel: () => Get.offAll(() => const DashboardProgram()),
        nextLabel:
            controller.isSubmitting.value ? 'Submitting...' : 'Create Program',
        isNextLoading: controller.isSubmitting.value,
        body: () {
          final String name = controller.nameController.text.trim();
          final String meta =
              '${controller.durationValue.value} • ${controller.primaryGoal.value}';

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.isEmpty ? 'No name selected' : name,
                          style: getTextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            lineHeight: 20,
                            color: AppColors.uiTitle,
                          ),
                        ),
                        SizedBox(height: 4.sp),
                        Text(
                          meta,
                          style: getTextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            lineHeight: 14,
                            color: AppColors.uiSubtitle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _ProgramPill(
                    label: controller.intensity.value.isEmpty
                        ? 'No intensity'
                        : controller.intensity.value[0].toUpperCase() +
                            controller.intensity.value.substring(1),
                  ),
                ],
              ),
              SizedBox(height: 12.sp),
              _ProgramCard(
                title: 'Program Focus',
                children: [
                  _ChipWrap(
                    items: controller.programFocus.value.isEmpty
                        ? <String>[]
                        : <String>[controller.programFocus.value],
                  ),
                ],
              ),
              SizedBox(height: 10.sp),
              _ProgramCard(
                title: 'Habit Focus Areas',
                children: [
                  _ChipWrap(
                    items: controller.habitFocusAreas.isEmpty
                        ? const <String>[]
                        : controller.habitFocusAreas,
                  ),
                ],
              ),
              SizedBox(height: 10.sp),
              _ProgramCard(
                title: 'Focus Areas',
                children: [
                  _ChipWrap(
                    items: controller.focusAreas.isEmpty
                        ? const <String>[]
                        : controller.focusAreas,
                  ),
                ],
              ),
              SizedBox(height: 10.sp),
              _ProgramCard(
                title: 'Habit Focus',
                children: [
                  _ChipWrap(
                    items: controller.habitFocus.isEmpty
                        ? const <String>[]
                        : controller.habitFocus,
                  ),
                ],
              ),
              SizedBox(height: 10.sp),
              _ProgramCard(
                title: 'Supplement',
                children: [
                  _ChipWrap(
                    items: controller.supplementItems.isEmpty
                        ? const <String>[]
                        : controller.supplementItems,
                  ),
                ],
              ),
              SizedBox(height: 10.sp),
              _ProgramCard(
                title: 'Wellness Macros',
                children: [
                  _MacroRow(
                    label: 'Calories',
                    value: controller.calories.value > 0
                        ? '${controller.calories.value} kcal'
                        : 'Not set',
                  ),
                  _MacroRow(
                    label: 'Protein',
                    value: controller.protein.value > 0
                        ? '${controller.protein.value} g'
                        : 'Not set',
                  ),
                  _MacroRow(
                    label: 'Carbs',
                    value: controller.carbs.value > 0
                        ? '${controller.carbs.value} g'
                        : 'Not set',
                  ),
                  _MacroRow(
                    label: 'Fat',
                    value: controller.fat.value > 0
                        ? '${controller.fat.value} g'
                        : 'Not set',
                  ),
                ],
              ),
              SizedBox(height: 12.sp),
              const ProgramInfoBanner(
                text:
                    'These goals guide insights and progress tracking. Clients can view goals but cannot edit them.',
              ),
            ],
          );
        }(),
      ),
    );
  }
}

class _ProgramCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _ProgramCard({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: getTextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              lineHeight: 14,
              color: AppColors.uiMuted,
            ).copyWith(letterSpacing: 0.4),
          ),
          SizedBox(height: 8.sp),
          ...children,
        ],
      ),
    );
  }
}

class _ChipWrap extends StatelessWidget {
  final List<String> items;

  const _ChipWrap({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Text(
        'No selection',
        style: getTextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w400,
          lineHeight: 14,
          color: AppColors.uiSubtitle,
        ),
      );
    }

    return Wrap(
      spacing: 8.sp,
      runSpacing: 8.sp,
      children: items
          .map(
            (item) => Container(
              padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 6.sp),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.sp),
                border: Border.all(color: AppColors.uiBorder),
              ),
              child: Text(
                item,
                style: getTextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  lineHeight: 14,
                  color: AppColors.uiBody,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _ProgramPill extends StatelessWidget {
  final String label;

  const _ProgramPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 6.sp),
      decoration: BoxDecoration(
        color: AppColors.uiSuccessBg,
        borderRadius: BorderRadius.circular(20.sp),
      ),
      child: Text(
        label,
        style: getTextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          lineHeight: 14,
          color: AppColors.uiSuccessText,
        ),
      ),
    );
  }
}

class _MacroRow extends StatelessWidget {
  const _MacroRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.sp),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: getTextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                lineHeight: 14,
                color: AppColors.uiBody,
              ),
            ),
          ),
          Text(
            value,
            style: getTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              lineHeight: 14,
              color: AppColors.uiTitle,
            ),
          ),
        ],
      ),
    );
  }
}
