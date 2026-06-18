import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/presentation/createProgram/step1.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/presentation/program_edit.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/controllers/programs_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_details_dialog.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_filter_row.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_section_header.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_stat_card.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_table.dart';

class DashboardProgram extends StatelessWidget {
  const DashboardProgram({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProgramsController>();

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      appBar: const GlobalAppBar(
        // showMenuIcon: true,
        showUserActions: true,
        hasNotification: true,
        notificationDestination: AppBarNotificationDestination.trainer,
      ),
      drawer: const GlobalAppDrawer(),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.sp, 12.sp, 16.sp, 24.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ProgramSectionHeader(
              title: 'Programs',
              subtitle:
                  'Create, manage, and assign coaching programs to your clients',
            ),
            SizedBox(height: 16.sp),
            Obx(
              () => Column(
                children: controller.isLoadingPrograms.value &&
                        controller.stats.isEmpty
                    ? [
                        const _ShimmerCard(height: 72),
                        SizedBox(height: 10.sp),
                        const _ShimmerCard(height: 72),
                        SizedBox(height: 10.sp),
                        const _ShimmerCard(height: 72),
                      ]
                    : controller.stats
                        .map((item) => ProgramStatCard(item: item))
                        .toList(),
              ),
            ),
            SizedBox(height: 10.sp),
            ProgramFilterRow(controller: controller),
            SizedBox(height: 12.sp),
            Obx(
              () {
                if (controller.isLoadingPrograms.value &&
                    controller.programs.isEmpty) {
                  return const _ProgramsLoading();
                }

                if (controller.programsError.value.isNotEmpty &&
                    controller.programs.isEmpty) {
                  return _ProgramsError(
                    message: controller.programsError.value,
                    onRetry: controller.fetchPrograms,
                  );
                }

                if (controller.filteredPrograms.isEmpty) {
                  return const _ProgramsEmpty();
                }

                return ProgramTable(
                  programs: controller.filteredPrograms,
                  onViewTap: (program) =>
                      showProgramDetailsDialog(context, program),
                  onEditTap: (program) =>
                      Get.to(() => ProgramEdit(program: program)),
                  onDeleteTap: (program) =>
                      _showDeleteProgramDialog(context, controller, program),
                );
              },
            ),
            SizedBox(height: 18.sp),
            SizedBox(
              width: double.infinity,
              child: CustomAppButton(
                text: 'Create Program',
                onPressed: () => Get.to(() => const ProgramStep1()),
                prefixIcon: LucideIcons.plus,
                suffixIcon: null,
                fillColor: AppColors.primarybutton,
                textColor: Colors.white,
                fontSize: 15,
                radious: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _showDeleteProgramDialog(
  BuildContext context,
  ProgramsController controller,
  ProgramModel program,
) async {
  final bool? shouldDelete = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Delete Program'),
        content: Text(
          'Are you sure you want to delete "${program.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );

  if (shouldDelete != true) {
    return;
  }

  await controller.deleteProgram(program);
}

class _ProgramsLoading extends StatelessWidget {
  const _ProgramsLoading();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.sp, vertical: 14.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
        children: [
          const _ShimmerRow(height: 18),
          SizedBox(height: 12.sp),
          const _ShimmerRow(height: 44),
          SizedBox(height: 12.sp),
          const _ShimmerRow(height: 44),
          SizedBox(height: 12.sp),
          const _ShimmerRow(height: 44),
        ],
      ),
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height.sp,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: const _ShimmerBlock(),
    );
  }
}

class _ShimmerRow extends StatelessWidget {
  const _ShimmerRow({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        height: height.sp,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(10.sp),
        ),
      ),
    );
  }
}

class _ShimmerBlock extends StatelessWidget {
  const _ShimmerBlock();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Padding(
        padding: EdgeInsets.all(12.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _ShimmerLine(widthFactor: 0.6, height: 12),
            SizedBox(height: 8),
            _ShimmerLine(widthFactor: 0.85, height: 10),
            SizedBox(height: 8),
            _ShimmerLine(widthFactor: 0.5, height: 10),
          ],
        ),
      ),
    );
  }
}

class _ShimmerLine extends StatelessWidget {
  const _ShimmerLine({required this.widthFactor, required this.height});

  final double widthFactor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: constraints.maxWidth * widthFactor,
          height: height.sp,
          decoration: BoxDecoration(
            color: AppColors.shimmerBase,
            borderRadius: BorderRadius.circular(10.sp),
          ),
        );
      },
    );
  }
}

class _ProgramsError extends StatelessWidget {
  const _ProgramsError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.uiBody,
            ),
          ),
          SizedBox(height: 8.sp),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _ProgramsEmpty extends StatelessWidget {
  const _ProgramsEmpty();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 20.sp, horizontal: 14.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Text(
        'No program found',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w500,
          color: AppColors.uiSubtitle,
        ),
      ),
    );
  }
}
