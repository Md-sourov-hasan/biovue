import 'package:biovue/core/core.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/User/controllers/projection/projection_controller.dart';
import 'package:biovue/features/User/presentation/menubar/user_menubar.dart';
import 'package:biovue/features/User/presentation/projection/widgets/baseline_photo_picker.dart';
import 'package:biovue/features/User/widgets/user_plan_feature_gate.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class BeforeProjectionScreen extends StatelessWidget {
  const BeforeProjectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ProjectionController>()
        ? Get.find<ProjectionController>()
        : Get.put(ProjectionController());
    final UserPlanAccessController planAccess =
        UserPlanAccessController.ensureRegistered();

    return Scaffold(
      appBar: const GlobalAppBar(
        showMenuIcon: true,
        showUserActions: true,
        hasNotification: false,
      ),
      drawer: const UserMenuBar(selectedIndex: 1),
      backgroundColor: const Color(0xFFF4F6F9),
      body: SafeArea(
        child: UserPlanFeatureGate(
          feature: UserPlanFeature.projection,
          child: Obx(
            () => SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Future Projection',
                    style: appBoldStyle(
                      lineHeight: 26,
                      color: const Color(0xFF1F2C3E),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Explore how your current habits may shape your future health.',
                    style: appRegularStyle(
                      fontSize: 13,
                      lineHeight: 18,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const _InfoCard(
                    text:
                        'BioVue uses your lifestyle data and uploaded photos to create visual and data-based future projections under different scenarios. These insights help you explore long-term trends in vitality, body composition, and aging markers.',
                  ),
                  const SizedBox(height: 14),
                  BaselinePhotoPicker(
                    controller: controller,
                    verifiedImagePath: controller.baselineImagePath,
                  ),
                  const SizedBox(height: 14),
                  Obx(
                    () => Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: planAccess.showRedProjectionAlert
                              ? const Color(0xFFF5C6C6)
                              : const Color(0xFFD7DFE8),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${planAccess.projectionCreditLabel} • ${planAccess.expiryLabel}',
                            style: appMediumStyle(
                              fontSize: 12,
                              lineHeight: 17,
                              color: planAccess.showRedProjectionAlert
                                  ? const Color(0xFFD92D20)
                                  : const Color(0xFF4B5E74),
                            ),
                          ),
                          if (planAccess.showRedProjectionAlert) ...[
                            const SizedBox(height: 4),
                            Text(
                              planAccess.redProjectionAlertMessage,
                              style: appSemiBoldStyle(
                                fontSize: 12,
                                lineHeight: 16,
                                color: const Color(0xFFD92D20),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const _SectionHeader(
                    icon: LucideIcons.activity,
                    label: 'Choose a time horizon',
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(controller.durationList.length, (
                      index,
                    ) {
                      final duration = controller.durationList[index];
                      final selected =
                          controller.selectDuration.value == duration;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: index == controller.durationList.length - 1
                                ? 0
                                : 6,
                          ),
                          child: GestureDetector(
                            onTap: () =>
                                controller.selectDurationOption(duration),
                            child: _ChipOption(
                              label: duration,
                              selected: selected,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 14),
                  const _SectionHeader(
                    icon: LucideIcons.scanLine,
                    label: 'Select Resolution',
                  ),
                  const SizedBox(height: 8),
                  
                  Row(
                    children: List.generate(controller.resulationList.length, (
                      index,
                    ) {
                      final resolution = controller.resulationList[index];
                      final bool locked =
                          controller.isResolutionLocked(resolution);
                      final selected =
                          controller.selectResulation.value == resolution;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: index == controller.resulationList.length - 1
                                ? 0
                                : 6,
                          ),
                          child: GestureDetector(
                            onTap: locked
                                ? null
                                : () => controller.selectResolutionOption(
                                      resolution,
                                    ),
                            child: _ChipOption(
                              label: resolution,
                              selected: selected && !locked,
                              enabled: !locked,
                              trailingLabel: locked ? 'Pro User' : null,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 14),
                  // const _SectionHeader(
                  //   icon: LucideIcons.image,
                  //   label: 'Generated Image Types',
                  // ),
                  // const SizedBox(height: 8),
                  // const _ProjectionScenarioOverview(),
                  // const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () async {
                        if (controller.isProjecting.value) {
                          return;
                        }
                        if (!controller.hasSelectedBaselineImage) {
                          EasyLoading.showInfo(
                            'Please add a baseline photo first.',
                          );
                          return;
                        }

                        final UserPlanAccessController planAccess =
                            UserPlanAccessController.ensureRegistered();
                        final bool allowed = await planAccess.ensureAccess(
                          UserPlanFeature.projection,
                        );
                        if (!allowed) {
                          return;
                        }

                        Get.toNamed(AppRoute.getAfterProjection());
                        await controller.generateProjection();
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFF15A7A5),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (controller.isProjecting.value)
                            const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                          if (controller.isProjecting.value)
                            const SizedBox(width: 8),
                          Text(
                            controller.isProjecting.value
                                ? 'Generating...'
                                : 'Generate Projection ->',
                            style: appSemiBoldStyle(
                              fontSize: 15,
                              lineHeight: 18,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.subscriptionCheckIcon.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Icon(icon, color: const Color(0xFF2E6BFF), size: 14),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: appSemiBoldStyle(
            fontSize: 15,
            lineHeight: 18,
            color: const Color(0xFF1E2A3A),
          ),
        ),
      ],
    );
  }
}

class _ChipOption extends StatelessWidget {
  const _ChipOption({
    required this.label,
    required this.selected,
    this.enabled = true,
    this.trailingLabel,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final String? trailingLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: !enabled
            ? const Color(0xFFF6F7F9)
            : selected
                ? const Color(0xFFE6EEFF)
                : const Color(0xFFF0F3F8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: !enabled
              ? const Color(0xFFE1E6EE)
              : selected
                  ? const Color(0xFF5B87F9)
                  : const Color(0xFFD6DDE8),
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: appMediumStyle(
                fontSize: 12,
                lineHeight: 15,
                color: !enabled
                    ? const Color(0xFF9AA6B5)
                    : const Color(0xFF3F4E64),
              ),
            ),
            if ((trailingLabel ?? '').isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                trailingLabel!,
                style: appSemiBoldStyle(
                  fontSize: 9.5,
                  lineHeight: 11,
                  color: const Color(0xFF9AA6B5),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF3F8),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD7DFE8)),
      ),
      child: Text(
        text,
        style: appRegularStyle(
          fontSize: 11,
          lineHeight: 17,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
