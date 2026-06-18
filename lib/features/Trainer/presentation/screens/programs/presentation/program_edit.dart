import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/controllers/program_edit_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/controllers/programs_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_edit_widgets.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_form_fields.dart';

class ProgramEdit extends StatefulWidget {
  const ProgramEdit({
    super.key,
    required this.program,
  });

  final ProgramModel program;

  @override
  State<ProgramEdit> createState() => _ProgramEditState();
}

class _ProgramEditState extends State<ProgramEdit> {
  late final ProgramEditController controller;
  late final String controllerTag;

  @override
  void initState() {
    super.initState();
    controllerTag =
        'program-edit-${widget.program.id > 0 ? widget.program.id : 1}-${identityHashCode(this)}';
    controller = Get.put(
      ProgramEditController(
        programSetId: widget.program.id,
        initialProgram: widget.program,
      ),
      tag: controllerTag,
    );
  }

  @override
  void dispose() {
    if (Get.isRegistered<ProgramEditController>(tag: controllerTag)) {
      Get.delete<ProgramEditController>(tag: controllerTag);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      appBar: const GlobalAppBar(
        showMenuIcon: true,
        showUserActions: true,
        hasNotification: true,
        notificationDestination: AppBarNotificationDestination.trainer,
      ),
      drawer: const GlobalAppDrawer(),
      body: Obx(
        () {
          if (controller.isLoading.value && !controller.hasLoadedProgram) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }

          if (controller.loadError.value.isNotEmpty &&
              !controller.hasLoadedProgram) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(18.sp),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.loadError.value,
                      textAlign: TextAlign.center,
                      style: getTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        lineHeight: 18,
                        color: AppColors.uiBody,
                      ),
                    ),
                    SizedBox(height: 12.sp),
                    CustomAppButton(
                      text: 'Retry',
                      onPressed: () {
                        controller.fetchProgramDetails();
                      },
                      fontSize: 16,
                      suffixIcon: null,
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16.sp, 12.sp, 16.sp, 24.sp),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (controller.loadError.value.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    margin: EdgeInsets.only(bottom: 14.sp),
                    padding: EdgeInsets.all(12.sp),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.sp),
                      border: Border.all(color: AppColors.uiBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            controller.loadError.value,
                            style: getTextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              lineHeight: 16,
                              color: AppColors.uiBody,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            controller.fetchProgramDetails();
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ],
                Text(
                  'Program Basics',
                  style: getTextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w500,
                    lineHeight: 22,
                    color: AppColors.primarybutton,
                  ),
                ),
                SizedBox(height: 20.sp),
                ProgramFormField(
                  label: 'Program Name',
                  child: ProgramTextField(
                    controller: controller.nameController,
                    hint: '12-Week Fat Loss Accelerator',
                  ),
                ),
                ProgramFormField(
                  label: 'Duration',
                  child: ProgramDropdownField(
                    value: controller.duration.value.isEmpty
                        ? null
                        : controller.duration.value,
                    hint: 'Select duration',
                    options: controller.durationOptions,
                    onChanged: controller.updateDuration,
                  ),
                ),
                ProgramFormField(
                  label: 'Primary Goal',
                  child: ProgramDropdownField(
                    value: controller.primaryGoal.value.isEmpty
                        ? null
                        : controller.primaryGoal.value,
                    hint: 'Select primary goal',
                    options: controller.goalOptions,
                    onChanged: controller.updatePrimaryGoal,
                  ),
                ),
                Text(
                  'Target Intensity',
                  style: getTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    lineHeight: 16,
                    color: AppColors.uiTitle,
                  ),
                ),
                SizedBox(height: 6.sp),
                Container(
                  padding: EdgeInsets.all(10.sp),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F6F4),
                    borderRadius: BorderRadius.circular(12.sp),
                  ),
                  child: Column(
                    children: controller.intensityOptions
                        .map(
                          (option) => ProgramEditIntensityOption(
                            label: option,
                            isSelected: controller.intensity.value == option,
                            onTap: () => controller.updateIntensity(option),
                          ),
                        )
                        .toList(),
                  ),
                ),
                SizedBox(height: 16.sp),
                ProgramFormField(
                  label: 'Weekly Activity Target',
                  child: ProgramDropdownField(
                    value: controller.weeklyActivityTarget.value.isEmpty
                        ? null
                        : controller.weeklyActivityTarget.value,
                    hint: 'Select target',
                    options: controller.weeklyActivityOptions,
                    onChanged: controller.updateWeeklyActivityTarget,
                  ),
                ),
                SizedBox(height: 6.sp),
                const ProgramEditSectionTitle(
                  title: 'A. Habit Focus Areas',
                  subtitle: 'Select Up To 3',
                ),
                SizedBox(height: 8.sp),
                Wrap(
                  spacing: 8.sp,
                  runSpacing: 8.sp,
                  children: controller.habitFocusOptions
                      .map(
                        (option) => ProgramEditChipOption(
                          label: option,
                          isSelected:
                              controller.habitFocusAreas.contains(option),
                          onTap: () => controller.toggleHabitFocus(option),
                        ),
                      )
                      .toList(),
                ),
                SizedBox(height: 16.sp),
                const ProgramEditSectionTitle(
                  title: 'A. Wellness Macros (Optional)',
                  subtitle: 'Select Up To 3',
                ),
                SizedBox(height: 8.sp),
                ProgramFormField(
                  label: 'Calories (Kcal)',
                  child: ProgramDropdownField(
                    value: controller.calories.value.isEmpty
                        ? null
                        : controller.calories.value,
                    hint: 'Select calories',
                    options: controller.caloriesOptions,
                    onChanged: controller.updateCalories,
                  ),
                ),
                ProgramFormField(
                  label: 'Protein (G)',
                  child: ProgramDropdownField(
                    value: controller.protein.value.isEmpty
                        ? null
                        : controller.protein.value,
                    hint: 'Select protein',
                    options: controller.proteinOptions,
                    onChanged: controller.updateProtein,
                  ),
                ),
                ProgramFormField(
                  label: 'Carbs (G)',
                  child: ProgramDropdownField(
                    value: controller.carbs.value.isEmpty
                        ? null
                        : controller.carbs.value,
                    hint: 'Select carbs',
                    options: controller.carbsOptions,
                    onChanged: controller.updateCarbs,
                  ),
                ),
                ProgramFormField(
                  label: 'Fat (G)',
                  child: ProgramDropdownField(
                    value: controller.fat.value.isEmpty
                        ? null
                        : controller.fat.value,
                    hint: 'Select fat',
                    options: controller.fatOptions,
                    onChanged: controller.updateFat,
                  ),
                ),
                SizedBox(height: 6.sp),
                const ProgramEditSectionTitle(
                  title: 'B. Supplement Recommendations (Optional)',
                ),
                SizedBox(height: 10.sp),
                Column(
                  children: controller.supplementOptions
                      .map(
                        (option) => ProgramEditCheckboxTile(
                          label: option,
                          selected: controller.supplements.contains(option),
                          onTap: () => controller.toggleSupplement(option),
                        ),
                      )
                      .toList(),
                ),
                SizedBox(height: 16.sp),
                const ProgramEditVisibilityHeader(
                  title: 'Client Visibility Controls',
                ),
                SizedBox(height: 8.sp),
                Column(
                  children: controller.visibilityControls
                      .map(
                        (item) => Obx(
                          () => ProgramEditVisibilityRow(
                            title: item.label,
                            value: item.enabled.value,
                            onChanged: (value) => item.enabled.value = value,
                          ),
                        ),
                      )
                      .toList(),
                ),
                SizedBox(height: 20.sp),
                Text(
                  'Internal Coach Notes (Private)',
                  style: getTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    lineHeight: 20,
                    color: AppColors.uiTitle,
                  ),
                ),
                SizedBox(height: 10.sp),
                Container(
                  padding: EdgeInsets.all(12.sp),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F6F4),
                    borderRadius: BorderRadius.circular(12.sp),
                  ),
                  child: TextField(
                    controller: controller.notesController,
                    minLines: 4,
                    maxLines: 6,
                    decoration: InputDecoration(
                      hintText:
                          'Add observations, preferences, or follow-up reminders...',
                      hintStyle: getTextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        lineHeight: 16,
                        color: AppColors.uiSubtitle,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                    style: getTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      lineHeight: 18,
                      color: AppColors.uiBody,
                    ),
                  ),
                ),
                SizedBox(height: 8.sp),
                Row(
                  children: [
                    Icon(Icons.remove_red_eye_outlined,
                        size: 14.sp, color: AppColors.primarybutton),
                    SizedBox(width: 6.sp),
                    Expanded(
                      child: Text(
                        'Clients cannot see this section. Only visible to BioVue staff.',
                        style: getTextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          lineHeight: 14,
                          color: AppColors.uiSubtitle,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.sp),
                CustomAppButton(
                  text: controller.isSubmitting.value ? 'Saving...' : 'Save',
                  onPressed: controller.isSubmitting.value
                      ? () {}
                      : () {
                          controller.submitProgramUpdate();
                        },
                  fontSize: 16,
                  suffixIcon:
                      controller.isSubmitting.value ? null : Icons.north_east,
                ),
                SizedBox(height: 40.sp),
              ],
            ),
          );
        },
      ),
    );
  }
}
