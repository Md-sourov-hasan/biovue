import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/controllers/program_details_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_set_details_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_sets_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/programs_widgets/program_details_sections.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

class ProgramDetails extends StatefulWidget {
  const ProgramDetails({
    super.key,
    required this.program,
  });

  final ProgramModel program;

  @override
  State<ProgramDetails> createState() => _ProgramDetailsState();
}

class _ProgramDetailsState extends State<ProgramDetails> {
  late final ProgramDetailsController controller;
  late final String controllerTag;

  @override
  void initState() {
    super.initState();
    controllerTag =
        'program-details-${widget.program.id > 0 ? widget.program.id : 1}-${identityHashCode(this)}';
    controller = Get.put(
      ProgramDetailsController(
        programSetId: widget.program.id,
        initialProgram: widget.program,
      ),
      tag: controllerTag,
    );
  }

  @override
  void dispose() {
    if (Get.isRegistered<ProgramDetailsController>(tag: controllerTag)) {
      Get.delete<ProgramDetailsController>(tag: controllerTag);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      appBar: const GlobalAppBar(
        showMenuIcon: true,
        showUserActions: true,
        hasNotification: true,
        notificationDestination: AppBarNotificationDestination.trainer,
      ),
      drawer: const GlobalAppDrawer(),
      body: Obx(
        () {
          if (controller.isLoading.value && !controller.hasLoadedProgram) {
            return const Center(
              child: CircularProgressIndicator.adaptive(),
            );
          }

          if (controller.loadError.value.isNotEmpty &&
              !controller.hasLoadedProgram) {
            return _ProgramDetailsStateCard(
              message: controller.loadError.value,
              actionLabel: 'Retry',
              onTap: controller.fetchProgramDetails,
            );
          }

          final ProgramSetDetailsModel? details =
              controller.programDetails.value;
          if (details == null) {
            return _ProgramDetailsStateCard(
              message: 'Program details not found.',
              actionLabel: 'Reload',
              onTap: controller.fetchProgramDetails,
            );
          }

          return RefreshIndicator(
            onRefresh: controller.fetchProgramDetails,
            color: AppColors.primarybutton,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(16.sp, 12.sp, 16.sp, 24.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (controller.loadError.value.isNotEmpty) ...[
                    _ProgramDetailsInlineBanner(
                      message: controller.loadError.value,
                      onRetry: controller.fetchProgramDetails,
                    ),
                    SizedBox(height: 12.sp),
                  ],
                  ProgramOverviewCard(
                    details: details,
                    onEdit: controller.openProgramEdit,
                  ),
                  if (details.focusItems.isNotEmpty) ...[
                    SizedBox(height: 12.sp),
                    FocusAreaCard(
                      title: 'Focus Area',
                      items: details.focusItems,
                    ),
                  ],
                  if (details.hasProgramStructure) ...[
                    SizedBox(height: 12.sp),
                    ProgramStructureCard(details: details),
                  ],
                  if (details.hasNutritionTargets) ...[
                    SizedBox(height: 16.sp),
                    WellnessTargetsSection(details: details),
                  ],
                  if (details.supplementItems.isNotEmpty) ...[
                    SizedBox(height: 16.sp),
                    SupplementRecommendationsSection(
                      items: details.supplementItems,
                    ),
                  ],
                  if (details.customMetrics.isNotEmpty) ...[
                    SizedBox(height: 16.sp),
                    CustomMetricsSection(metrics: details.customMetrics),
                  ],
                  if (details.assignedClients.isNotEmpty) ...[
                    SizedBox(height: 16.sp),
                    AssignedClientsSection(
                      clients: details.assignedClients,
                      note: details.assignedClientNote,
                    ),
                  ],
                  SizedBox(height: 16.sp),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProgramDetailsStateCard extends StatelessWidget {
  const _ProgramDetailsStateCard({
    required this.message,
    this.actionLabel,
    this.onTap,
  });

  final String message;
  final String? actionLabel;
  final Future<void> Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(18.sp),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.sp),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.sp),
            border: Border.all(color: AppColors.uiBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message,
                textAlign: TextAlign.center,
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  lineHeight: 18,
                  color: AppColors.uiBody,
                ),
              ),
              if (actionLabel != null && onTap != null) ...[
                SizedBox(height: 12.sp),
                ElevatedButton(
                  onPressed: () {
                    onTap!.call();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primarybutton,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.sp),
                    ),
                  ),
                  child: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgramDetailsInlineBanner extends StatelessWidget {
  const _ProgramDetailsInlineBanner({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: getTextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                lineHeight: 16,
                color: AppColors.uiBody,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
