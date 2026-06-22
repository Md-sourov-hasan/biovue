import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UserPlanFeatureGate extends StatelessWidget {
  const UserPlanFeatureGate({
    super.key,
    required this.feature,
    required this.child,
    this.icon = Icons.workspace_premium_rounded,
  });

  final UserPlanFeature feature;
  final Widget child;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final UserPlanAccessController controller =
        UserPlanAccessController.ensureRegistered();
    controller.refreshIfNeeded();

    return Obx(() {
      if (controller.isLoading.value && !controller.hasResolvedSnapshot.value) {
        return const Center(
          child: CircularProgressIndicator(color: Color(0xFF15A7A5)),
        );
      }

      if (!controller.isFeatureLocked(feature)) {
        return child;
      }

      final String firstLabel;
      final String secondLabel;
      final String? alertMessage;
      final bool isRedAlert;

      final bool isProjectionRelated = feature == UserPlanFeature.projection ||
          feature == UserPlanFeature.projectionGallery ||
          feature == UserPlanFeature.insights;

      if (isProjectionRelated) {
        firstLabel = controller.projectionCreditLabel;
        secondLabel = controller.expiryLabel;
        alertMessage = controller.showRedProjectionAlert
            ? controller.redProjectionAlertMessage
            : null;
        isRedAlert = controller.showRedProjectionAlert;
      } else {
        if (!controller.hasPlan) {
          firstLabel = 'Upgrade to unlock premium features';
          secondLabel = 'Plan required for ${feature.title.toLowerCase()}';
          alertMessage = 'Buy a plan to unlock ${feature.title.toLowerCase()}';
          isRedAlert = true;
        } else if (controller.isPlanExpired.value) {
          firstLabel = 'Upgrade to unlock premium features';
          secondLabel = 'Plan expired';
          alertMessage = 'Plan expired. Buy or renew a plan';
          isRedAlert = true;
        } else {
          firstLabel = 'Upgrade to unlock premium features';
          secondLabel = controller.expiryLabel;
          alertMessage = controller.isPlanExpired.value
              ? 'Plan expired. Buy or renew a plan'
              : null;
          isRedAlert = controller.isPlanExpired.value ||
              controller.isExpiryInWarningWindow;
        }
      }

      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 20),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 460),
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFBED2FF)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x110B1021),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7F7F6),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    color: const Color(0xFF15A7A5),
                    size: 30,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Upgrade to unlock ${feature.title}',
                  textAlign: TextAlign.center,
                  style: appSemiBoldStyle(
                    fontSize: 26 / 1.2,
                    lineHeight: 26,
                    color: AppColors.uiTitle,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  controller.lockMessage(feature),
                  textAlign: TextAlign.center,
                  style: appRegularStyle(
                    fontSize: 14,
                    lineHeight: 20,
                    color: AppColors.uiSubtitle,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$firstLabel • $secondLabel',
                  textAlign: TextAlign.center,
                  style: appMediumStyle(
                    fontSize: 12,
                    lineHeight: 18,
                    color: isRedAlert
                        ? const Color(0xFFD92D20)
                        : const Color(0xFF5A6779),
                  ),
                ),
                if (alertMessage != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    alertMessage,
                    textAlign: TextAlign.center,
                    style: appSemiBoldStyle(
                      fontSize: 12,
                      lineHeight: 16,
                      color: const Color(0xFFD92D20),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Get.toNamed(AppRoute.getuserSubscriptionBilling());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF15A7A5),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Upgrade Plan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
