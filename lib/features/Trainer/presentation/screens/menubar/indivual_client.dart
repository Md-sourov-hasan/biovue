import 'dart:math';

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/controllers/measurement_system_controller.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/core/utils/helpers/app_helper.dart';
import 'package:biovue/features/Landingpage/home/controllers/viewallclients_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/controllers/indivual_client_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/controllers/individual_progress_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/dashboard_metrics_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/utils/trainer_client_actions.dart';
import 'package:biovue/features/Trainer/presentation/screens/indivisual_progress/widgets/Indivisual/coach_actions_widgets.dart';
import 'package:biovue/features/Trainer/presentation/screens/indivisual_progress/presentation/screens/progress_trend_detail_base.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_set_details_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_sets_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/presentation/program_edit.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/calenders.dart';

class IndivualClient extends StatelessWidget {
  const IndivualClient({super.key});

  @override
  Widget build(BuildContext context) {
    final measurementController =
        MeasurementSystemController.ensureRegistered();
    final client = (Get.arguments as ClientModel?) ??
        ClientModel(
          name: "Client",
          goal: "Goal",
          status: "On Track",
          activity: "No recent activity",
          projectionUsage: const SummaryCardData(
            title: "Projection Usage",
            value: "Next reset: 18 days",
            subtitle: "Last projection: 12 days ago",
          ),
        );
    final metricsController = Get.isRegistered<IndivualClientController>()
        ? Get.find<IndivualClientController>()
        : Get.put(IndivualClientController(), permanent: true);
    metricsController.bindClient(client);

    final String progressTag = 'individual_progress_${client.id}';
    final progressController =
        Get.isRegistered<IndividualProgressController>(tag: progressTag)
            ? Get.find<IndividualProgressController>(tag: progressTag)
            : Get.put(
                IndividualProgressController(userId: client.id),
                tag: progressTag,
              );

    List<SummaryCardData> _placeholderSummaryCards() => <SummaryCardData>[
          const SummaryCardData(
            title: "Primary Goal",
            value: "--",
            subtitle: "--",
          ),
          const SummaryCardData(
            title: "Current Trend",
            value: "--",
            subtitle: "--",
          ),
          const SummaryCardData(
            title: "Last Activity",
            value: "--",
            subtitle: "--",
          ),
          const SummaryCardData(
            title: "Consistency Score",
            value: "--",
            subtitle: "--",
          ),
        ];
    List<ActionTileData> _fallbackCoachActions() => const <ActionTileData>[
          ActionTileData(
              title: 'Send Message', iconName: 'chat_bubble_outline'),
          // ActionTileData(title: 'Add Motivation Note', iconName: 'edit_note'),
          ActionTileData(
              title: 'Schedule Check-in', iconName: 'calendar_today'),
          ActionTileData(title: 'Adjust Program', iconName: 'tune'),
        ];
    String _metricKey(String value) {
      return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    }

    List<DashboardMetricModel> _buildHabitMetrics(
      List<DashboardMetricModel> source,
    ) {
      final Map<String, DashboardMetricModel> byKey =
          <String, DashboardMetricModel>{
        for (final item in source) _metricKey(item.title): item,
      };

      List<DashboardMetricModel> defaults() => <DashboardMetricModel>[
            const DashboardMetricModel(
              title: "Weight",
              value: "--",
              tag: "COACH TARGET APPLIED",
              iconName: "balance",
            ),
            const DashboardMetricModel(
              title: "Nutrition Quality",
              value: "--",
              tag: "COACH TARGET APPLIED",
              iconName: "restaurant",
            ),
            const DashboardMetricModel(
              title: "Steps",
              value: "--",
              tag: "",
              iconName: "directions_walk",
            ),
            const DashboardMetricModel(
              title: "Sleep",
              value: "--",
              tag: "COACH TARGET APPLIED",
              iconName: "bedtime",
            ),
            const DashboardMetricModel(
              title: "Stress",
              value: "--",
              tag: "",
              iconName: "sentiment_dissatisfied_rounded",
            ),
            const DashboardMetricModel(
              title: "Hydration",
              value: "--",
              tag: "",
              iconName: "water_drop_outlined",
            ),
          ];

      return defaults().map((item) {
        final DashboardMetricModel? apiItem = byKey[_metricKey(item.title)];
        if (apiItem == null) return item;
        final String mergedTag =
            apiItem.tag.trim().isNotEmpty ? apiItem.tag : item.tag;
        return DashboardMetricModel(
          title: apiItem.title,
          value: apiItem.value,
          tag: mergedTag,
          iconName: apiItem.iconName,
        );
      }).toList();
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16.sp, 12.sp, 16.sp, 24.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () => Get.back(),
                    borderRadius: BorderRadius.circular(12.sp),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 10.sp, vertical: 6.sp),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.sp),
                        border: Border.all(color: AppColors.uiBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.arrow_back_ios_new, size: 14.sp),
                          SizedBox(width: 6.sp),
                          Text(
                            "Back",
                            style: getTextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              lineHeight: 16,
                              color: AppColors.uiBody,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () {
                      if (client.id <= 0) return;
                      TrainerClientActions.openMessage(
                        userId: client.id,
                        name: client.name,
                      );
                    },
                    borderRadius: BorderRadius.circular(8.sp),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 14.sp, vertical: 7.sp),
                      decoration: BoxDecoration(
                        color: const Color(0xFF18A0A8),
                        borderRadius: BorderRadius.circular(8.sp),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.chat_bubble_outline_rounded,
                              size: 14.sp, color: Colors.white),
                          SizedBox(width: 6.sp),
                          Text(
                            "Message Client",
                            style: getTextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              lineHeight: 16,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.sp),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      client.name,
                      style: getTextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        lineHeight: 26,
                        color: AppColors.uiTitle,
                      ),
                    ),
                  ),
                  _StatusBadge(status: client.status),
                ],
              ),
              SizedBox(height: 4.sp),
              Text(
                client.connectionLabel,
                style: getTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  lineHeight: 18,
                  color: AppColors.uiSubtitle,
                ),
              ),
              SizedBox(height: 18.sp),
              Obx(
                () {
                  if (metricsController.isLoadingClientCard.value) {
                    return const _SummaryCardsLoading();
                  }
                  final List<SummaryCardData> cards =
                      metricsController.clientSummaryCards.isNotEmpty
                          ? metricsController.clientSummaryCards
                          : _placeholderSummaryCards();
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10.sp,
                      mainAxisSpacing: 10.sp,
                      childAspectRatio: 1.35,
                    ),
                    itemCount: cards.length,
                    itemBuilder: (context, index) {
                      return _SummaryMetricCard(item: cards[index]);
                    },
                  );
                },
              ),
              SizedBox(height: 20.sp),
              Obx(() {
                if (metricsController.isLoadingAssignedProgram.value) {
                  return const _ConnectedProgramLoading();
                }
                return _ConnectedProgramCard(
                  controller: metricsController,
                );
              }),
              SizedBox(height: 20.sp),
              _SectionTitle(
                title: "Health & Habit Overview",
                subtitle: "Read-only live activity data.",
              ),
              SizedBox(height: 12.sp),
              Obx(
                () {
                  if (metricsController.isLoadingDashboardMetrics.value) {
                    return const _HabitOverviewLoadingGrid();
                  }
                  final items =
                      _buildHabitMetrics(metricsController.dashboardMetrics);
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12.sp,
                      mainAxisSpacing: 12.sp,
                      childAspectRatio: 1.1,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      return _HabitCard(
                        item: items[index],
                      );
                    },
                  );
                },
              ),
              SizedBox(height: 20.sp),
              _SectionTitle(title: "Coach-set Goals & Targets"),
              SizedBox(height: 6.sp),
              Text(
                "Define benchmarks for the client's dashboard",
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  lineHeight: 16,
                  color: AppColors.uiSubtitle,
                ),
              ),
              SizedBox(height: 12.sp),
              Obx(
                () => metricsController.isLoadingGoals.value
                    ? const _GoalsLoading()
                    : Column(
                        children: [
                          _LabeledField(
                            label: measurementController.weightFieldLabel,
                            hint: "Enter target weight",
                            controller:
                                metricsController.targetWeightController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                          ),
                          _LabeledField(
                            label: "Weekly workout goal (Sessions)",
                            hint: "Enter weekly sessions",
                            controller:
                                metricsController.weeklyWorkoutGoalController,
                            keyboardType: TextInputType.number,
                          ),
                          _LabeledField(
                            label: "Daily Steps Goal",
                            hint: "Enter daily steps",
                            controller:
                                metricsController.dailyStepsGoalController,
                            keyboardType: TextInputType.number,
                          ),
                          _LabeledField(
                            label: "Sleep Target (Hours)",
                            hint: "Enter sleep target, e.g. 7-9",
                            controller:
                                metricsController.sleepTargetHoursController,
                            keyboardType: TextInputType.text,
                          ),
                          _LabeledField(
                            label: "Hydration Target (Ltr.)",
                            hint: "Enter hydration target, e.g. 2-3",
                            controller:
                                metricsController.hydrationTargetController,
                            keyboardType: TextInputType.text,
                          ),
                        ],
                      ),
              ),
              SizedBox(height: 14.sp),
              // ── Supplement Recommendations ──────────────────────────────
              Text(
                'Supplement Recommendations',
                style: getTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  lineHeight: 18,
                  color: AppColors.uiTitle,
                ),
              ),
              SizedBox(height: 8.sp),
              Obx(
                () {
                  final selected = metricsController.selectedSupplements;
                  return Wrap(
                    spacing: 8.sp,
                    runSpacing: 4.sp,
                    children: IndivualClientController.supplementOptions
                        .map((option) {
                      final bool isSelected = selected.contains(option);
                      return GestureDetector(
                        onTap: () =>
                            metricsController.toggleSupplement(option),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.sp,
                            vertical: 7.sp,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primarybutton
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20.sp),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primarybutton
                                  : AppColors.uiBorder,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isSelected)
                                Padding(
                                  padding: EdgeInsets.only(right: 4.sp),
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 12.sp,
                                    color: Colors.white,
                                  ),
                                ),
                              Text(
                                option,
                                style: getTextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  lineHeight: 14,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.uiBody,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              SizedBox(height: 12.sp),
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: CustomAppButton(
                    text: metricsController.isSavingGoals.value
                        ? "Saving..."
                        : "Save Goal",
                    onPressed: metricsController.isSavingGoals.value
                        ? () {}
                        : () {
                            metricsController.submitGoals();
                          },
                    fillColor: metricsController.isSavingGoals.value
                        ? AppColors.uiBorder
                        : AppColors.primarybutton,
                    textColor: metricsController.isSavingGoals.value
                        ? AppColors.uiMuted
                        : Colors.white,
                    suffixIcon: null,
                    fontSize: 16,
                  ),
                ),
              ),
              SizedBox(height: 24.sp),
              CoachActionsSection(
                items: [
                  ActionTileData(
                    title: 'Send Message',
                    iconName: 'chat_bubble_outline',
                    onTap: () => TrainerClientActions.openMessage(
                      userId: metricsController.currentClientId.value,
                      name: metricsController.currentClientName.value,
                    ),
                  ),
                  // ActionTileData(
                  //   title: 'Add Motivation Note',
                  //   iconName: 'edit_note',
                  // ),
                  ActionTileData(
                    title: 'Schedule Check-in',
                    iconName: 'calendar_today',
                    onTap: () => Get.to(() => const Calenders()),
                  ),
                  ActionTileData(
                    title: 'Adjust Program',
                    iconName: 'tune',
                    onTap: () {
                      final assigned =
                          metricsController.assignedProgram.value;
                      final programId = assigned?.id ??
                          metricsController.currentProgramSetId.value;
                      final programName =
                          assigned?.name ?? 'Assigned Program';
                      final String programGoal =
                          assigned?.primaryGoal ?? 'General Wellness';
                      final String programIntensity =
                          assigned?.targetIntensity ?? 'Moderate';
                      Get.to(
                        () => ProgramEdit(
                          program: ProgramModel(
                            id: programId,
                            name: programName,
                            goal: programGoal,
                            intensity: programIntensity,
                            clientsCount: 1,
                            status: 'Active',
                            updatedAt: DateTime.now(),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              SizedBox(height: 20.sp),
              _ProgressTrendsDashboard(controller: progressController),
              SizedBox(height: 24.sp),
              _SectionTitle(title: "Internal Coach Notes (Private)"),
              SizedBox(height: 8.sp),
              Row(
                crossAxisAlignment: CrossAxisAlignment
                    .center, // ← align button to bottom of tall textfield
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF6F6),
                        borderRadius: BorderRadius.circular(12.sp),
                        border: Border.all(
                          color: AppColors.uiBorder,
                          width: 1.2,
                        ),
                      ),
                      child: TextField(
                        controller: metricsController.trainerNoteController,
                        maxLines: 3,
                        minLines: 2,
                        decoration: InputDecoration(
                          hintText:
                              "Add observations, preferences, or follow-up reminders...",
                          hintStyle: getTextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            lineHeight: 16,
                            color: AppColors.uiMuted, // softer hint color
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.sp),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.sp),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.sp),
                            borderSide: BorderSide(
                              color:
                                  AppColors.primarybutton, // highlight on focus
                              width: 1.5,
                            ),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFEAF6F6),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14.sp,
                            vertical: 12.sp,
                          ),
                        ),
                        style: getTextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          lineHeight: 16,
                          color: AppColors.uiBody,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.sp),
                  Obx(
                    () => InkWell(
                      onTap: metricsController.isSavingTrainerNote.value
                          ? null
                          : metricsController.submitTrainerNote,
                      borderRadius: BorderRadius.circular(10.sp),
                      child: Container(
                        width: 36.sp,
                        height: 36.sp,
                        decoration: BoxDecoration(
                          color: metricsController.isSavingTrainerNote.value
                              ? AppColors.uiMuted
                              : AppColors.primarybutton,
                          borderRadius: BorderRadius.circular(10.sp),
                        ),
                        child: metricsController.isSavingTrainerNote.value
                            ? Center(
                                child: SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : const Icon(
                                Icons
                                    .send, // ← changed to send icon, more semantic
                                color: Colors.white,
                                size: 18,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.sp),
              Obx(
                () {
                  if (metricsController.isLoadingTrainerNotes.value) {
                    return const _NotesLoading();
                  }
                  if (metricsController.trainerNotesError.value.isNotEmpty) {
                    return _NotesError(
                      message: metricsController.trainerNotesError.value,
                      onRetry: metricsController.fetchTrainerNotes,
                    );
                  }
                  if (metricsController.trainerNotes.isEmpty) {
                    return const _NotesEmpty();
                  }
                  return Column(
                    children: metricsController.trainerNotes
                        .map(
                          (note) => _NoteCard(
                            noteId: note.id,
                            text: note.note,
                            subtitle: note.createdAt,
                            onDelete: () =>
                                metricsController.deleteTrainerNote(note.id),
                            onEdit: () {
                              metricsController.trainerNoteController.text =
                                  note.note;
                            },
                            isDeletingStream:
                                metricsController.deletingNoteId,
                          ),
                        )
                        .toList(),
                  );
                },
              ),
              SizedBox(height: 8.sp),
              Row(
                children: [
                  Icon(
                    Icons.remove_red_eye_outlined,
                    size: 14.sp,
                    color: AppColors.primarybutton,
                  ),
                  SizedBox(width: 6.sp),
                  Expanded(
                    child: Text(
                      "Clients cannot see this section. Only visible to BioVue staff.",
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
              // SizedBox(height: 24.sp),
              // _SectionTitle(title: "Visibility Controls"),
              // SizedBox(height: 10.sp),
              // _VisibilityTile(
              //   title: "Program goals",
              //   subtitle: "Allows client to see set targets",
              // ),
              // _VisibilityTile(
              //   title: "Supplement recommendations",
              //   subtitle: "Displays personalized stack lists",
              // ),
              // // _VisibilityTile(
              // //   title: "Macros & targets",
              // //   subtitle: "Shows granular nutritional goals",
              // // ),
              // _VisibilityTile(
              //   title: "Progress graphs",
              //   subtitle: "Shows visual comparison lines",
              // ),
              // SizedBox(height: 8.sp),
              // Row(
              //   children: [
              //     Icon(Icons.remove_red_eye_outlined,
              //         size: 14.sp, color: AppColors.primarybutton),
              //     SizedBox(width: 6.sp),
              //     Text(
              //       "Clients only see what you allow.",
              //       style: getTextStyle(
              //         fontSize: 11,
              //         fontWeight: FontWeight.w400,
              //         lineHeight: 14,
              //         color: AppColors.uiSubtitle,
              //       ),
              //     ),
              //   ],
              // ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressTrendsDashboard extends StatelessWidget {
  const _ProgressTrendsDashboard({required this.controller});

  final IndividualProgressController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Your Progress & Trends",
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            lineHeight: 22,
            color: AppColors.uiTitle,
          ),
        ),
        SizedBox(height: 4.sp),
        Obx(
          () => Text(
            "Showing ${controller.selectedPeriodLabel.toLowerCase()} performance",
            style: getTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              lineHeight: 16,
              color: AppColors.uiSubtitle,
            ),
          ),
        ),
        SizedBox(height: 12.sp),
        Obx(
          () => _RangeSegmentControl(
            options: IndividualProgressController.rangeOptions,
            selectedIndex: controller.selectedTrendTab.value,
            onChanged: controller.updateSelectedTrendTab,
          ),
        ),
        SizedBox(height: 12.sp),
        Obx(
          () {
            if (controller.isLoading.value) {
              return const _ProgressTrendsLoading();
            }
            if (controller.errorMessage.value.isNotEmpty) {
              return _ErrorCard(
                message: controller.errorMessage.value,
                onRetry: controller.fetchProgress,
              );
            }
            if (!controller.hasAnyProgressData) {
              return const _ProgressEmptyState();
            }

            return Column(
              children: [
                _WeightProgressCard(controller: controller),
                SizedBox(height: 14.sp),
                _ActivityTrendsCard(controller: controller),
                SizedBox(height: 14.sp),
                _NutritionOverviewCard(controller: controller),
                SizedBox(height: 14.sp),
                _SleepPatternsCard(controller: controller),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _RangeSegmentControl extends StatelessWidget {
  const _RangeSegmentControl({
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.sp),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F8FE),
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: const Color(0xFFD9E4F8)),
      ),
      child: Row(
        children: List<Widget>.generate(options.length, (index) {
          final bool isSelected = selectedIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                margin: EdgeInsets.symmetric(horizontal: 2.sp),
                padding: EdgeInsets.symmetric(vertical: 8.sp),
                decoration: BoxDecoration(
                  color:
                      isSelected ? AppColors.primarybutton : Colors.transparent,
                  borderRadius: BorderRadius.circular(9.sp),
                ),
                child: Text(
                  options[index],
                  textAlign: TextAlign.center,
                  style: getTextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    lineHeight: 16,
                    color: isSelected ? Colors.white : AppColors.uiBody,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _ProgressEmptyState extends StatelessWidget {
  const _ProgressEmptyState();

  @override
  Widget build(BuildContext context) {
    return ProgressTrendChartCard(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.sp, horizontal: 8.sp),
        child: Column(
          children: [
            Icon(
              LucideIcons.lineChart,
              size: 20.sp,
              color: AppColors.uiMuted,
            ),
            SizedBox(height: 8.sp),
            Text(
              "No progress data available yet",
              style: getTextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                lineHeight: 18,
                color: AppColors.uiTitle,
              ),
            ),
            SizedBox(height: 4.sp),
            Text(
              "Once the client logs weight, activity, nutrition, or sleep, trends will appear here.",
              textAlign: TextAlign.center,
              style: getTextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                lineHeight: 16,
                color: AppColors.uiSubtitle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeightProgressCard extends StatelessWidget {
  const _WeightProgressCard({required this.controller});

  final IndividualProgressController controller;

  @override
  Widget build(BuildContext context) {
    final List<String> displayLabels = _displayLabelsForRange(
      controller.labels,
      controller.selectedRange.value,
    );

    return _TrendCard(
      title: "Weight Progress",
      subtitle: "Based on logged body weight",
      icon: LucideIcons.scale,
      iconBackground: const Color(0xFFE6F7F6),
      iconColor: const Color(0xFF0E9F9A),
      headerRight: _HeaderMetric(
        label: controller.selectedPeriodLabel,
        value: controller.weightProgressValue,
        valueColor: AppColors.primarybutton,
      ),
      child: SizedBox(
        height: 180.sp,
        child: TrendLineChart(
          spots: _toSpots(controller.weightValues),
          labels: displayLabels,
          minY: _paddedMin(controller.weightValues),
          maxY: _paddedMax(controller.weightValues),
          goalY: controller.weightTarget.value,
          goalLabel: "Target",
          lineColor: const Color(0xFF7BD88A),
          fillColor: const Color(0xFFDDF3E2),
          lineGradient: const [
            Color(0xFF34C27B),
            Color(0xFF7BD88A),
          ],
          fillGradient: const [
            Color(0xFFBDEFD0),
            Color(0xFFE9F9EF),
          ],
        ),
      ),
      footer: Center(
        child: Text(
          MeasurementSystemController.ensureRegistered()
              .weightFieldLabel
              .toLowerCase(),
          style: getTextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w500,
            lineHeight: 12,
            color: AppColors.uiMuted,
          ),
        ),
      ),
    );
  }
}

class _ActivityTrendsCard extends StatelessWidget {
  const _ActivityTrendsCard({required this.controller});

  final IndividualProgressController controller;

  @override
  Widget build(BuildContext context) {
    final String stepsSummary = controller.stepsAvg.value == null ||
            controller.stepsTarget.value == null
        ? "--"
        : "Avg ${controller.stepsAvg.value!.toStringAsFixed(0)} / Target ${controller.stepsTarget.value!.toStringAsFixed(0)}";
    final List<String> displayLabels = _displayLabelsForRange(
      controller.labels,
      controller.selectedRange.value,
    );

    return _TrendCard(
      title: "Activity Trends",
      subtitle: "Daily movement from logged activity",
      icon: LucideIcons.activitySquare,
      iconBackground: const Color(0xFFEDE7FF),
      iconColor: const Color(0xFF7C62F4),
      headerRight: _HeaderMetric(
        label: 'Steps Overview',
        value: stepsSummary,
      ),
      child: SizedBox(
        height: 170.sp,
        child: _StepsBarChart(
          values: controller.stepsValues,
          labels: displayLabels,
          maxY: controller.maxOrFallback(controller.stepsValues, 3600),
        ),
      ),
      footer: _LegendRow(
        items: const [
          _LegendItem(color: Color(0xFFDDF3E2), label: "Steps"),
        ],
      ),
    );
  }
}

class _NutritionOverviewCard extends StatelessWidget {
  const _NutritionOverviewCard({required this.controller});

  final IndividualProgressController controller;

  @override
  Widget build(BuildContext context) {
    final List<String> displayLabels = _displayLabelsForRange(
      controller.labels,
      controller.selectedRange.value,
    );
    return _TrendCard(
      title: "Nutrition Overview",
      subtitle: "Based on logged meals and nutrition quality",
      icon: LucideIcons.apple,
      iconBackground: const Color(0xFFEAF2FF),
      iconColor: const Color(0xFF3B82F6),
      child: SizedBox(
        height: 200.sp,
        child: _NutritionStackChart(
          stacks: controller.nutritionStacks,
          labels: displayLabels,
        ),
      ),
      footer: _LegendRow(
        items: const [
          _LegendItem(color: Color(0xFF2EAD6B), label: "Protein"),
          _LegendItem(color: Color(0xFF4EA1E8), label: "Carbs"),
          _LegendItem(color: Color(0xFFFA983A), label: "Fats"),
        ],
      ),
    );
  }
}

class _SleepPatternsCard extends StatelessWidget {
  const _SleepPatternsCard({required this.controller});

  final IndividualProgressController controller;

  @override
  Widget build(BuildContext context) {
    final List<String> displayLabels = _displayLabelsForRange(
      controller.labels,
      controller.selectedRange.value,
    );
    return _TrendCard(
      title: "Sleep patterns",
      subtitle: "Based on logged sleep duration and consistency",
      icon: LucideIcons.moon,
      iconBackground: const Color(0xFFFFF4DB),
      iconColor: const Color(0xFFF59E0B),
      child: SizedBox(
        height: 180.sp,
        child: TrendLineChart(
          spots: _toSpots(controller.sleepValues),
          labels: displayLabels,
          minY: 0,
          maxY: controller.maxOrFallback(controller.sleepValues, 10),
          goalY: null,
          lineColor: const Color(0xFF7BD88A),
          fillColor: const Color(0xFFDDF3E2),
          lineGradient: const [
            Color(0xFFF59E0B),
            Color(0xFFFCD34D),
          ],
          fillGradient: const [
            Color(0xFFFFE7B3),
            Color(0xFFFFF4DB),
          ],
        ),
      ),
    );
  }
}

class _HeaderMetric extends StatelessWidget {
  const _HeaderMetric({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 5.sp),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FC),
        borderRadius: BorderRadius.circular(10.sp),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: getTextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              lineHeight: 12,
              color: AppColors.uiMuted,
            ),
          ),
          SizedBox(height: 2.sp),
          Text(
            value,
            style: getTextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              lineHeight: 14,
              color: valueColor ?? AppColors.uiBody,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.child,
    this.headerRight,
    this.footer,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final Widget child;
  final Widget? headerRight;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return ProgressTrendChartCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final bool compact = constraints.maxWidth < 340;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 30.sp,
                        height: 30.sp,
                        decoration: BoxDecoration(
                          color: iconBackground,
                          borderRadius: BorderRadius.circular(10.sp),
                        ),
                        child: Icon(icon, size: 16.sp, color: iconColor),
                      ),
                      SizedBox(width: 10.sp),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: getTextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                lineHeight: 18,
                                color: AppColors.uiTitle,
                              ),
                            ),
                            SizedBox(height: 2.sp),
                            Text(
                              subtitle,
                              style: getTextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                                lineHeight: 15,
                                color: AppColors.uiSubtitle,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!compact && headerRight != null) ...[
                        SizedBox(width: 8.sp),
                        Flexible(child: headerRight!),
                      ],
                    ],
                  ),
                  if (compact && headerRight != null) ...[
                    SizedBox(height: 8.sp),
                    Align(
                      alignment: Alignment.centerRight,
                      child: headerRight!,
                    ),
                  ],
                ],
              );
            },
          ),
          SizedBox(height: 10.sp),
          child,
          if (footer != null) ...[
            SizedBox(height: 8.sp),
            footer!,
          ],
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.items});

  final List<_LegendItem> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: items
          .map(
            (item) => Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.sp),
              child: Row(
                children: [
                  Container(
                    width: 8.sp,
                    height: 8.sp,
                    decoration: BoxDecoration(
                      color: item.color,
                      borderRadius: BorderRadius.circular(2.sp),
                    ),
                  ),
                  SizedBox(width: 4.sp),
                  Text(
                    item.label,
                    style: getTextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      lineHeight: 12,
                      color: AppColors.uiMuted,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _LegendItem {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});
}

class _StepsBarChart extends StatelessWidget {
  const _StepsBarChart({
    required this.values,
    required this.labels,
    required this.maxY,
  });

  final List<double> values;
  final List<String> labels;
  final double maxY;

  @override
  Widget build(BuildContext context) {
    final double adjustedMax = maxY <= 0 ? 1 : maxY * 1.1;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: max(
          MediaQuery.of(context).size.width - 32.sp,
          labels.length * 44.0,
        ),
        child: BarChart(
          BarChartData(
            minY: 0,
            maxY: adjustedMax,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: adjustedMax / 4,
              getDrawingHorizontalLine: (value) => FlLine(
                color: AppColors.uiBorder,
                strokeWidth: 1,
              ),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 30.sp,
                  interval: adjustedMax / 4,
                  getTitlesWidget: (value, meta) {
                    return Text(
                      value.toStringAsFixed(0),
                      style: getTextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w500,
                        lineHeight: 12,
                        color: AppColors.uiMuted,
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final int index = value.toInt();
                    if (index < 0 || index >= labels.length) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: EdgeInsets.only(top: 6.sp),
                      child: Text(
                        labels[index],
                        style: getTextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                          lineHeight: 12,
                          color: AppColors.uiMuted,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            barTouchData: BarTouchData(enabled: false),
            barGroups: List.generate(values.length, (index) {
              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: values[index],
                    color: null,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFBDEFD0), Color(0xFF7BD88A)],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                    width: 12.sp,
                    borderRadius: BorderRadius.circular(4.sp),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NutritionStackChart extends StatelessWidget {
  const _NutritionStackChart({
    required this.stacks,
    required this.labels,
  });

  final List<NutritionStackData> stacks;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: max(
          MediaQuery.of(context).size.width - 32.sp,
          labels.length * 44.0,
        ),
        child: BarChart(
          BarChartData(
            minY: 0,
            maxY: 100,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 20,
              getDrawingHorizontalLine: (value) => FlLine(
                color: AppColors.uiBorder,
                strokeWidth: 1,
              ),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 30.sp,
                  interval: 20,
                  getTitlesWidget: (value, meta) {
                    return Text(
                      "${value.toInt()}%",
                      style: getTextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w500,
                        lineHeight: 12,
                        color: AppColors.uiMuted,
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final int index = value.toInt();
                    if (index < 0 || index >= labels.length) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: EdgeInsets.only(top: 6.sp),
                      child: Text(
                        labels[index],
                        style: getTextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                          lineHeight: 12,
                          color: AppColors.uiMuted,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            barTouchData: BarTouchData(enabled: false),
            barGroups: List.generate(stacks.length, (i) {
              final NutritionStackData stack = stacks[i];
              final double total = stack.total;
              final double protein =
                  total <= 0 ? 0 : (stack.protein / total) * 100;
              final double carbs = total <= 0 ? 0 : (stack.carbs / total) * 100;
              final double fats = total <= 0 ? 0 : (stack.fats / total) * 100;

              return BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: protein + carbs + fats,
                    rodStackItems: [
                      BarChartRodStackItem(0, protein, const Color(0xFF2EAD6B)),
                      BarChartRodStackItem(
                        protein,
                        protein + carbs,
                        const Color(0xFF4EA1E8),
                      ),
                      BarChartRodStackItem(
                        protein + carbs,
                        protein + carbs + fats,
                        const Color(0xFFFA983A),
                      ),
                    ],
                    width: 10.sp,
                    borderRadius: BorderRadius.circular(4.sp),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ProgressTrendChartCard(
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              lineHeight: 16,
              color: AppColors.uiMuted,
            ),
          ),
          SizedBox(height: 8.sp),
          TextButton(
            onPressed: onRetry,
            child: Text(
              'Retry',
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                lineHeight: 16,
                color: AppColors.primarybutton,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

List<FlSpot> _toSpots(List<double> values) {
  return List<FlSpot>.generate(
    values.length,
    (index) => FlSpot(index.toDouble(), values[index]),
  );
}

double _paddedMax(List<double> values) {
  if (values.isEmpty) return 1;
  final double maxValue = values.reduce((a, b) => a > b ? a : b);
  if (maxValue <= 0) return 1;
  return maxValue + max(1, maxValue * 0.05);
}

double _paddedMin(List<double> values) {
  if (values.isEmpty) return 0;
  final double minValue = values.reduce((a, b) => a < b ? a : b);
  if (minValue <= 0) return 0;
  final double padding = max(1, minValue * 0.05);
  return max(0, minValue - padding);
}

List<String> _displayLabelsForRange(List<String> labels, String rangeLabel) {
  final String normalized = rangeLabel.toLowerCase();
  if (normalized == 'weekly') {
    if (labels.isEmpty) {
      return const <String>['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    }
    return labels;
  }
  if (normalized == 'monthly') {
    if (labels.isEmpty) {
      return const <String>['1', '9', '17', '25'];
    }
    if (labels.length <= 8) {
      return labels.map(_dayLabel).toList();
    }
    return List<String>.generate(
      labels.length,
      (index) => index % 8 == 0 ? _dayLabel(labels[index]) : '',
    );
  }
  if (normalized == 'last 3 months') {
    if (labels.isEmpty) {
      return const <String>['M1', 'M2', 'M3'];
    }
    if (labels.length <= 3) {
      return labels.map(_monthLabel).toList();
    }
    final int step = max(1, (labels.length / 3).round());
    return List<String>.generate(
      labels.length,
      (index) => index % step == 0 ? _monthLabel(labels[index]) : '',
    );
  }
  return labels;
}

String _dayLabel(String raw) {
  final String text = raw.trim();
  if (text.isEmpty) return '';
  final List<String> parts = text.split('-');
  if (parts.length >= 3) {
    return parts.last;
  }
  return text;
}

String _monthLabel(String raw) {
  final String text = raw.trim();
  if (text.isEmpty) return '';
  final List<String> parts = text.split('-');
  int? month;
  if (parts.length >= 2) {
    month = int.tryParse(parts[1]);
  }
  const List<String> names = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  if (month != null && month >= 1 && month <= 12) {
    return names[month - 1];
  }
  return text;
}

class _ProgressTrendsLoading extends StatelessWidget {
  const _ProgressTrendsLoading();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _ShimmerCard(height: 180),
        SizedBox(height: 14.sp),
        const _ShimmerCard(height: 170),
        SizedBox(height: 14.sp),
        const _ShimmerCard(height: 200),
        SizedBox(height: 14.sp),
        const _ShimmerCard(height: 180),
      ],
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ProgressTrendChartCard(
      child: SizedBox(
        height: height.sp,
        child: AppShimmer(
          child: Padding(
            padding: EdgeInsets.all(12.sp),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _ShimmerLine(widthFactor: 0.5, height: 12),
                SizedBox(height: 8),
                _ShimmerLine(widthFactor: 0.7, height: 10),
                SizedBox(height: 12),
                _ShimmerLine(widthFactor: 0.9, height: 10),
                SizedBox(height: 8),
                _ShimmerLine(widthFactor: 0.6, height: 10),
                SizedBox(height: 8),
                _ShimmerLine(widthFactor: 0.8, height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoalsLoading extends StatelessWidget {
  const _GoalsLoading();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        _ShimmerField(),
        _ShimmerField(),
        _ShimmerField(),
        _ShimmerField(),
        _ShimmerField(),
      ],
    );
  }
}

class _ShimmerField extends StatelessWidget {
  const _ShimmerField();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.sp),
      child: _ShimmerTile(radius: 12, padding: 12),
    );
  }
}

class _SummaryCardsLoading extends StatelessWidget {
  const _SummaryCardsLoading();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10.sp,
        mainAxisSpacing: 10.sp,
        childAspectRatio: 1.35,
      ),
      itemCount: 4,
      itemBuilder: (context, index) {
        return _ShimmerTile(radius: 12, padding: 12);
      },
    );
  }
}

class _HabitOverviewLoadingGrid extends StatelessWidget {
  const _HabitOverviewLoadingGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.sp,
        mainAxisSpacing: 12.sp,
        childAspectRatio: 1.1,
      ),
      itemCount: 4,
      itemBuilder: (context, index) {
        return _ShimmerTile(radius: 12, padding: 12);
      },
    );
  }
}

class _ShimmerTile extends StatelessWidget {
  const _ShimmerTile({required this.radius, required this.padding});

  final double radius;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(padding.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: AppShimmer(
        child: Padding(
          padding: EdgeInsets.all(8.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _ShimmerLine(widthFactor: 0.7, height: 10),
              SizedBox(height: 8),
              _ShimmerLine(widthFactor: 0.9, height: 12),
              SizedBox(height: 8),
              _ShimmerLine(widthFactor: 0.5, height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShimmerLine extends StatelessWidget {
  const _ShimmerLine({required this.widthFactor, required this.height});

  final double widthFactor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: constraints.maxWidth * widthFactor,
          height: height.sp,
          decoration: BoxDecoration(
            color: AppColors.shimmerBase,
            borderRadius: BorderRadius.circular(10.sp),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  const _SectionTitle({required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            lineHeight: 22,
            color: AppColors.uiTitle,
          ),
        ),
        if (subtitle != null) ...[
          SizedBox(height: 4.sp),
          Text(
            subtitle!,
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              lineHeight: 16,
              color: AppColors.uiSubtitle,
            ),
          ),
        ],
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    final isWarning =
        normalized.contains("need") || normalized.contains("attention");
    final isInactive = normalized.contains("inactive");
    final backgroundColor = isWarning
        ? AppColors.uiHighlightBg
        : isInactive
            ? AppColors.uiSurface
            : AppColors.uiSuccessBg;
    final textColor = isWarning
        ? AppColors.uiHighlightText
        : isInactive
            ? AppColors.uiMuted
            : AppColors.uiSuccessText;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 4.sp),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20.sp),
      ),
      child: Text(
        status,
        style: getTextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          lineHeight: 14,
          color: textColor,
        ),
      ),
    );
  }
}

class _SummaryMetricCard extends StatelessWidget {
  const _SummaryMetricCard({required this.item});

  final SummaryCardData item;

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
            item.title.toUpperCase(),
            style: getTextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              lineHeight: 14,
              color: AppColors.uiMuted,
            ).copyWith(letterSpacing: 0.4),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 6.sp),
          Text(
            item.value,
            style: getTextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              lineHeight: 22,
              color: AppColors.uiTitle,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 3.sp),
          Text(
            item.subtitle,
            style: getTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              lineHeight: 15,
              color: AppColors.uiSubtitle,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ignore: unused_element
class _ProgramContextCard extends StatelessWidget {
  final ProgramSetDetailsModel item;

  const _ProgramContextCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final String overviewText =
        item.description.isNotEmpty ? item.description : item.notes;

    return Container(
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.uiCardShadow,
            blurRadius: 8.sp,
            offset: Offset(0, 4.sp),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12.sp,
            mainAxisSpacing: 12.sp,
            childAspectRatio: 1.22,
            children: [
              _ProgramInfoCard(
                label: 'Program Name',
                value: item.name,
              ),
              _ProgramInfoCard(
                label: 'Duration',
                value: item.duration > 0 ? '${item.duration} days' : '--',
              ),
              _ProgramInfoCard(
                label: 'Primary Goal',
                value: item.primaryGoal,
              ),
              _ProgramInfoCard(
                label: 'Intensity',
                value: item.targetIntensity,
              ),
            ],
          ),
          if (overviewText.isNotEmpty) ...[
            SizedBox(height: 12.sp),
            _ProgramTextBlock(
              title: 'Overview',
              value: overviewText,
            ),
          ],
          if (item.weeklyTargets.isNotEmpty) ...[
            SizedBox(height: 12.sp),
            _ProgramChipSection(
              title: 'Weekly Targets',
              items: item.weeklyTargets,
            ),
          ],
        ],
      ),
    );
  }
}

class _ProgramInfoCard extends StatelessWidget {
  const _ProgramInfoCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: AppColors.uiSurface,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: getTextStyle(
              fontSize: 9.sp,
              fontWeight: FontWeight.w600,
              lineHeight: 12,
              color: AppColors.uiMuted,
            ).copyWith(letterSpacing: 0.4),
          ),
          SizedBox(height: 8.sp),
          Expanded(
            child: Text(
              value,
              style: getTextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                lineHeight: 18,
                color: AppColors.uiTitle,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgramTextBlock extends StatelessWidget {
  const _ProgramTextBlock({
    required this.title,
    required this.value,
  });

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: AppColors.uiSurface,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              lineHeight: 16,
              color: AppColors.uiTitle,
            ),
          ),
          SizedBox(height: 6.sp),
          Text(
            value,
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              lineHeight: 18,
              color: AppColors.uiSubtitle,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgramChipSection extends StatelessWidget {
  const _ProgramChipSection({
    required this.title,
    required this.items,
  });

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: getTextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            lineHeight: 16,
            color: AppColors.uiTitle,
          ),
        ),
        SizedBox(height: 8.sp),
        Wrap(
          spacing: 8.sp,
          runSpacing: 8.sp,
          children: items
              .map(
                (String item) => Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.sp, vertical: 6.sp),
                  decoration: BoxDecoration(
                    color: AppColors.uiSuccessBg,
                    borderRadius: BorderRadius.circular(20.sp),
                    border: Border.all(color: AppColors.uiBorder),
                  ),
                  child: Text(
                    item,
                    style: getTextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      lineHeight: 14,
                      color: AppColors.uiSuccessText,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

// ignore: unused_element
class _ProgramContextLoading extends StatelessWidget {
  const _ProgramContextLoading();

  @override
  Widget build(BuildContext context) {
    return const _ShimmerCard(height: 150);
  }
}

// ignore: unused_element
class _ProgramContextError extends StatelessWidget {
  const _ProgramContextError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              lineHeight: 16,
              color: AppColors.uiMuted,
            ),
          ),
          SizedBox(height: 8.sp),
          TextButton(
            onPressed: onRetry,
            child: Text(
              'Retry',
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                lineHeight: 16,
                color: AppColors.primarybutton,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ignore: unused_element
class _ProgramContextEmpty extends StatelessWidget {
  const _ProgramContextEmpty();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Center(
        child: Text(
          'No assigned program data available.',
          textAlign: TextAlign.center,
          style: getTextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            lineHeight: 16,
            color: AppColors.uiMuted,
          ),
        ),
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  final DashboardMetricModel item;

  const _HabitCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final String normalizedTag = item.tag.trim();
    final bool showCoachTag =
        normalizedTag.isNotEmpty && normalizedTag.toLowerCase() != 'live data';

    return Container(
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_iconFromName(item.iconName),
              size: 19.sp, color: AppColors.primarybutton),
          SizedBox(height: 8.sp),
          Text(
            item.title,
            style: getTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              lineHeight: 16,
              color: AppColors.uiBody,
            ),
          ),
          SizedBox(height: 4.sp),
          Text(
            item.value,
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              lineHeight: 22,
              color: AppColors.uiTitle,
            ),
          ),
          const Spacer(),
          if (showCoachTag) ...[
            Container(
              padding: EdgeInsets.symmetric(horizontal: 9.sp, vertical: 4.sp),
              decoration: BoxDecoration(
                color: AppColors.uiSuccessBg,
                borderRadius: BorderRadius.circular(8.sp),
              ),
              child: Text(
                normalizedTag,
                style: getTextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  lineHeight: 12,
                  color: AppColors.uiSuccessText,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ignore: unused_element
class _HabitOverviewLoading extends StatelessWidget {
  const _HabitOverviewLoading();

  @override
  Widget build(BuildContext context) {
    return const _ShimmerCard(height: 120);
  }
}

// ignore: unused_element
class _HabitOverviewError extends StatelessWidget {
  const _HabitOverviewError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              lineHeight: 16,
              color: AppColors.uiMuted,
            ),
          ),
          SizedBox(height: 8.sp),
          TextButton(
            onPressed: onRetry,
            child: Text(
              'Retry',
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                lineHeight: 16,
                color: AppColors.primarybutton,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ignore: unused_element
class _HabitOverviewEmpty extends StatelessWidget {
  const _HabitOverviewEmpty();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Center(
        child: Text(
          'No dashboard metrics found.',
          textAlign: TextAlign.center,
          style: getTextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            lineHeight: 16,
            color: AppColors.uiMuted,
          ),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType keyboardType;

  const _LabeledField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              lineHeight: 16,
              color: AppColors.uiTitle,
            ),
          ),
          SizedBox(height: 6.sp),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.sp),
                borderSide: BorderSide(color: AppColors.uiBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.sp),
                borderSide: BorderSide(color: AppColors.uiBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.sp),
                borderSide: BorderSide(color: AppColors.primarybutton),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final int noteId;
  final String text;
  final String? subtitle;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;
  final RxInt? isDeletingStream;

  const _NoteCard({
    this.noteId = 0,
    required this.text,
    this.subtitle,
    this.onDelete,
    this.onEdit,
    this.isDeletingStream,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.sp),
      width: double.infinity,
      padding: EdgeInsets.all(10.sp),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF6F6),
        borderRadius: BorderRadius.circular(12.sp),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  text,
                  style: getTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    lineHeight: 16,
                    color: AppColors.uiBody,
                  ),
                ),
              ),
              if (onEdit != null)
                GestureDetector(
                  onTap: onEdit,
                  child: Padding(
                    padding: EdgeInsets.only(left: 8.sp),
                    child: Icon(
                      Icons.edit_outlined,
                      size: 16.sp,
                      color: AppColors.primarybutton,
                    ),
                  ),
                ),
              if (onDelete != null) ...[
                SizedBox(width: 4.sp),
                isDeletingStream != null
                    ? Obx(() {
                        final bool isDeleting =
                            isDeletingStream!.value == noteId && noteId > 0;
                        return GestureDetector(
                          onTap: isDeleting ? null : onDelete,
                          child: Padding(
                            padding: EdgeInsets.only(left: 4.sp),
                            child: isDeleting
                                ? SizedBox(
                                    width: 14.sp,
                                    height: 14.sp,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 1.5,
                                      color: AppColors.uiHighlightText,
                                    ),
                                  )
                                : Icon(
                                    Icons.delete_outline_rounded,
                                    size: 16.sp,
                                    color: AppColors.uiHighlightText,
                                  ),
                          ),
                        );
                      })
                    : GestureDetector(
                        onTap: onDelete,
                        child: Padding(
                          padding: EdgeInsets.only(left: 4.sp),
                          child: Icon(
                            Icons.delete_outline_rounded,
                            size: 16.sp,
                            color: AppColors.uiHighlightText,
                          ),
                        ),
                      ),
              ],
            ],
          ),
          SizedBox(height: 6.sp),
          Text(
            _formatNoteTimestamp(subtitle),
            style: getTextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w400,
              lineHeight: 14,
              color: AppColors.uiSubtitle,
            ),
          ),
        ],
      ),
    );
  }
}

String _formatNoteTimestamp(String? raw) {
  final String value = (raw ?? '').trim();
  if (value.isEmpty) return ' ';
  final String normalized = value.replaceFirst(' ', 'T');
  final DateTime? parsed = DateTime.tryParse(normalized);
  if (parsed == null) return value;
  return AppHelperFunctions.getFormattedDate(
    parsed,
    format: 'MMM dd, yyyy - h:mm a',
  ).toUpperCase();
}

class _NotesLoading extends StatelessWidget {
  const _NotesLoading();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        _ShimmerNote(),
        SizedBox(height: 8),
        _ShimmerNote(),
        SizedBox(height: 8),
        _ShimmerNote(),
      ],
    );
  }
}

class _ShimmerNote extends StatelessWidget {
  const _ShimmerNote();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        width: double.infinity,
        height: 64.sp,
        decoration: BoxDecoration(
          color: const Color(0xFFEAF6F6),
          borderRadius: BorderRadius.circular(12.sp),
        ),
        padding: EdgeInsets.all(12.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _ShimmerLine(widthFactor: 0.9, height: 10),
            SizedBox(height: 8),
            _ShimmerLine(widthFactor: 0.6, height: 10),
          ],
        ),
      ),
    );
  }
}

class _NotesEmpty extends StatelessWidget {
  const _NotesEmpty();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Text(
        'No notes yet.',
        style: getTextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          lineHeight: 16,
          color: AppColors.uiMuted,
        ),
      ),
    );
  }
}

class _NotesError extends StatelessWidget {
  const _NotesError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiHighlightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              lineHeight: 16,
              color: AppColors.uiBody,
            ),
          ),
          SizedBox(height: 8.sp),
          TextButton(
            onPressed: onRetry,
            child: Text(
              'Retry',
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                lineHeight: 16,
                color: AppColors.primarybutton,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

IconData _iconFromName(String name) {
  switch (name) {
    case "balance":
      return Icons.balance;
    case "restaurant":
      return Icons.restaurant_menu;
    case "directions_walk":
      return Icons.monitor_heart_outlined;
    case "bedtime":
      return Icons.bedtime;
    case "sentiment_dissatisfied_rounded":
      return Icons.air;
    case "water_drop_outlined":
      return Icons.water_drop_outlined;
    case "analytics":
      return Icons.analytics_outlined;
    case "chat_bubble_outline":
      return Icons.chat_bubble_outline;
    case "edit_note":
      return Icons.edit_note;
    case "calendar_today":
      return Icons.calendar_today;
    case "tune":
      return Icons.tune;
    case "monitor_weight":
      return Icons.monitor_weight;
    case "query_stats":
      return Icons.query_stats;
    case "apple":
      return Icons.apple;
    default:
      return Icons.circle;
  }
}

class _ConnectedProgramCard extends StatelessWidget {
  const _ConnectedProgramCard({required this.controller});

  final IndivualClientController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final hasActiveProgram = controller.assignedProgram.value != null;
      final selectedProgram = controller.selectedProgramToAssign.value;
      final isSelectedValid = selectedProgram != null &&
          controller.availablePrograms.any((p) => p.id == selectedProgram.id);

      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.sp),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.sp),
          border: Border.all(color: AppColors.uiBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "CONNECTED PROGRAM",
                  style: getTextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    lineHeight: 14,
                    color: AppColors.uiMuted,
                  ).copyWith(letterSpacing: 0.5),
                ),
                if (hasActiveProgram)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 2.sp),
                    decoration: BoxDecoration(
                      color: AppColors.uiSuccessBg,
                      borderRadius: BorderRadius.circular(12.sp),
                    ),
                    child: Text(
                      (controller.assignedProgram.value!.status.isNotEmpty
                          ? controller.assignedProgram.value!.status
                          : "ACTIVE").toUpperCase(),
                      style: getTextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        lineHeight: 12,
                        color: AppColors.uiSuccessText,
                      ),
                    ),
                  ),
              ],
            ),
            if (hasActiveProgram) ...[
              SizedBox(height: 12.sp),
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.sp),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF6F6),
                      borderRadius: BorderRadius.circular(10.sp),
                    ),
                    child: Icon(
                      Icons.menu_book_outlined,
                      color: const Color(0xFF18A0A8),
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 12.sp),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.assignedProgram.value!.name,
                          style: getTextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            lineHeight: 18,
                            color: AppColors.uiTitle,
                          ),
                        ),
                        SizedBox(height: 4.sp),
                        Text(
                          "${controller.assignedProgram.value!.durationLabel} • ${controller.assignedProgram.value!.primaryGoal}",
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
                ],
              ),
            ] else ...[
              SizedBox(height: 12.sp),
              Text(
                "No program assigned yet.",
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.uiSubtitle,
                ),
              ),
            ],
            SizedBox(height: 16.sp),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 38.sp,
                    padding: EdgeInsets.symmetric(horizontal: 12.sp),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10.sp),
                      border: Border.all(color: AppColors.uiBorder),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<ProgramModel>(
                        dropdownColor: Colors.white,
                        value: isSelectedValid ? selectedProgram : null,
                        isExpanded: true,
                        icon: Icon(Icons.keyboard_arrow_down,
                            size: 18.sp, color: AppColors.uiMuted),
                        hint: Text(
                          "Select a program",
                          style: getTextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            lineHeight: 16,
                            color: AppColors.uiMuted,
                          ),
                        ),
                        items: controller.availablePrograms.map((program) {
                          return DropdownMenuItem<ProgramModel>(
                            value: program,
                            child: Text(
                              program.name,
                              style: getTextStyle(
                               fontSize: 12,
                                fontWeight: FontWeight.w500,
                                lineHeight: 16,
                                color: AppColors.uiBody,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (program) {
                          controller.selectedProgramToAssign.value = program;
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8.sp),
                SizedBox(
                  height: 38.sp,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF18A0A8),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.sp),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 16.sp),
                    ),
                    onPressed: !isSelectedValid || controller.isAssigningProgram.value
                        ? null
                        : () => controller.assignProgramToClient(),
                    child: controller.isAssigningProgram.value
                        ? SizedBox(
                            width: 16.sp,
                            height: 16.sp,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            "Assign",
                            style: getTextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class _ConnectedProgramLoading extends StatelessWidget {
  const _ConnectedProgramLoading();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        width: double.infinity,
        height: 120.sp,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.sp),
          border: Border.all(color: AppColors.uiBorder),
        ),
      ),
    );
  }
}
