import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/presentation/menubar/user_menubar.dart';
import 'package:biovue/features/User/presentation/support/models/support_professional.dart';
import 'package:biovue/features/User/presentation/support/presentation/beforeSupport/support_profile.dart';
import 'package:biovue/features/User/presentation/support/widgets/aftersupportwidgets/coach_connected_habit_card.dart';
import 'package:biovue/features/User/presentation/support/widgets/aftersupportwidgets/coach_guidance_note_card.dart';
import 'package:biovue/features/User/presentation/support/widgets/beforesupportwidgtes/recommended_coach_card.dart';
import 'package:biovue/features/User/presentation/support/widgets/beforesupportwidgtes/support_section_title.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UserAfterSupportHubScreen extends StatelessWidget {
  const UserAfterSupportHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: const GlobalAppBar(
        showMenuIcon: true,
        showUserActions: true,
        hasNotification: false,
      ),
      drawer: const UserMenuBar(selectedIndex: 5),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Support',
                style: appBoldStyle(
                  fontSize: 34 / 2,
                  lineHeight: 24,
                  color: AppColors.uiTitle,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Get personalized help based on your health data',
                style: appRegularStyle(
                  fontSize: 13,
                  lineHeight: 18,
                  color: AppColors.uiMuted,
                ),
              ),
              const SizedBox(height: 14),
              const SupportSectionTitle(
                title: 'Recommended for you',
                subtitle:
                    'Based on your health data and projections, these professionals can help you most right now.',
                icon: Icons.star,
              ),
              const SizedBox(height: 8),
              ...SupportData.afterTrainerRecommended.map(
                (coach) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: RecommendedCoachCard(
                    coach: coach,
                    isVerified: false,
                    onViewProfile: () {
                      Get.to(() => SupportProfileScreen(coach: coach));
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              CoachConnectedHabitCard(
                plan: SupportData.connectedHabitPlan,
                onViewProgress: () {},
                onLogHabit: () {},
              ),
              const SizedBox(height: 12),
              const CoachGuidanceNoteCard(),
            ],
          ),
        ),
      ),
    );
  }
}
