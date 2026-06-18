import 'package:biovue/core/common/controllers/professional_plan_access_controller.dart';
import 'package:biovue/core/common/widgets/professional_plan_feature_gate.dart';
import 'package:flutter/material.dart';

import 'package:biovue/features/Trainer/presentation/screens/message/presentation/screens/conversation_list.dart';

class Massges extends StatelessWidget {
  const Massges({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfessionalPlanFeatureGate(
      feature: ProfessionalPlanFeature.trainerMessages,
      child: ConversationListScreen(),
    );
  }
}
