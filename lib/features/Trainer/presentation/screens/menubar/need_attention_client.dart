// ignore_for_file: unused_element

import 'package:biovue/core/core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/common/widgets/custom_switch.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/controllers/need_attention_client_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/ai_observed_metrics_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/view_all_clients_model.dart';

import 'controllers/client_attention_controller.dart';

class NeedAttentionClient extends StatelessWidget {
  const NeedAttentionClient({super.key});

  @override
  Widget build(BuildContext context) {
    final aiMetricsController =
        Get.isRegistered<NeedAttentionClientController>()
            ? Get.find<NeedAttentionClientController>()
            : Get.put(NeedAttentionClientController());
    final client = (Get.arguments as ClientModel?) ??
        const ClientModel(
          name: "Client",
          goal: "Fat Loss",
          status: "Need Attention",
          activity: "No recent activity",
          needsAttention: true,
          projectionUsage: SummaryCardData(
            title: "Projection Usage",
            value: "Next reset: 18 days",
            subtitle: "Last projection: 12 days ago",
          ),
        );

    final controller2 = Get.isRegistered<ClientAttentionController>()
        ? Get.find<ClientAttentionController>()
        : Get.put(ClientAttentionController());
    controller2.bindClient(client);
    aiMetricsController.bindClient(client);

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
                        horizontal: 10.sp,
                        vertical: 6.sp,
                      ),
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
                  const _AttentionBadge(),
                ],
              ),
              SizedBox(height: 16.sp),
              Text(
                client.name,
                style: getTextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  lineHeight: 26,
                  color: AppColors.uiTitle,
                ),
              ),
              SizedBox(height: 4.sp),
              Text(
                "12-Week Metabolic Reset",
                style: getTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  lineHeight: 18,
                  color: AppColors.uiSubtitle,
                ),
              ),
              SizedBox(height: 18.sp),
              const _SectionTitle(title: "Program Context"),
              SizedBox(height: 12.sp),
              Obx(() {
                if (aiMetricsController.isLoadingProgramContext.value) {
                  return const _ProgramContextLoadingGrid();
                }
                final String programName =
                    aiMetricsController.programName.value.isNotEmpty
                        ? aiMetricsController.programName.value
                        : '-';
                final String duration =
                    aiMetricsController.duration.value.isNotEmpty
                        ? aiMetricsController.duration.value
                        : '-';
                final String primaryGoal =
                    aiMetricsController.primaryGoal.value.isNotEmpty
                        ? aiMetricsController.primaryGoal.value
                        : '-';
                final String intensity =
                    aiMetricsController.intensity.value.isNotEmpty
                        ? aiMetricsController.intensity.value
                        : '-';

                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 12.sp,
                  mainAxisSpacing: 12.sp,
                  childAspectRatio: 1.25,
                  children: [
                    _InfoCard(label: "Program Name", value: programName),
                    _InfoCard(label: "Duration", value: duration),
                    _InfoCard(label: "Primary Goal", value: primaryGoal),
                    _InfoCard(label: "Intensity", value: intensity),
                  ],
                );
              }),
              SizedBox(height: 20.sp),
              const _SectionTitle(
                title: "Coach Set Targets",
                icon: Icons.track_changes,
              ),
              SizedBox(height: 12.sp),
              Obx(
                () => _NumericInputField(
                  label: "TARGET WEIGHT (LBS)",
                  value: controller2.targetWeight.value,
                  step: 1,
                  onChanged: (value) =>
                      controller2.targetWeight.value = value.toInt(),
                ),
              ),
              Obx(
                () => _DropdownField(
                  label: "WEEKLY WORKOUTS",
                  value: controller2.weeklyWorkoutsValue,
                  items: const [0, 2, 3, 4, 5, 6, 7],
                  formatLabel: (val) => "$val Sessions/Week",
                  onChanged: controller2.setWeeklyWorkouts,
                ),
              ),
              Obx(
                () => _DoubleNumericField(
                  label: "SLEEP TARGET RANGE (HRS)",
                  minValue: controller2.sleepMin.value,
                  maxValue: controller2.sleepMax.value,
                  onMinChanged: controller2.setSleepMin,
                  onMaxChanged: controller2.setSleepMax,
                ),
              ),
              Obx(
                () => _NumericInputField(
                  label: "HYDRATION TARGET (L)",
                  value: controller2.hydrationTarget.value,
                  step: 0.1,
                  onChanged: (value) =>
                      controller2.hydrationTarget.value = value.toDouble(),
                ),
              ),
              SizedBox(height: 20.sp),
              const _SectionTitle(
                title: "Ai Observed Metrics",
                subtitle: "Read-only live activity data.",
              ),
              SizedBox(height: 12.sp),
              Obx(
                () {
                  if (aiMetricsController.isLoadingObservedMetrics.value &&
                      aiMetricsController.observedMetrics.isEmpty) {
                    return const _ObservedMetricsLoading();
                  }

                  if (aiMetricsController
                          .observedMetricsError.value.isNotEmpty &&
                      aiMetricsController.observedMetrics.isEmpty) {
                    return _ObservedMetricsError(
                      message: aiMetricsController.observedMetricsError.value,
                      onRetry: aiMetricsController.fetchAiObservedMetrics,
                    );
                  }

                  if (aiMetricsController.observedMetrics.isEmpty) {
                    return const _ObservedMetricsEmpty();
                  }

                  return GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12.sp,
                    mainAxisSpacing: 12.sp,
                    childAspectRatio: 1.35,
                    children: aiMetricsController.observedMetrics
                        .map(
                          (AiObservedMetricModel item) => _ObservedCard(
                            title: item.title,
                            value: item.value,
                            updated: item.updated,
                          ),
                        )
                        .toList(),
                  );
                },
              ),
              SizedBox(height: 20.sp),
              const _SectionTitle(
                title: "Focus & Intensity Adjustment",
                icon: Icons.tune,
              ),
              SizedBox(height: 12.sp),
              Obx(
                () => _FocusDropdown(
                  label: "PROGRAM",
                  value: controller2.program.value,
                  items: controller2.programList,
                  onChanged: (value) => controller2.program.value = value,
                ),
              ),
              SizedBox(height: 12.sp),
              Text(
                "PRIMARY FOCUS AREA",
                style: getTextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  lineHeight: 14,
                  color: AppColors.uiMuted,
                ).copyWith(letterSpacing: 0.4),
              ),
              SizedBox(height: 8.sp),
              Container(
                padding: EdgeInsets.symmetric(vertical: 10.sp),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F4F2),
                  borderRadius: BorderRadius.circular(12.sp),
                ),
                child: Obx(() {
                  final selected = controller2.focusArea.value.toLowerCase();
                  return Column(
                    children: controller2.focusAreaList
                        .map(
                          (level) => _IntensityOption(
                            label: level,
                            isSelected: selected == level.toLowerCase().trim(),
                            onTap: () => controller2.focusArea.value = level,
                          ),
                        )
                        .toList(),
                  );
                }),
              ),
              SizedBox(height: 8.sp),
              Text(
                "THIS OVERRIDES THE TEMPLATE INTENSITY",
                style: getTextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  lineHeight: 14,
                  color: AppColors.warning,
                ),
              ),
              SizedBox(height: 20.sp),
              const _SectionTitle(
                title: "Client Visibility Controls",
                icon: Icons.remove_red_eye_outlined,
              ),
              SizedBox(height: 10.sp),
              Obx(() {
                return Column(
                  children: [
                    _VisibilityRow(
                      title: 'Show Program Goals To Client',
                      value: controller2.goals.value,
                      onChanged: (value) => controller2.goals.value = value,
                    ),
                    _VisibilityRow(
                      title: 'Show Personal Targets',
                      value: controller2.targets.value,
                      onChanged: (value) => controller2.targets.value = value,
                    ),
                    _VisibilityRow(
                      title: 'Show Progress Graphs',
                      value: controller2.graphs.value,
                      onChanged: (value) => controller2.graphs.value = value,
                    ),
                    _VisibilityRow(
                      title: 'Show AI Insights',
                      value: controller2.aiInsights.value,
                      onChanged: (value) =>
                          controller2.aiInsights.value = value,
                    ),
                  ],
                );
              }),
              SizedBox(height: 20.sp),
              const _SectionTitle(title: "Internal Coach Notes (Private)"),
              SizedBox(height: 10.sp),
              Obx(
                () => TextFormField(
                  initialValue: controller2.note.value,
                  onChanged: (value) => controller2.note.value = value,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText:
                        "Add observations, preferences, or follow-up reminders...",
                    filled: true,
                    fillColor: AppColors.uiSurface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.sp),
                      borderSide: BorderSide(color: AppColors.uiBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.sp),
                      borderSide: BorderSide(color: AppColors.uiBorder),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10.sp),
              Row(
                children: [
                  Icon(Icons.remove_red_eye_outlined,
                      size: 14.sp, color: AppColors.primarybutton),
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
              SizedBox(height: 16.sp),
              SizedBox(
                width: double.infinity,
                child: Obx(
                  () => CustomAppButton(
                    text: controller2.isSaving.value
                        ? "Saving..."
                        : "Save Adjustments",
                    onPressed: () {
                      if (controller2.isSaving.value) {
                        return;
                      }
                      controller2.saveAdjustProgram();
                    },
                    prefixIcon: controller2.isSaving.value
                        ? Icons.hourglass_top_rounded
                        : Icons.save_outlined,
                    fillColor: controller2.isSaving.value
                        ? AppColors.uiMuted
                        : AppColors.primarybutton,
                    textColor: Colors.white,
                    suffixIcon: null,
                    fontSize: 16,
                  ),
                ),
              ),
              Obx(
                () => controller2.isSaving.value
                    ? Padding(
                        padding: EdgeInsets.only(top: 8.sp),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 14.sp,
                              height: 14.sp,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primarybutton,
                              ),
                            ),
                            SizedBox(width: 8.sp),
                            Text(
                              "Saving adjustments...",
                              style: getTextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                lineHeight: 14,
                                color: AppColors.uiSubtitle,
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              // SizedBox(height: 10.sp),
              // SizedBox(
              //   width: double.infinity,
              //   child: CustomAppButton(
              //     text: "Reset To Program Defaults",
              //     onPressed: controller2.resetToProgramDefaults,
              //     prefixIcon: Icons.restart_alt,
              //     fillColor: Colors.white,
              //     textColor: AppColors.uiBody,
              //     borderColor: AppColors.primarybutton,
              //     suffixIcon: null,
              //     fontSize: 16,
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;

  const _SectionTitle({
    required this.title,
    this.subtitle,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16.sp, color: AppColors.uiTitle),
          SizedBox(width: 6.sp),
        ],
        Expanded(
          child: Column(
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
          ),
        ),
      ],
    );
  }
}

class _AttentionBadge extends StatelessWidget {
  const _AttentionBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 6.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.sp),
        border: Border.all(color: AppColors.uiHighlightBorder),
      ),
      child: Text(
        "Need Attention",
        style: getTextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          lineHeight: 14,
          color: AppColors.uiHighlightText,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String label;
  final String value;

  const _InfoCard({required this.label, required this.value});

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
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: getTextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              lineHeight: 14,
              color: AppColors.uiMuted,
            ).copyWith(letterSpacing: 0.4),
          ),
          SizedBox(height: 6.sp),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: getTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              lineHeight: 18,
              color: AppColors.uiTitle,
            ),
          ),
        ],
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final String label;
  final String hint;
  final IconData suffix;

  const _InputField({
    required this.label,
    required this.hint,
    required this.suffix,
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
              fontSize: 11,
              fontWeight: FontWeight.w600,
              lineHeight: 14,
              color: AppColors.uiMuted,
            ).copyWith(letterSpacing: 0.4),
          ),
          SizedBox(height: 6.sp),
          TextField(
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12.sp, vertical: 10.sp),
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
              suffixIcon: Icon(suffix, size: 18.sp, color: AppColors.uiMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class _NumericInputField extends StatelessWidget {
  final String label;
  final num value;
  final num step;
  final ValueChanged<num> onChanged;

  const _NumericInputField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.step = 1,
  });

  @override
  Widget build(BuildContext context) {
    final displayValue =
        step % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(1);

    return Padding(
      padding: EdgeInsets.only(bottom: 12.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: getTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              lineHeight: 14,
              color: AppColors.uiMuted,
            ).copyWith(letterSpacing: 0.4),
          ),
          SizedBox(height: 6.sp),
          _NumericInputBox(
            valueText: displayValue,
            onDecrement: () => onChanged(value - step < 0 ? 0 : value - step),
            onIncrement: () => onChanged(value + step),
          ),
        ],
      ),
    );
  }
}

class _DoubleNumericField extends StatelessWidget {
  final String label;
  final num minValue;
  final num maxValue;
  final ValueChanged<num> onMinChanged;
  final ValueChanged<num> onMaxChanged;

  const _DoubleNumericField({
    required this.label,
    required this.minValue,
    required this.maxValue,
    required this.onMinChanged,
    required this.onMaxChanged,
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
              fontSize: 11,
              fontWeight: FontWeight.w600,
              lineHeight: 14,
              color: AppColors.uiMuted,
            ).copyWith(letterSpacing: 0.4),
          ),
          SizedBox(height: 6.sp),
          Row(
            children: [
              Expanded(
                child: _NumericInputBox(
                  valueText: minValue.toStringAsFixed(0),
                  onDecrement: () =>
                      onMinChanged(minValue - 1 < 0 ? 0 : minValue - 1),
                  onIncrement: () => onMinChanged(minValue + 1),
                ),
              ),
              SizedBox(width: 10.sp),
              Expanded(
                child: _NumericInputBox(
                  valueText: maxValue.toStringAsFixed(0),
                  onDecrement: () =>
                      onMaxChanged(maxValue - 1 < 0 ? 0 : maxValue - 1),
                  onIncrement: () => onMaxChanged(maxValue + 1),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NumericInputBox extends StatelessWidget {
  final String valueText;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _NumericInputBox({
    required this.valueText,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 8.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              valueText,
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                lineHeight: 16,
                color: AppColors.uiTitle,
              ),
            ),
          ),
          _StepperIconColumn(
            onDecrement: onDecrement,
            onIncrement: onIncrement,
          ),
        ],
      ),
    );
  }
}

class _StepperIconColumn extends StatelessWidget {
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _StepperIconColumn({
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onIncrement,
          child: Icon(
            Icons.keyboard_arrow_up,
            size: 13.sp,
            color: AppColors.uiMuted,
          ),
        ),
        InkWell(
          onTap: onDecrement,
          child: Icon(
            Icons.keyboard_arrow_down,
            size: 13.sp,
            color: AppColors.uiMuted,
          ),
        ),
      ],
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String label;
  final num value;
  final List<num> items;
  final String Function(num) formatLabel;
  final ValueChanged<num> onChanged;

  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.formatLabel,
    required this.onChanged,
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
              fontSize: 11,
              fontWeight: FontWeight.w600,
              lineHeight: 14,
              color: AppColors.uiMuted,
            ).copyWith(letterSpacing: 0.4),
          ),
          SizedBox(height: 6.sp),
          DropdownButtonFormField<num>(
            initialValue: value,
            items: items
                .map(
                  (item) => DropdownMenuItem<num>(
                    value: item,
                    child: Text(formatLabel(item)),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value == null) {
                return;
              }
              onChanged(value);
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12.sp, vertical: 10.sp),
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
            icon: Icon(
              Icons.keyboard_arrow_down,
              size: 18.sp,
              color: AppColors.uiMuted,
            ),
            dropdownColor: Colors.white,
          ),
        ],
      ),
    );
  }
}

class _FocusDropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  const _FocusDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final String normalizedValue = value.trim();
    final List<String> normalizedItems = items
        .map((String item) => item.trim())
        .where((String item) => item.isNotEmpty)
        .toSet()
        .toList();
    final String? safeInitialValue = normalizedItems.contains(normalizedValue)
        ? normalizedValue
        : (normalizedItems.isNotEmpty ? normalizedItems.first : null);

    return Padding(
      padding: EdgeInsets.only(bottom: 12.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: getTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              lineHeight: 14,
              color: AppColors.uiMuted,
            ).copyWith(letterSpacing: 0.4),
          ),
          SizedBox(height: 6.sp),
          DropdownButtonFormField<String>(
            initialValue: safeInitialValue,
            items: normalizedItems
                .map(
                  (item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value == null) {
                return;
              }
              onChanged(value);
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12.sp, vertical: 10.sp),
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
            icon: Icon(
              Icons.keyboard_arrow_down,
              size: 18.sp,
              color: AppColors.uiMuted,
            ),
            dropdownColor: Colors.white,
          ),
        ],
      ),
    );
  }
}

class _ObservedMetricsLoading extends StatelessWidget {
  const _ObservedMetricsLoading();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12.sp,
      mainAxisSpacing: 12.sp,
      childAspectRatio: 1.35,
      children: const [
        _ShimmerTile(),
        _ShimmerTile(),
        _ShimmerTile(),
        _ShimmerTile(),
      ],
    );
  }
}

class _ProgramContextLoadingGrid extends StatelessWidget {
  const _ProgramContextLoadingGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12.sp,
      mainAxisSpacing: 12.sp,
      childAspectRatio: 1.25,
      children: const [
        _ShimmerTile(),
        _ShimmerTile(),
        _ShimmerTile(),
        _ShimmerTile(),
      ],
    );
  }
}

class _ShimmerTile extends StatelessWidget {
  const _ShimmerTile();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: const _ShimmerBlock(),
    );
  }
}

class _ShimmerBlock extends StatelessWidget {
  const _ShimmerBlock();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Padding(
        padding: EdgeInsets.all(8.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: const [
            _ShimmerLine(widthFactor: 0.6, height: 10),
            SizedBox(height: 8),
            _ShimmerLine(widthFactor: 0.85, height: 12),
            SizedBox(height: 8),
            _ShimmerLine(widthFactor: 0.5, height: 10),
          ],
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

class _ObservedMetricsError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ObservedMetricsError({
    required this.message,
    required this.onRetry,
  });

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
              fontSize: 11,
              fontWeight: FontWeight.w500,
              lineHeight: 14,
              color: AppColors.uiBody,
            ),
          ),
          SizedBox(height: 8.sp),
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: onRetry,
              borderRadius: BorderRadius.circular(8.sp),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.sp,
                  vertical: 6.sp,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.sp),
                  border: Border.all(color: AppColors.primarybutton),
                ),
                child: Text(
                  'Retry',
                  style: getTextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    lineHeight: 14,
                    color: AppColors.primarybutton,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ObservedMetricsEmpty extends StatelessWidget {
  const _ObservedMetricsEmpty();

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
        'No observed metrics found.',
        style: getTextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          lineHeight: 14,
          color: AppColors.uiSubtitle,
        ),
      ),
    );
  }
}

class _ObservedCard extends StatelessWidget {
  final String title;
  final String value;
  final String updated;

  const _ObservedCard({
    required this.title,
    required this.value,
    required this.updated,
  });

  @override
  Widget build(BuildContext context) {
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
          Text(
            title,
            style: getTextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              lineHeight: 14,
              color: AppColors.uiMuted,
            ).copyWith(letterSpacing: 0.4),
          ),
          SizedBox(height: 6.sp),
          Text(
            value,
            style: getTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              lineHeight: 18,
              color: AppColors.uiTitle,
            ),
          ),
          SizedBox(height: 8.sp),
          Row(
            children: [
              Container(
                width: 6.sp,
                height: 6.sp,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 6.sp),
              Text(
                "AI OBSERVED",
                style: getTextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  lineHeight: 12,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          SizedBox(height: 6.sp),
          Text(
            updated,
            style: getTextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w400,
              lineHeight: 12,
              color: AppColors.uiSubtitle,
            ),
          ),
        ],
      ),
    );
  }
}

class _IntensityOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const _IntensityOption({
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.sp),
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 4.sp),
        padding: EdgeInsets.symmetric(vertical: 8.sp),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8.sp),
        ),
        child: Center(
          child: Text(
            label,
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              lineHeight: 16,
              color: AppColors.uiTitle,
            ),
          ),
        ),
      ),
    );
  }
}

class _VisibilityRow extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _VisibilityRow({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.sp),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                lineHeight: 16,
                color: AppColors.uiBody,
              ),
            ),
          ),
          CustomSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
