import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/controllers/professional_plan_access_controller.dart';
import 'package:biovue/core/common/widgets/professional_plan_feature_gate.dart';
import 'package:biovue/features/supplier_match_suggestion/controller/supplier_match_suggestion_controller.dart';
import 'package:biovue/features/supplier_match_suggestion/model/supplier_match_suggestion_model.dart';
import 'package:biovue/features/supplier_match_suggestion/widgets/supplier_match_suggestion_header.dart';
import 'package:biovue/features/supplier_match_suggestion/widgets/supplier_match_suggestion_product_card.dart';
import 'package:biovue/features/supplier_match_suggestion/widgets/supplier_match_suggestion_section_header.dart';
import 'package:biovue/features/supplier_match_suggestion/widgets/supplier_match_suggestion_styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SupplierMatchSuggestionScreen extends StatelessWidget {
  const SupplierMatchSuggestionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SupplierMatchSuggestionController controller =
        Get.isRegistered<SupplierMatchSuggestionController>()
            ? Get.find<SupplierMatchSuggestionController>()
            : Get.put(SupplierMatchSuggestionController());

    controller.syncFromArguments();

    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, void result) {
        if (didPop) {
          return;
        }
        controller.onClose();
      },
      child: Scaffold(
        backgroundColor: SupplierMatchSuggestionStyles.background,
        body: ProfessionalPlanFeatureGate(
          feature: ProfessionalPlanFeature.supplierClients,
          child: Obx(
            () => Column(
              children: [
                SupplierMatchSuggestionHeader(
                  client: controller.client.value,
                  onClose: controller.onClose,
                ),
                Expanded(
                  child: Container(
                    color: SupplierMatchSuggestionStyles.surface,
                    child: Builder(
                      builder: (BuildContext context) {
                        if (controller.isLoading.value &&
                            controller.result.value == null) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: SupplierMatchSuggestionStyles.teal,
                            ),
                          );
                        }

                        if (controller.loadError.value.isNotEmpty &&
                            controller.result.value == null) {
                          return _StateCard(
                            message: controller.loadError.value,
                            actionLabel: 'Retry',
                            onTap: controller.fetchSuggestions,
                          );
                        }

                        final SupplierMatchSuggestionResponseModel? result =
                            controller.result.value;
                        final List<SupplierMatchSuggestionItemModel> items =
                            result?.matchedProducts ??
                                controller.suggestions.toList(growable: false);

                        return ListView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
                          children: [
                            if (result != null) ...[
                              // _OverviewCard(
                              //   userId: result.userId.isNotEmpty
                              //       ? result.userId
                              //       : controller.client.value.userId,
                              //   supplierId: result.supplierId.isNotEmpty
                              //       ? result.supplierId
                              //       : controller.client.value.supplierId,
                              //   supplierName: result.supplierName,
                              //   recommendationSummary:
                              //       result.recommendationSummary,
                              //   matchQuality: result.matchQuality,
                              //   totalProductsAnalysed:
                              //       result.totalProductsAnalysed,
                              //   profileCompleteness: result.profileCompleteness,
                              //   goal: controller.client.value.goal,
                              //   status: controller.client.value.status,
                              // ),
                              if (result.completenessWarning.trim().isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 14),
                                  child: _WarningCard(
                                    message: result.completenessWarning,
                                  ),
                                ),
                              const SizedBox(height: 22),
                            ],
                            const SupplierMatchSuggestionSectionHeader(),
                            const SizedBox(height: 18),
                            if (items.isEmpty)
                              _StateCard(
                                message:
                                    'No matched products were found for this client yet.',
                              )
                            else
                              ...items.map(
                                (SupplierMatchSuggestionItemModel item) =>
                                    Padding(
                                  padding: const EdgeInsets.only(bottom: 18),
                                  child: SupplierMatchSuggestionProductCard(
                                    item: item,
                                    onOpenProduct: () =>
                                        controller.onOpenProduct(item),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                Container(
                  color: SupplierMatchSuggestionStyles.surface,
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 22),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton(
                        onPressed: controller.onClose,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: SupplierMatchSuggestionStyles.footerBorder,
                            width: 1.4,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: Text(
                          'Close',
                          style: appMediumStyle(
                            fontSize: 16,
                            lineHeight: 18,
                            color: SupplierMatchSuggestionStyles.title,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// class _OverviewCard extends StatelessWidget {
//   const _OverviewCard({
//     required this.userId,
//     required this.supplierId,
//     required this.supplierName,
//     required this.recommendationSummary,
//     required this.matchQuality,
//     required this.totalProductsAnalysed,
//     required this.profileCompleteness,
//     required this.goal,
//     required this.status,
//   });

//   final String userId;
//   final String supplierId;
//   final String supplierName;
//   final String recommendationSummary;
//   final String matchQuality;
//   final int totalProductsAnalysed;
//   final int profileCompleteness;
//   final String goal;
//   final String status;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: SupplierMatchSuggestionStyles.cardBorder),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Wrap(
//             spacing: 8,
//             runSpacing: 8,
//             children: [
//               if (supplierName.trim().isNotEmpty)
//                 _MetricChip(label: supplierName.trim()),
//               if (matchQuality.trim().isNotEmpty)
//                 _MetricChip(label: matchQuality.trim()),
//               if (goal.trim().isNotEmpty) _MetricChip(label: goal.trim()),
//               if (status.trim().isNotEmpty) _MetricChip(label: status.trim()),
//             ],
//           ),
//           const SizedBox(height: 14),
//           Text(
//             recommendationSummary.trim().isNotEmpty
//                 ? recommendationSummary.trim()
//                 : 'AI analyzed this client profile against your available product catalog.',
//             style: appRegularStyle(
//               fontSize: 14,
//               lineHeight: 19,
//               color: SupplierMatchSuggestionStyles.subtitle,
//             ),
//           ),
//           const SizedBox(height: 16),
//           Wrap(
//             spacing: 14,
//             runSpacing: 12,
//             children: [
//               if (userId.trim().isNotEmpty)
//                 _MetricItem(
//                   label: 'User ID',
//                   value: userId.trim(),
//                 ),
//               if (supplierId.trim().isNotEmpty)
//                 _MetricItem(
//                   label: 'Supplier ID',
//                   value: supplierId.trim(),
//                 ),
//               _MetricItem(
//                 label: 'Products Analysed',
//                 value: totalProductsAnalysed.toString(),
//               ),
//               _MetricItem(
//                 label: 'Profile Completeness',
//                 value: '$profileCompleteness%',
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

class _WarningCard extends StatelessWidget {
  const _WarningCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SupplierMatchSuggestionStyles.warningLight,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: SupplierMatchSuggestionStyles.warning,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: appRegularStyle(
                fontSize: 13,
                lineHeight: 18,
                color: SupplierMatchSuggestionStyles.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StateCard extends StatelessWidget {
  const _StateCard({
    required this.message,
    this.actionLabel,
    this.onTap,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 28),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SupplierMatchSuggestionStyles.cardBorder),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: appRegularStyle(
              fontSize: 13,
              lineHeight: 18,
              color: SupplierMatchSuggestionStyles.subtitle,
            ),
          ),
          if (actionLabel != null && onTap != null) ...[
            const SizedBox(height: 14),
            SizedBox(
              height: 44,
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: SupplierMatchSuggestionStyles.teal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  actionLabel!,
                  style: appMediumStyle(
                    fontSize: 13,
                    lineHeight: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
