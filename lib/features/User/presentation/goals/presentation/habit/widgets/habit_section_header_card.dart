import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/models/habit_model.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/habit_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class HabitSectionHeaderCard extends StatelessWidget {
  const HabitSectionHeaderCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.bed_outlined,
    this.status,
    this.onTapAction,
    this.actionLabel,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final HabitStatusType? status;
  final VoidCallback? onTapAction;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final bool showAction = onTapAction != null && actionLabel != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD9E6F6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120B1021),
            blurRadius: 18,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[
                      const Color(0xFFE8F0FF),
                      const Color(0xFFE8F8F7).withValues(alpha: 0.95),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFCFE0FA)),
                ),
                child: Icon(
                  icon,
                  size: 21,
                  color: const Color(0xFF1D5CE8),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: appBoldStyle(
                        fontSize: 17.5,
                        lineHeight: 23,
                        color: const Color(0xFF102A43),
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        style: appRegularStyle(
                          fontSize: 12,
                          lineHeight: 17,
                          color: const Color(0xFF66758A),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (status != null) HabitStatusChip(status: status!),
            ],
          ),
          if (showAction) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: CustomAppButton(
                suffixIcon: null,
                radious: 12,
                prefixIcon: LucideIcons.lineChart,
                fontSize: 14,
                text: actionLabel!,
                onPressed: onTapAction!,
                fillColor: const Color(0xFF3A6ECF),
                textColor: Colors.white,
                showShadow: false,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
