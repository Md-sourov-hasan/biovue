import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/controllers/habit_controller.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/models/habit_model.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/presentation/habit_logging.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/presentation/habit_progress.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/habit_insight_card.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/habit_status_chip.dart';
import 'package:biovue/features/User/widgets/user_appbar.dart';
import 'package:biovue/features/User/widgets/user_plan_feature_gate.dart';
import 'package:biovue/features/nutritionist/presentation/screens/food_log_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class HabitDetailsScreen extends StatelessWidget {
  const HabitDetailsScreen({super.key});

  void _openLogScreen(HabitDetailModel detail) {
    if (detail.title == 'Nutrition') {
      Get.to(() => const FoodLogScreen());
      return;
    }
    Get.to(() => const HabitLoggingScreen());
  }

  @override
  Widget build(BuildContext context) {
    final HabitController controller = Get.isRegistered<HabitController>()
        ? Get.find<HabitController>()
        : Get.put(HabitController());

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      appBar: UserSectionAppBar(
        backLabel: 'Back to Habit',
        onBack: Get.back,
      ),
      body: SafeArea(
        child: UserPlanFeatureGate(
          feature: UserPlanFeature.habits,
          child: Obx(() {
            final HabitDetailModel detail = controller.currentDetail;
            final HabitDashboardItemModel selectedHabit =
                controller.selectedHabit;
            final _HabitPalette palette = _HabitPalette.fromTitle(detail.title);
            final List<_SnapshotMetricData> metrics = <_SnapshotMetricData>[
              _SnapshotMetricData(
                label: 'Weekly Average',
                value: _valueOrDash(detail.weeklyAverage),
                icon: Icons.auto_graph_rounded,
              ),
              _SnapshotMetricData(
                label: 'Consistency',
                value: _valueOrDash(detail.consistency),
                icon: Icons.verified_rounded,
              ),
              _SnapshotMetricData(
                label: 'Days Logged',
                value: _valueOrDash(detail.daysLogged),
                icon: Icons.calendar_month_rounded,
              ),
              _SnapshotMetricData(
                label: 'Best Streak',
                value: _valueOrDash(detail.bestStreak),
                icon: Icons.local_fire_department_rounded,
              ),
              _SnapshotMetricData(
                label: 'Current Trend',
                value: _valueOrDash(detail.currentTrend),
                icon: Icons.trending_up_rounded,
                valueColor: const Color(0xFF14804A),
              ),
              _SnapshotMetricData(
                label: 'Weekly Ratio',
                value: _valueOrDash(selectedHabit.ratioLabel),
                icon: LucideIcons.calendarRange,
              ),
            ];

            return RefreshIndicator(
              color: palette.primary,
              onRefresh: () async {
                await controller.refreshCardData();
                await controller.refreshSelectedHabitDetails();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HabitHeroCard(
                      detail: detail,
                      status: selectedHabit.status,
                      ratioLabel: selectedHabit.ratioLabel,
                      palette: palette,
                      onViewProgress: () =>
                          Get.to(() => const HabitProgressScreen()),
                      onLogNow: () => _openLogScreen(detail),
                    ),
                    const SizedBox(height: 16),
                    _SnapshotCard(
                      palette: palette,
                      reportPeriod: detail.reportPeriod,
                      metrics: metrics,
                    ),
                    const SizedBox(height: 16),
                    _WhyThisMattersCard(
                      palette: palette,
                      description: detail.whyText,
                    ),
                    if (detail.insight.description.trim().isNotEmpty) ...[
                      const SizedBox(height: 16),
                      HabitInsightCard(item: detail.insight),
                    ],
                    if (detail.coachNote != null) ...[
                      const SizedBox(height: 12),
                      HabitInsightCard(item: detail.coachNote!),
                    ],
                    if (detail.professionNotes.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _ProfessionalNotesCard(
                        palette: palette,
                        notes: detail.professionNotes,
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

String _valueOrDash(String value) {
  final String normalized = value.trim();
  if (normalized.isEmpty) {
    return '--';
  }
  return normalized;
}

String _heroSubtitleForTitle(String title) {
  switch (title) {
    case 'Sleep':
      return 'Protect recovery with steadier nights and cleaner routines.';
    case 'Activity':
      return 'Stay consistent with movement and spot quiet weeks early.';
    case 'Hydration':
      return 'Keep daily intake steady so focus and performance stay up.';
    case 'Nutrition':
      return 'Use simple meal patterns to support better energy each day.';
    case 'Stress':
      return 'Notice pressure patterns early and keep recovery in the loop.';
    default:
      return 'Track the pattern, understand the signal, and act faster.';
  }
}

class _HabitHeroCard extends StatelessWidget {
  const _HabitHeroCard({
    required this.detail,
    required this.status,
    required this.ratioLabel,
    required this.palette,
    required this.onViewProgress,
    required this.onLogNow,
  });

  final HabitDetailModel detail;
  final HabitStatusType status;
  final String ratioLabel;
  final _HabitPalette palette;
  final VoidCallback onViewProgress;
  final VoidCallback onLogNow;

  @override
  Widget build(BuildContext context) {
    final bool hasTarget = detail.title != 'Stress' &&
        (detail.targetValue.trim().isNotEmpty ||
            detail.targetNote.trim().isNotEmpty);
    final List<Widget> metadata = <Widget>[
      if (detail.reportPeriod.trim().isNotEmpty)
        _HeroMetaChip(
          icon: Icons.schedule_rounded,
          label: detail.reportPeriod.trim(),
        ),
      if (ratioLabel.trim().isNotEmpty)
        _HeroMetaChip(
          icon: LucideIcons.calendarRange,
          label: ratioLabel.trim(),
        ),
      if (detail.targetNote.trim().isNotEmpty)
        _HeroMetaChip(
          icon: Icons.flag_outlined,
          label: detail.targetNote.trim(),
        ),
    ];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            palette.primary,
            palette.deep,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: palette.deep.withValues(alpha: 0.24),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -34,
            right: -18,
            child: Container(
              width: 132,
              height: 132,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -52,
            left: -12,
            child: Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 56,
                      width: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Icon(
                        detail.icon,
                        size: 28,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    HabitStatusChip(status: status),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  detail.title,
                  style: appBoldStyle(
                    fontSize: 29,
                    lineHeight: 34,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _heroSubtitleForTitle(detail.title),
                  style: appRegularStyle(
                    fontSize: 14.2,
                    lineHeight: 21,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                if (metadata.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: metadata,
                  ),
                ],
                if (hasTarget) ...[
                  const SizedBox(height: 16),
                  _TargetHighlightCard(
                    targetValue: _valueOrDash(detail.targetValue),
                    targetNote: detail.targetNote,
                  ),
                ],
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final Widget primaryButton = _HeroActionButton(
                      label: 'View Progress',
                      icon: LucideIcons.lineChart,
                      onTap: onViewProgress,
                      isPrimary: true,
                      palette: palette,
                    );
                    final Widget secondaryButton = _HeroActionButton(
                      label: detail.detailsActionText,
                      icon: LucideIcons.plusCircle,
                      onTap: onLogNow,
                      isPrimary: false,
                      palette: palette,
                    );

                    if (constraints.maxWidth < 370) {
                      return Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: primaryButton,
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: secondaryButton,
                          ),
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(
                          child: primaryButton,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: secondaryButton,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMetaChip extends StatelessWidget {
  const _HeroMetaChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: Colors.white,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: appMediumStyle(
              fontSize: 11.5,
              lineHeight: 14,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _TargetHighlightCard extends StatelessWidget {
  const _TargetHighlightCard({
    required this.targetValue,
    required this.targetNote,
  });

  final String targetValue;
  final String targetNote;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Suggested Target',
                  style: appMediumStyle(
                    fontSize: 12,
                    lineHeight: 15,
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  targetValue,
                  style: appBoldStyle(
                    fontSize: 24,
                    lineHeight: 28,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          if (targetNote.trim().isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                targetNote.trim(),
                style: appMediumStyle(
                  fontSize: 11,
                  lineHeight: 14,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroActionButton extends StatelessWidget {
  const _HeroActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
    required this.isPrimary,
    required this.palette,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isPrimary;
  final _HabitPalette palette;

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor =
        isPrimary ? Colors.white : Colors.white.withValues(alpha: 0.1);
    final Color borderColor =
        isPrimary ? Colors.transparent : Colors.white.withValues(alpha: 0.2);
    final Color foregroundColor = isPrimary ? palette.deep : Colors.white;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: foregroundColor,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: appBoldStyle(
                    fontSize: 13.2,
                    lineHeight: 16,
                    color: foregroundColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SnapshotCard extends StatelessWidget {
  const _SnapshotCard({
    required this.palette,
    required this.reportPeriod,
    required this.metrics,
  });

  final _HabitPalette palette;
  final String reportPeriod;
  final List<_SnapshotMetricData> metrics;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD8E4F2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0E0B1021),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: palette.soft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.insights_rounded,
                  size: 20,
                  color: palette.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pattern Snapshot',
                      style: appBoldStyle(
                        fontSize: 18,
                        lineHeight: 22,
                        color: const Color(0xFF16324A),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      reportPeriod.trim().isEmpty
                          ? 'Your most recent habit summary'
                          : reportPeriod.trim(),
                      style: appRegularStyle(
                        fontSize: 12.8,
                        lineHeight: 18,
                        color: const Color(0xFF617184),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              const double spacing = 12;
              final int columns = constraints.maxWidth >= 560 ? 3 : 2;
              final double cardWidth =
                  (constraints.maxWidth - (spacing * (columns - 1))) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: metrics
                    .map(
                      (metric) => SizedBox(
                        width: cardWidth,
                        child: _SnapshotMetricCard(
                          palette: palette,
                          data: metric,
                        ),
                      ),
                    )
                    .toList(growable: false),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SnapshotMetricData {
  const _SnapshotMetricData({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;
}

class _SnapshotMetricCard extends StatelessWidget {
  const _SnapshotMetricCard({
    required this.palette,
    required this.data,
  });

  final _HabitPalette palette;
  final _SnapshotMetricData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 13, 13, 13),
      decoration: BoxDecoration(
        color: palette.soft.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: palette.primary.withValues(alpha: 0.14),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              data.icon,
              size: 18,
              color: palette.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            data.label,
            style: appMediumStyle(
              fontSize: 11.5,
              lineHeight: 15,
              color: const Color(0xFF607182),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data.value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: appBoldStyle(
              fontSize: 20,
              lineHeight: 24,
              color: data.valueColor ?? const Color(0xFF183247),
            ),
          ),
        ],
      ),
    );
  }
}

class _WhyThisMattersCard extends StatelessWidget {
  const _WhyThisMattersCard({
    required this.palette,
    required this.description,
  });

  final _HabitPalette palette;
  final String description;

  @override
  Widget build(BuildContext context) {
    final String body = description.trim().isEmpty
        ? 'Keep logging consistently to reveal clearer patterns and better next steps.'
        : description.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD8E4F2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: palette.soft,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              Icons.lightbulb_outline_rounded,
              size: 22,
              color: palette.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Why This Matters',
                  style: appBoldStyle(
                    fontSize: 17,
                    lineHeight: 21,
                    color: const Color(0xFF16324A),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  body,
                  style: appRegularStyle(
                    fontSize: 13.8,
                    lineHeight: 22,
                    color: const Color(0xFF3E4D5E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfessionalNotesCard extends StatelessWidget {
  const _ProfessionalNotesCard({
    required this.palette,
    required this.notes,
  });

  final _HabitPalette palette;
  final List<HabitProfessionNoteModel> notes;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD8E4F2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: palette.soft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.sticky_note_2_outlined,
                  size: 20,
                  color: palette.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Professional Notes',
                  style: appBoldStyle(
                    fontSize: 17,
                    lineHeight: 21,
                    color: const Color(0xFF16324A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...notes.map(
            (note) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                decoration: BoxDecoration(
                  color: palette.soft.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: palette.primary.withValues(alpha: 0.12),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (note.providerName.trim().isNotEmpty ||
                        note.createdAt.trim().isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (note.providerName.trim().isNotEmpty)
                            _NoteLabel(
                              icon: Icons.person_outline_rounded,
                              label: note.providerName.trim(),
                            ),
                          if (note.createdAt.trim().isNotEmpty)
                            _NoteLabel(
                              icon: Icons.schedule_rounded,
                              label: note.createdAt.trim(),
                            ),
                        ],
                      ),
                    if (note.providerName.trim().isNotEmpty ||
                        note.createdAt.trim().isNotEmpty)
                      const SizedBox(height: 10),
                    Text(
                      note.note.trim(),
                      style: appRegularStyle(
                        fontSize: 13.5,
                        lineHeight: 21,
                        color: const Color(0xFF3D4E61),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteLabel extends StatelessWidget {
  const _NoteLabel({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: const Color(0xFF5A6D81),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: appMediumStyle(
              fontSize: 11,
              lineHeight: 14,
              color: const Color(0xFF5A6D81),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitPalette {
  const _HabitPalette({
    required this.primary,
    required this.deep,
    required this.soft,
  });

  final Color primary;
  final Color deep;
  final Color soft;

  factory _HabitPalette.fromTitle(String title) {
    switch (title) {
      case 'Sleep':
        return const _HabitPalette(
          primary: Color(0xFF356FE6),
          deep: Color(0xFF193E9A),
          soft: Color(0xFFEAF1FF),
        );
      case 'Activity':
        return const _HabitPalette(
          primary: Color(0xFFE07A21),
          deep: Color(0xFF985012),
          soft: Color(0xFFFFF0E1),
        );
      case 'Hydration':
        return const _HabitPalette(
          primary: Color(0xFF0F9D92),
          deep: Color(0xFF0B6860),
          soft: Color(0xFFE4F8F5),
        );
      case 'Nutrition':
        return const _HabitPalette(
          primary: Color(0xFF2B9A62),
          deep: Color(0xFF1D6842),
          soft: Color(0xFFE8F8EE),
        );
      case 'Stress':
        return const _HabitPalette(
          primary: Color(0xFFCC6E2B),
          deep: Color(0xFF8B4718),
          soft: Color(0xFFFFF1E8),
        );
      default:
        return const _HabitPalette(
          primary: Color(0xFF356FE6),
          deep: Color(0xFF193E9A),
          soft: Color(0xFFEAF1FF),
        );
    }
  }
}
