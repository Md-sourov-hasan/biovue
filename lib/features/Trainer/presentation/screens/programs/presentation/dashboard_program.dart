import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/presentation/createProgram/step1.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/presentation/program_edit.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/controllers/programs_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_filter_row.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_section_header.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_stat_card.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_table.dart';

import 'program_details.dart';

class DashboardProgram extends StatelessWidget {
  const DashboardProgram({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProgramsController>();

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      appBar: const GlobalAppBar(
        showUserActions: true,
        hasNotification: true,
        notificationDestination: AppBarNotificationDestination.trainer,
      ),
      drawer: const GlobalAppDrawer(),
      body: RefreshIndicator(
        color: AppColors.primarybutton,
        backgroundColor: Colors.white,
        strokeWidth: 2.5,
        onRefresh: () async => controller.fetchPrograms(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16.sp, 16.sp, 16.sp, 32.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Title ──────────────────────────────────────────────────
              const ProgramSectionHeader(
                title: 'Programs',
                subtitle:
                    'Create, manage, and assign coaching programs to your clients',
              ),
              SizedBox(height: 14.sp),

              // ── Create Program button (full width) ─────────────────────
              SizedBox(
                width: double.infinity,
                child: GestureDetector(
                  onTap: () => Get.to(() => const ProgramStep1()),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 16.sp, vertical: 13.sp),
                    decoration: BoxDecoration(
                      color: AppColors.primarybutton,
                      borderRadius: BorderRadius.circular(12.sp),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primarybutton.withValues(alpha: 0.28),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(LucideIcons.plus,
                            color: Colors.white, size: 16.sp),
                        SizedBox(width: 8.sp),
                        Text(
                          'Create Program',
                          style: getTextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            lineHeight: 20,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20.sp),

              // ── Stat cards ─────────────────────────────────────────────
              Obx(() {
                if (controller.isLoadingPrograms.value &&
                    controller.programs.isEmpty) {
                  return const _StatsShimmer();
                }
                return _StatsRow(controller: controller);
              }),

              SizedBox(height: 20.sp),

              // ── Filter row ─────────────────────────────────────────────
              ProgramFilterRow(controller: controller),
              SizedBox(height: 14.sp),

              // ── Program table ──────────────────────────────────────────
              Obx(() {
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
                      Get.to(() => ProgramDetails(program: program)),
                  onEditTap: (program) =>
                      Get.to(() => ProgramEdit(program: program)),
                  onDeleteTap: (program) =>
                      _showDeleteProgramDialog(context, controller, program),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Stats row: two equal-height cards side by side ────────────────────────────

class _StatsRow extends StatelessWidget {
  final ProgramsController controller;
  const _StatsRow({required this.controller});

  @override
  Widget build(BuildContext context) {
    final int total = controller.programs.length;
    final latestProgram = controller.programs.isNotEmpty
        ? controller.programs
            .reduce((a, b) => a.updatedAt.isAfter(b.updatedAt) ? a : b)
        : null;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ProgramStatCard(
              item: ProgramStat(
                title: 'Total Programs',
                subtitle: 'Currently created programs',
                value: total,
                icon: LucideIcons.activitySquare,
              ),
            ),
          ),
          SizedBox(width: 12.sp),
          Expanded(
            child: LatestProgramStatCard(
              latestProgram: latestProgram,
              icon: LucideIcons.clock,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsShimmer extends StatelessWidget {
  const _StatsShimmer();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _ShimmerCard(height: 130)),
        SizedBox(width: 12.sp),
        Expanded(child: _ShimmerCard(height: 130)),
      ],
    );
  }
}

// ─── Delete dialog ─────────────────────────────────────────────────────────────

Future<void> _showDeleteProgramDialog(
  BuildContext context,
  ProgramsController controller,
  ProgramModel program,
) async {
  final bool? shouldDelete = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Program'),
        content: Text('Are you sure you want to delete "${program.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );

  if (shouldDelete != true) return;
  await controller.deleteProgram(program);
}

// ─── Shimmer helpers ───────────────────────────────────────────────────────────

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
          _ShimmerRow(height: 18),
          SizedBox(height: 12.sp),
          _ShimmerRow(height: 44),
          SizedBox(height: 12.sp),
          _ShimmerRow(height: 44),
          SizedBox(height: 12.sp),
          _ShimmerRow(height: 44),
        ],
      ),
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  final double height;
  const _ShimmerCard({required this.height});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        height: height.sp,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.sp),
          border: Border.all(color: AppColors.uiBorder),
        ),
      ),
    );
  }
}

class _ShimmerRow extends StatelessWidget {
  final double height;
  const _ShimmerRow({required this.height});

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

// ─── Error / empty states ──────────────────────────────────────────────────────

class _ProgramsError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ProgramsError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 28.sp, horizontal: 16.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
        children: [
          Icon(LucideIcons.circleAlert,
              size: 32.sp, color: AppColors.uiSubtitle),
          SizedBox(height: 10.sp),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.uiBody,
            ),
          ),
          SizedBox(height: 10.sp),
          GestureDetector(
            onTap: onRetry,
            child: Container(
              padding:
                  EdgeInsets.symmetric(horizontal: 20.sp, vertical: 8.sp),
              decoration: BoxDecoration(
                color: AppColors.primarybutton,
                borderRadius: BorderRadius.circular(8.sp),
              ),
              child: Text(
                'Retry',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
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
      padding: EdgeInsets.symmetric(vertical: 36.sp, horizontal: 16.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
        children: [
          Icon(LucideIcons.clipboardList,
              size: 36.sp, color: AppColors.uiSubtitle),
          SizedBox(height: 10.sp),
          Text(
            'No programs found',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.uiTitle,
            ),
          ),
          SizedBox(height: 4.sp),
          Text(
            'Create your first program to get started',
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w400,
              color: AppColors.uiSubtitle,
            ),
          ),
        ],
      ),
    );
  }
}
