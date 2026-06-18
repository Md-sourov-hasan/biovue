import 'package:biovue/core/common/controllers/professional_plan_access_controller.dart';
import 'package:biovue/core/common/widgets/professional_plan_feature_gate.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:biovue/features/Trainer/presentation/screens/programs/controllers/programs_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/presentation/dashboard_program.dart';

class Programs extends StatefulWidget {
  const Programs({super.key});

  @override
  State<Programs> createState() => _ProgramsState();
}

class _ProgramsState extends State<Programs> {
  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<ProgramsController>()) {
      Get.put(ProgramsController(), permanent: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const ProfessionalPlanFeatureGate(
      feature: ProfessionalPlanFeature.trainerPrograms,
      child: DashboardProgram(),
    );
  }
}
