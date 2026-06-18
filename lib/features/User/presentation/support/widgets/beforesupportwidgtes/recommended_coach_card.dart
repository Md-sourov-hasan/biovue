import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/common/widgets/profile_placeholder_widgets.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/presentation/support/models/support_professional.dart';
import 'package:flutter/material.dart';

class RecommendedCoachCard extends StatelessWidget {
  const RecommendedCoachCard({
    super.key,
    required this.coach,
    required this.isVerified,
    required this.onViewProfile,
  });

  final SupportProfessional coach;
  final bool isVerified;
  final VoidCallback onViewProfile;

  @override
  Widget build(BuildContext context) {
    final badgeBackground = coach.isConnected
        ? const Color(0xFFD6E3E7)
        : coach.priorityIsHigh
            ? const Color(0xFFFFE2E2)
            : const Color(0xFFFFE8CE);
    final badgeTextColor = coach.isConnected
        ? const Color(0xFF5B6B73)
        : coach.priorityIsHigh
            ? const Color(0xFFE53935)
            : const Color(0xFFCE7A06);
    final buttonColor =
        coach.isConnected ? const Color(0xFF62737A) : const Color(0xFF18A8AA);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFBED2FF)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AppProfileImageFrame(
                    width: 54,
                    height: 54,
                    assetPath: coach.imageAsset,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  if (isVerified)
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: Container(
                        height: 22,
                        width: 22,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0EB2C8),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.verified_rounded,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            coach.role,
                            style: appBoldStyle(
                              fontSize: 11,
                              lineHeight: 14,
                              color: AppColors.subscriptionTitle,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBackground,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            coach.priorityLabel,
                            style: appMediumStyle(
                              fontSize: 11,
                              lineHeight: 12,
                              color: badgeTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      coach.name,
                      style: appSemiBoldStyle(
                        fontSize: 16,
                        lineHeight: 20,
                        color: AppColors.uiTitle,
                      ),
                    ),
                    if (isVerified) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDDF4FA),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.verified,
                              size: 14,
                              color: Color(0xFF03A9C9),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'VERIFIED',
                              style: appSemiBoldStyle(
                                fontSize: 11,
                                lineHeight: 12,
                                color: const Color(0xFF0199B8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      '"${coach.quote}"',
                      style: appRegularStyle(
                        fontSize: 12,
                        lineHeight: 18,
                        color: AppColors.uiMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: CustomAppButton(
              text: 'View Profile',
              onPressed: onViewProfile,
              fillColor: buttonColor,
              textColor: Colors.white,
              suffixIcon: Icons.arrow_forward,
              fontSize: 16 / 1.2,
              radious: 10,
              showShadow: false,
            ),
          ),
        ],
      ),
    );
  }
}
