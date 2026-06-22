import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/User/presentation/menubar/user_menubar.dart';
import 'package:biovue/features/User/presentation/programs/controllers/assigned_programs_controller.dart';
import 'package:biovue/features/User/presentation/programs/models/assigned_program_model.dart';
import 'package:biovue/features/User/widgets/user_plan_feature_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class AssignedProgramsScreen extends StatelessWidget {
  const AssignedProgramsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AssignedProgramsController());

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: GlobalAppBar(
        showMenuIcon: true,
        showUserActions: true,
        hasNotification: false,
      ),
      drawer: const UserMenuBar(selectedIndex: 3),
      body: SafeArea(
        child: UserPlanFeatureGate(
          feature: UserPlanFeature.assignedPrograms,
          child: RefreshIndicator(
            color: const Color(0xFF15A7A5),
            onRefresh: controller.fetchPrograms,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Text(
                  'Your Assigned Programs',
                  style: appBoldStyle(
                    fontSize: 22,
                    color: const Color(0xFF1F2D2E),
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'View the training programs assigned to you by your trainer.',
                  style: appRegularStyle(
                    fontSize: 13,
                    color: const Color(0xFF6B7A7B),
                  ),
                ),
                SizedBox(height: 18.h),
                Obx(() {
                  if (controller.isLoading.value && controller.programs.isEmpty) {
                    return SizedBox(
                      height: MediaQuery.sizeOf(context).height * 0.5,
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF15A7A5),
                        ),
                      ),
                    );
                  }

                  if (controller.programs.isEmpty) {
                    return SizedBox(
                      height: MediaQuery.sizeOf(context).height * 0.5,
                      child: Center(
                        child: Text(
                          'No programs assigned yet.',
                          style: appMediumStyle(
                            fontSize: 14,
                            color: const Color(0xFF6B7A7B),
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.programs.length,
                    separatorBuilder: (_, __) => SizedBox(height: 14.h),
                    itemBuilder: (context, index) {
                      final program = controller.programs[index];
                      return _buildProgramCard(context, program);
                    },
                  );
                }),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildProgramCard(BuildContext context, AssignedProgramModel program) {
    final String formattedDate =
        DateFormat('MMM dd, yyyy').format(program.assignedOn);
    final String durationLabel = program.duration > 12
        ? '${(program.duration / 7).round()} WEEKS'
        : '${program.duration} WEEKS';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE1E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10243E).withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1FF),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  'ACTIVE',
                  style: appSemiBoldStyle(
                    fontSize: 10.5,
                    color: const Color(0xFF2F71FF),
                  ),
                ),
              ),
              Row(
                children: [
                  Icon(
                    Iconsax.calendar_1,
                    size: 14.w,
                    color: const Color(0xFF8A95A9),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Assigned on: $formattedDate',
                    style: appRegularStyle(
                      fontSize: 11,
                      color: const Color(0xFF8A95A9),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 14.h),

          // Title
          Text(
            program.name,
            style: appBoldStyle(
              fontSize: 18,
              color: const Color(0xFF1E2A3A),
            ),
          ),
          SizedBox(height: 16.h),

          // Grid style properties (Goal and Intensity)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'GOAL',
                      style: appMediumStyle(
                        fontSize: 9.5,
                        color: const Color(0xFF8A95A9),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Container(
                          width: 28.w,
                          height: 28.w,
                          decoration: const BoxDecoration(
                            color: Color(0xFFEDF3FF),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Iconsax.task_square,
                            size: 14.w,
                            color: const Color(0xFF2F71FF),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            program.goal,
                            style: appSemiBoldStyle(
                              fontSize: 13,
                              color: const Color(0xFF1E2A3A),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'INTENSITY',
                      style: appMediumStyle(
                        fontSize: 9.5,
                        color: const Color(0xFF8A95A9),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Container(
                          width: 28.w,
                          height: 28.w,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFF7EB),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Iconsax.flash5,
                            size: 14.w,
                            color: const Color(0xFFFF9E2F),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            program.intensity,
                            style: appSemiBoldStyle(
                              fontSize: 13,
                              color: const Color(0xFF1E2A3A),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          // Divider
          const Divider(color: Color(0xFFF1F4F9), height: 1),
          SizedBox(height: 16.h),

          // Trainer & Duration Row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TRAINER (ASSIGNED BY)',
                      style: appMediumStyle(
                        fontSize: 9.5,
                        color: const Color(0xFF8A95A9),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Container(
                          width: 28.w,
                          height: 28.w,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE5F8F5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Iconsax.user,
                            size: 14.w,
                            color: const Color(0xFF10A6A6),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            program.trainerName,
                            style: appSemiBoldStyle(
                              fontSize: 13,
                              color: const Color(0xFF1E2A3A),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DURATION',
                      style: appMediumStyle(
                        fontSize: 9.5,
                        color: const Color(0xFF8A95A9),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      durationLabel,
                      style: appBoldStyle(
                        fontSize: 14,
                        color: const Color(0xFF2F71FF),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
