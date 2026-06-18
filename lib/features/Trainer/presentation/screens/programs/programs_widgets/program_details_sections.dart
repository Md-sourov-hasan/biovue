import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_set_details_model.dart';

class ProgramOverviewCard extends StatelessWidget {
  const ProgramOverviewCard({
    super.key,
    required this.details,
    this.onEdit,
  });

  final ProgramSetDetailsModel details;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final _StatusPillStyle statusStyle = _resolveStatusStyle(details.status);

    return Container(
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sp),
        border: Border.all(color: AppColors.uiBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.uiCardShadow,
            blurRadius: 18.sp,
            offset: Offset(0, 10.sp),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Program Overview',
                  style: getTextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    lineHeight: 22,
                    color: AppColors.uiTitle,
                  ),
                ),
              ),
              if (onEdit != null) ...[
                TextButton(
                  onPressed: onEdit,
                  style: TextButton.styleFrom(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.sp, vertical: 6.sp),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18.sp),
                      side: BorderSide(color: AppColors.uiBorder),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.pencil,
                        size: 14.sp,
                        color: AppColors.uiTitle,
                      ),
                      SizedBox(width: 6.sp),
                      Text(
                        'Edit',
                        style: getTextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          lineHeight: 14,
                          color: AppColors.uiTitle,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.sp),
              ],
              if (details.status.isNotEmpty)
                StatusPill(
                  label: details.status,
                  backgroundColor: statusStyle.backgroundColor,
                  textColor: statusStyle.textColor,
                ),
            ],
          ),
          if (details.overviewText.isNotEmpty) ...[
            SizedBox(height: 8.sp),
            Text(
              details.overviewText,
              style: getTextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w400,
                lineHeight: 16,
                color: AppColors.uiSubtitle,
              ),
            ),
          ],
          if (details.name.isNotEmpty) ...[
            SizedBox(height: 14.sp),
            Text(
              details.name,
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                lineHeight: 20,
                color: AppColors.uiTitle,
              ),
            ),
          ],
          if (details.durationLabel.isNotEmpty) ...[
            SizedBox(height: 12.sp),
            OverviewMetaRow(
              icon: LucideIcons.calendar,
              text: details.durationLabel,
            ),
          ],
          if (details.primaryGoal.isNotEmpty) ...[
            SizedBox(height: 8.sp),
            OverviewMetaRow(
              icon: LucideIcons.target,
              text: details.primaryGoal,
            ),
          ],
          if (details.targetIntensity.isNotEmpty) ...[
            SizedBox(height: 8.sp),
            OverviewMetaRow(
              icon: LucideIcons.activity,
              text: '${details.targetIntensity} Intensity',
            ),
          ],
          if (details.clientsCount > 0) ...[
            SizedBox(height: 8.sp),
            OverviewMetaRow(
              icon: LucideIcons.users,
              text: '${details.clientsCount} Assigned Client'
                  '${details.clientsCount == 1 ? '' : 's'}',
            ),
          ],
        ],
      ),
    );
  }
}

class OverviewMetaRow extends StatelessWidget {
  const OverviewMetaRow({
    super.key,
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16.sp, color: AppColors.primarybutton),
        SizedBox(width: 8.sp),
        Expanded(
          child: Text(
            text,
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              lineHeight: 16,
              color: AppColors.primarybutton,
            ),
          ),
        ),
      ],
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 6.sp),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18.sp),
        border: Border.all(color: textColor.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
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

class FocusAreaCard extends StatelessWidget {
  const FocusAreaCard({
    super.key,
    required this.title,
    required this.items,
  });

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
              fontSize: 14,
              fontWeight: FontWeight.w400,
              lineHeight: 18,
              color: AppColors.uiTitle,
            ),
          ),
          SizedBox(height: 10.sp),
          Wrap(
            spacing: 8.sp,
            runSpacing: 8.sp,
            children: items
                .map(
                  (String item) => Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.sp, vertical: 6.sp),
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
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}

class ProgramStructureCard extends StatelessWidget {
  const ProgramStructureCard({
    super.key,
    required this.details,
  });

  final ProgramSetDetailsModel details;

  @override
  Widget build(BuildContext context) {
    final List<_StructureItem> items = <_StructureItem>[
      if (details.primaryGoal.isNotEmpty)
        _StructureItem(
          title: 'Primary Goal',
          value: details.primaryGoal,
        ),
      if (details.durationLabel.isNotEmpty)
        _StructureItem(
          title: 'Duration',
          value: details.durationLabel,
          isUppercaseTitle: true,
        ),
      if (details.weeklyTargetLabel.isNotEmpty)
        _StructureItem(
          title: 'Frequency',
          value: details.weeklyTargetLabel,
          isUppercaseTitle: true,
        ),
      if (details.targetIntensity.isNotEmpty)
        _StructureItem(
          title: 'Intensity Target',
          value: details.targetIntensity,
          isUppercaseTitle: true,
        ),
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Program Structure',
            style: getTextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              lineHeight: 20,
              color: AppColors.uiTitle,
            ),
          ),
          SizedBox(height: 12.sp),
          ...items.map(
            (_StructureItem item) => Padding(
              padding: EdgeInsets.only(bottom: item == items.last ? 0 : 10.sp),
              child: StructureTile(
                title: item.title,
                value: item.value,
                isUppercaseTitle: item.isUppercaseTitle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StructureTile extends StatelessWidget {
  const StructureTile({
    super.key,
    required this.title,
    required this.value,
    this.isUppercaseTitle = false,
  });

  final String title;
  final String value;
  final bool isUppercaseTitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isUppercaseTitle ? title.toUpperCase() : title,
            style: getTextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              lineHeight: 14,
              color: AppColors.uiMuted,
            ).copyWith(letterSpacing: 0.4),
          ),
          SizedBox(height: 6.sp),
          Text(
            value,
            style: getTextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              lineHeight: 16,
              color: AppColors.uiBody,
            ),
          ),
        ],
      ),
    );
  }
}

class WellnessTargetsSection extends StatelessWidget {
  const WellnessTargetsSection({
    super.key,
    required this.details,
  });

  final ProgramSetDetailsModel details;

  @override
  Widget build(BuildContext context) {
    final List<_WellnessTarget> targets = <_WellnessTarget>[
      if (details.calories != null)
        _WellnessTarget(
          icon: LucideIcons.activity,
          value: '${_formatNumericValue(details.calories)} KCAL',
          label: 'DAILY CALORIE TARGET',
          iconBg: const Color(0xFFFFF2E0),
          iconColor: const Color(0xFFF59E0B),
        ),
      if (details.protein != null)
        _WellnessTarget(
          icon: LucideIcons.scale,
          value: '${_formatNumericValue(details.protein)} G/DAY',
          label: 'PROTEIN TARGET',
          iconBg: const Color(0xFFE7F0FF),
          iconColor: const Color(0xFF3B82F6),
        ),
      if (details.carbs != null)
        _WellnessTarget(
          icon: LucideIcons.apple,
          value: '${_formatNumericValue(details.carbs)} G/DAY',
          label: 'CARBS TARGET',
          iconBg: const Color(0xFFE7F9F5),
          iconColor: const Color(0xFF10B981),
        ),
      if (details.fat != null)
        _WellnessTarget(
          icon: LucideIcons.moon,
          value: '${_formatNumericValue(details.fat)} G/DAY',
          label: 'FAT TARGET',
          iconBg: const Color(0xFFFCEFE7),
          iconColor: const Color(0xFFB45309),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Coach-set Wellness Targets',
          style: getTextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            lineHeight: 20,
            color: AppColors.uiTitle,
          ),
        ),
        SizedBox(height: 12.sp),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12.sp,
          crossAxisSpacing: 12.sp,
          childAspectRatio: 1.05,
          children: targets
              .map(
                (_WellnessTarget target) => WellnessTargetCard(target: target),
              )
              .toList(growable: false),
        ),
        SizedBox(height: 10.sp),
        Text(
          'Wellness Targets - Not Medical Advice. Clients Cannot Edit These Values.',
          style: getTextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            lineHeight: 14,
            color: AppColors.primarybutton,
          ),
        ),
      ],
    );
  }
}

class _WellnessTarget {
  const _WellnessTarget({
    required this.icon,
    required this.value,
    required this.label,
    required this.iconBg,
    required this.iconColor,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color iconBg;
  final Color iconColor;
}

class WellnessTargetCard extends StatelessWidget {
  const WellnessTargetCard({
    super.key,
    required this.target,
  });

  final _WellnessTarget target;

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
          Container(
            padding: EdgeInsets.all(8.sp),
            decoration: BoxDecoration(
              color: target.iconBg,
              borderRadius: BorderRadius.circular(10.sp),
            ),
            child: Icon(target.icon, size: 18.sp, color: target.iconColor),
          ),
          SizedBox(height: 10.sp),
          Text(
            target.value,
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              lineHeight: 16,
              color: AppColors.uiTitle,
            ),
          ),
          SizedBox(height: 4.sp),
          Text(
            target.label,
            style: getTextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              lineHeight: 14,
              color: AppColors.uiMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class AssignedClientsSection extends StatelessWidget {
  const AssignedClientsSection({
    super.key,
    required this.clients,
    required this.note,
  });

  final List<ProgramAssignedClientModel> clients;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ASSIGNED CLIENTS',
          style: getTextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            lineHeight: 16,
            color: AppColors.uiTitle,
          ).copyWith(letterSpacing: 0.4),
        ),
        SizedBox(height: 10.sp),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 4.sp),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.sp),
            border: Border.all(color: AppColors.uiBorder),
          ),
          child: Column(
            children: List.generate(
              clients.length,
              (int index) => AssignedClientRow(
                client: clients[index],
                showDivider: index != clients.length - 1,
              ),
            ),
          ),
        ),
        if (note.isNotEmpty) ...[
          SizedBox(height: 8.sp),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.sp),
            child: Text(
              note,
              style: getTextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                lineHeight: 14,
                color: AppColors.uiSubtitle,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class AssignedClientRow extends StatelessWidget {
  const AssignedClientRow({
    super.key,
    required this.client,
    required this.showDivider,
  });

  final ProgramAssignedClientModel client;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final String normalized = client.status.toLowerCase();
    final Color statusColor = normalized.contains('attention') ||
            normalized.contains('risk')
        ? AppColors.error
        : AppColors.uiSuccessText;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 10.sp),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      client.name,
                      style: getTextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        lineHeight: 16,
                        color: AppColors.uiBody,
                      ),
                    ),
                    if (client.status.isNotEmpty) ...[
                      SizedBox(height: 4.sp),
                      Text(
                        client.status,
                        style: getTextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          lineHeight: 14,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showDivider) Divider(color: AppColors.uiBorder, height: 1),
      ],
    );
  }
}

class SupplementRecommendationsSection extends StatelessWidget {
  const SupplementRecommendationsSection({
    super.key,
    required this.items,
  });

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Supplement Recommendations',
          style: getTextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            lineHeight: 20,
            color: AppColors.uiTitle,
          ),
        ),
        SizedBox(height: 10.sp),
        ...items.map(
          (String item) => SupplementTile(label: item),
        ),
      ],
    );
  }
}

class SupplementTile extends StatelessWidget {
  const SupplementTile({
    super.key,
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.sp),
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 10.sp),
      decoration: BoxDecoration(
        color: const Color(0xFFE7F7F5),
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.sp),
            decoration: BoxDecoration(
              color: const Color(0xFFD6F0EE),
              borderRadius: BorderRadius.circular(10.sp),
            ),
            child: Icon(
              LucideIcons.apple,
              size: 18.sp,
              color: AppColors.primarybutton,
            ),
          ),
          SizedBox(width: 10.sp),
          Expanded(
            child: Text(
              label,
              style: getTextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                lineHeight: 16,
                color: AppColors.uiBody,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CustomMetricsSection extends StatelessWidget {
  const CustomMetricsSection({
    super.key,
    required this.metrics,
  });

  final List<ProgramCustomMetricModel> metrics;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CUSTOM METRICS TRACKED',
          style: getTextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            lineHeight: 16,
            color: AppColors.uiTitle,
          ).copyWith(letterSpacing: 0.4),
        ),
        SizedBox(height: 8.sp),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 4.sp),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.sp),
            border: Border.all(color: AppColors.uiBorder),
          ),
          child: Column(
            children: List.generate(
              metrics.length,
              (int index) => MetricRow(
                item: metrics[index],
                showDivider: index != metrics.length - 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class MetricRow extends StatelessWidget {
  const MetricRow({
    super.key,
    required this.item,
    required this.showDivider,
  });

  final ProgramCustomMetricModel item;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 10.sp),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: getTextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        lineHeight: 16,
                        color: AppColors.uiBody,
                      ),
                    ),
                    if (item.subtitle.isNotEmpty) ...[
                      SizedBox(height: 4.sp),
                      Text(
                        item.subtitle,
                        style: getTextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          lineHeight: 14,
                          color: AppColors.uiSubtitle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (item.value.isNotEmpty)
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.sp, vertical: 6.sp),
                  decoration: BoxDecoration(
                    color: AppColors.uiSuccessBg,
                    borderRadius: BorderRadius.circular(8.sp),
                  ),
                  child: Text(
                    item.value,
                    style: getTextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      lineHeight: 14,
                      color: AppColors.uiSuccessText,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (showDivider) Divider(color: AppColors.uiBorder, height: 1),
      ],
    );
  }
}

class _StructureItem {
  const _StructureItem({
    required this.title,
    required this.value,
    this.isUppercaseTitle = false,
  });

  final String title;
  final String value;
  final bool isUppercaseTitle;
}

class _StatusPillStyle {
  const _StatusPillStyle({
    required this.backgroundColor,
    required this.textColor,
  });

  final Color backgroundColor;
  final Color textColor;
}

_StatusPillStyle _resolveStatusStyle(String status) {
  final String normalized = status.trim().toLowerCase();
  if (normalized == 'draft') {
    return const _StatusPillStyle(
      backgroundColor: Color(0xFFF3F4F6),
      textColor: Color(0xFF6B7280),
    );
  }

  if (normalized == 'inactive') {
    return const _StatusPillStyle(
      backgroundColor: Color(0xFFFEF2F2),
      textColor: Color(0xFFDC2626),
    );
  }

  return _StatusPillStyle(
    backgroundColor: AppColors.uiSuccessBg,
    textColor: AppColors.uiSuccessText,
  );
}

String _formatNumericValue(num? value) {
  if (value == null) {
    return '';
  }

  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }

  return value.toString();
}
