import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/presentation/support/models/support_professional.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CoachConnectedHabitCard extends StatelessWidget {
  const CoachConnectedHabitCard({
    super.key,
    required this.plan,
    this.onViewProgress,
    this.onLogHabit,
  });

  final SupportHabitPlan plan;
  final VoidCallback? onViewProgress;
  final VoidCallback? onLogHabit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD7E2EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFD5E2F7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  LucideIcons.apple,
                  color: AppColors.subscriptionTitle,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NUTRITION',
                      style: appMediumStyle(
                        fontSize: 12,
                        lineHeight: 14,
                        color: const Color(0xFF4E5E68),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      plan.title,
                      style: appSemiBoldStyle(
                        fontSize: 16,
                        lineHeight: 20,
                        color: AppColors.uiTitle,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCE8FF),
                  border: Border.all(color: const Color(0xFFAFCBFF)),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.dot,
                      size: 13,
                      color: AppColors.subscriptionTitle,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      'IN PROGRESS',
                      style: appMediumStyle(
                        fontSize: 11,
                        lineHeight: 12,
                        color: AppColors.subscriptionTitle,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  LucideIcons.target,
                  size: 18,
                  color: Color(0xFF8EA5AF),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Target',
                  style: appMediumStyle(
                    fontSize: 12,
                    lineHeight: 15,
                    color: const Color(0xFF4E5E68),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: Text(
              plan.target,
              style: appRegularStyle(
                fontSize: 14,
                lineHeight: 20,
                color: const Color(0xFF374957),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  LucideIcons.clock3,
                  size: 18,
                  color: Color(0xFF8EA5AF),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'TIMEFRAME',
                  style: appMediumStyle(
                    fontSize: 12,
                    lineHeight: 15,
                    color: const Color(0xFF4E5E68),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: Text(
              plan.timeframe,
              style: appRegularStyle(
                fontSize: 14,
                lineHeight: 18,
                color: const Color(0xFF374957),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.lightbulb_outline,
                size: 20,
                color: Color(0xFFFF7E1D),
              ),
              const SizedBox(width: 6),
              Text(
                "TRAINER'S NOTE",
                style: appSemiBoldStyle(
                  fontSize: 15 / 1.2,
                  lineHeight: 16,
                  color: AppColors.uiTitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F0E6).withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.warning),
            ),
            child: Text(
              plan.trainerNote,
              style: appRegularStyle(
                fontSize: 13,
                lineHeight: 18,
                color: const Color(0xFF4D5B67),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFE2F6F1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF1AA8AA)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  LucideIcons.badgeCheck,
                  size: 12,
                  color: Color(0xFF1A8F96),
                ),
                const SizedBox(width: 4),
                Text(
                  'COACH-APPROVED',
                  style: appMediumStyle(
                    fontSize: 11,
                    lineHeight: 13,
                    color: const Color(0xFF1A8F96),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                'CURRENT PROGRESS',
                style: appMediumStyle(
                  fontSize: 12,
                  lineHeight: 15,
                  color: AppColors.uiTitle,
                ),
              ),
              const Spacer(),
              Text(
                plan.progressLabel,
                style: appMediumStyle(
                  fontSize: 13,
                  lineHeight: 15,
                  color: const Color(0xFF4E5E68),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: plan.progressValue,
              minHeight: 5,
              backgroundColor: const Color(0xFFBFDCDD),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF16A3A8),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            plan.loggedDaysText,
            style: appRegularStyle(
              fontSize: 15 / 1.2,
              lineHeight: 16,
              color: const Color(0xFF4E5E68),
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: onViewProgress,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF18A8AA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'View Habit Progress',
                    style: appMediumStyle(
                      fontSize: 16 / 1.2,
                      lineHeight: 16,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    LucideIcons.arrowRight,
                    size: 14,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: onLogHabit,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFD4DEE7)),
              ),
              child: Text(
                "Log Today's Habit",
                textAlign: TextAlign.center,
                style: appMediumStyle(
                  fontSize: 16 / 1.2,
                  lineHeight: 16,
                  color: AppColors.uiTitle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
