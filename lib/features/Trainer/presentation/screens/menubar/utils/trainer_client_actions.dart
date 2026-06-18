import 'package:biovue/core/models/user_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/trainer_recommended_client_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/view_all_clients_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/controllers/messaging_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/presentation/screens/massage_details.dart';
import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

class TrainerClientActions {
  static Future<void> openMessage({
    required int userId,
    required String name,
  }) async {
    final messaging = Get.isRegistered<MessagingController>()
        ? Get.find<MessagingController>()
        : Get.put(MessagingController());
    messaging.openChatWithoutFetch(userId);
    Get.to(
      () => MassageDetailsScreen(
        user: UserModel(
          id: userId,
          name: name,
          email: '',
          status: true,
          termsAccepted: 0,
          userType: 'client',
          createdAt: '',
          updatedAt: '',
          imageUrl: null,
          profile: null,
          medicalHistory: null,
        ),
      ),
    );
  }

  static void openClientDetails(ClientModel client) {
    Get.toNamed(
      client.needsAttention
          ? AppRoute.needAttentionClient
          : AppRoute.indivualClient,
      arguments: client,
    );
  }

  static void showClientViewModal(
    BuildContext context,
    ClientModel client, {
    bool enablePrimaryAction = true,
    String? helperMessage,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          margin: EdgeInsets.all(16.sp),
          padding: EdgeInsets.all(16.sp),
          decoration: BoxDecoration(
            color: AppColors.uiModalSurface,
            borderRadius: BorderRadius.circular(16.sp),
            boxShadow: [
              BoxShadow(
                color: AppColors.uiModalShadow,
                blurRadius: 12.sp,
                offset: Offset(0, 8.sp),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'View',
                      style: getTextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        lineHeight: 20,
                        color: AppColors.uiTitle,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              _InfoRow(label: 'USER NAME', value: client.name),
              _InfoRow(label: 'GOAL', value: client.goal),
              _InfoRow(
                label: 'STATUS',
                value: client.status,
                valueColor: client.needsAttention
                    ? AppColors.uiStatusWarning
                    : AppColors.uiMuted,
              ),
              _InfoRow(label: 'ACTIVITY', value: client.activity),
              if ((helperMessage ?? '').trim().isNotEmpty) ...[
                SizedBox(height: 12.sp),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(10.sp),
                  decoration: BoxDecoration(
                    color: AppColors.uiSurface,
                    borderRadius: BorderRadius.circular(12.sp),
                    border: Border.all(color: AppColors.uiBorder),
                  ),
                  child: Text(
                    helperMessage!.trim(),
                    style: getTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      lineHeight: 18,
                      color: AppColors.uiBody,
                    ),
                  ),
                ),
              ],
              if (enablePrimaryAction) ...[
                SizedBox(height: 12.sp),
                SizedBox(
                  width: double.infinity,
                  child: CustomAppButton(
                    text: 'View Individual User',
                    onPressed: () {
                      Get.back();
                      openClientDetails(client);
                    },
                    prefixIcon: Icons.person_outline,
                    fillColor: AppColors.primarybutton,
                    textColor: Colors.white,
                    suffixIcon: null,
                    fontSize: 15,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  static Future<ClientModel> resolveClientForOverview({
    required int userId,
    required String name,
    required String goal,
    required String status,
    required String activity,
    required String projectionUsed,
  }) async {
    return ClientModel.fromOverview(
      id: userId,
      name: name,
      goal: goal,
      status: status,
      activity: activity,
      projectionUsed: projectionUsed,
    );
  }

  static void showRecommendedClientViewModal(
    BuildContext context,
    TrainerRecommendedClient client,
  ) {
    showClientViewModal(
      context,
      client.toClientModel(),
      enablePrimaryAction: false,
      helperMessage:
          'This recommendation is not in your connected client list yet.',
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10.sp),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: getTextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                lineHeight: 14,
                color: AppColors.uiMuted,
              ).copyWith(letterSpacing: 0.4),
            ),
          ),
          SizedBox(width: 10.sp),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.right,
              softWrap: true,
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                lineHeight: 16,
                color: valueColor ?? AppColors.uiBody,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
