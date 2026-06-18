import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/presentation/settings/models/user_settings_models.dart';
import 'package:flutter/material.dart';

class SettingsSubscriptionPlanTile extends StatelessWidget {
  const SettingsSubscriptionPlanTile({
    super.key,
    required this.plan,
    required this.onTap,
  });

  final SubscriptionPlan plan;
  final VoidCallback onTap;

  _PlanVisuals _visualsForPlan() {
    final String normalizedName = plan.name.trim().toLowerCase();

    if (normalizedName.contains('premium')) {
      return const _PlanVisuals(
        icon: Icons.workspace_premium_rounded,
        accent: Color(0xFFF59E0B),
        surface: Color(0xFFFFF7E8),
        iconSurface: Color(0xFFFFE6B0),
        badgeLabel: 'Premium',
      );
    }

    if (normalizedName.contains('plus')) {
      return const _PlanVisuals(
        icon: Icons.auto_awesome_rounded,
        accent: Color(0xFF14B8A6),
        surface: Color(0xFFEFFCF9),
        iconSurface: Color(0xFFCFF7F0),
        badgeLabel: 'Plus',
      );
    }

    return const _PlanVisuals(
      icon: Icons.lock_open_rounded,
      accent: Color(0xFF2F6BFF),
      surface: Color(0xFFF4F8FF),
      iconSurface: Color(0xFFDCE8FF),
      badgeLabel: 'Free',
    );
  }

  @override
  Widget build(BuildContext context) {
    final _PlanVisuals visuals = _visualsForPlan();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        decoration: BoxDecoration(
          color: plan.isSelected ? visuals.surface : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: plan.isSelected ? visuals.accent : const Color(0xFFBED2FF),
            width: plan.isSelected ? 1.4 : 1,
          ),
          boxShadow: plan.isSelected
              ? const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x120F172A),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ]
              : const <BoxShadow>[],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color:
                        plan.isSelected ? visuals.accent : visuals.iconSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    visuals.icon,
                    color: plan.isSelected ? Colors.white : visuals.accent,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: plan.isSelected
                              ? visuals.accent.withValues(alpha: 0.12)
                              : visuals.surface,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          visuals.badgeLabel,
                          style: appMediumStyle(
                            fontSize: 11,
                            lineHeight: 12,
                            color: visuals.accent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        plan.name,
                        style: appSemiBoldStyle(
                          fontSize: 16,
                          lineHeight: 20,
                          color: AppColors.uiTitle,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        plan.subtitle,
                        style: appRegularStyle(
                          fontSize: 13,
                          lineHeight: 17,
                          color: plan.isSelected
                              ? visuals.accent
                              : AppColors.uiMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      plan.price,
                      style: appBoldStyle(
                        fontSize: 17,
                        lineHeight: 20,
                        color: AppColors.uiTitle,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      plan.period,
                      style: appRegularStyle(
                        fontSize: 12,
                        lineHeight: 14,
                        color: AppColors.uiMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: plan.isSelected
                    ? Colors.white.withValues(alpha: 0.8)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 15,
                    color: plan.isSelected
                        ? visuals.accent
                        : const Color(0xFF6F7D8F),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      plan.trailingNote,
                      style: appRegularStyle(
                        fontSize: 12,
                        lineHeight: 16,
                        color: plan.isSelected
                            ? visuals.accent
                            : const Color(0xFF6F7D8F),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (plan.isSelected && plan.benefits.isNotEmpty) ...[
              const SizedBox(height: 10),
              ...plan.benefits.map(
                (String item) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: visuals.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item,
                          style: appRegularStyle(
                            fontSize: 13,
                            lineHeight: 16,
                            color: const Color(0xFF3B4A5C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PlanVisuals {
  const _PlanVisuals({
    required this.icon,
    required this.accent,
    required this.surface,
    required this.iconSurface,
    required this.badgeLabel,
  });

  final IconData icon;
  final Color accent;
  final Color surface;
  final Color iconSurface;
  final String badgeLabel;
}
