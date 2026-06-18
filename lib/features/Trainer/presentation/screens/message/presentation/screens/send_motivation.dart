import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/profile_placeholder_widgets.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/controllers/send_motivation_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

class SendMotivationScreen extends StatelessWidget {
  const SendMotivationScreen({
    super.key,
    this.preselectedUserId,
  });

  final int? preselectedUserId;

  String get _tag => 'send_motivation_${preselectedUserId ?? 'new'}';

  SendMotivationController _controller() {
    if (Get.isRegistered<SendMotivationController>(tag: _tag)) {
      return Get.find<SendMotivationController>(tag: _tag);
    }
    return Get.put(
      SendMotivationController(preselectedUserId: preselectedUserId),
      tag: _tag,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F4F6),
        elevation: 0,
        leading: IconButton(
          icon:
              Icon(Icons.arrow_back_ios, size: 16.sp, color: AppColors.uiTitle),
          onPressed: () {
            Get.back();
          },
        ),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12.sp, 6.sp, 12.sp, 12.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: 8.sp),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 26.sp,
                            height: 26.sp,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE3F8EC),
                              borderRadius: BorderRadius.circular(8.sp),
                              border:
                                  Border.all(color: const Color(0xFF9EDFB9)),
                            ),
                            child: Icon(
                              LucideIcons.sparkles,
                              size: 14.sp,
                              color: const Color(0xFF1F9D60),
                            ),
                          ),
                          SizedBox(width: 8.sp),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Send Motivation',
                                style: getTextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  lineHeight: 18,
                                  color: AppColors.uiTitle,
                                ),
                              ),
                              Text(
                                'Forward one motivation to many clients',
                                style: getTextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w400,
                                  lineHeight: 14,
                                  color: AppColors.uiMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 12.sp),
                      const Divider(color: AppColors.uiBorder, height: 1),
                      SizedBox(height: 12.sp),
                      Text(
                        'SELECT CLIENT',
                        style: getTextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          lineHeight: 16,
                          color: AppColors.uiTitle,
                        ),
                      ),
                      SizedBox(height: 8.sp),
                      InkWell(
                        onTap: controller.openClientPicker,
                        borderRadius: BorderRadius.circular(10.sp),
                        child: Obx(() {
                          final selected = controller.selectedUsers;
                          return Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                                horizontal: 10.sp, vertical: 10.sp),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7F8F8),
                              borderRadius: BorderRadius.circular(10.sp),
                              border: Border.all(color: AppColors.uiBorder),
                            ),
                            child: Row(
                              children: [
                                _ClientAvatar(
                                  imageUrl: selected.isNotEmpty
                                      ? controller.messagingController
                                          .resolveUserImage(
                                          selected.first.id,
                                          user: selected.first,
                                        )
                                      : null,
                                ),
                                SizedBox(width: 8.sp),
                                Expanded(
                                  child: Text(
                                    selected.isEmpty
                                        ? 'Choose one or more clients'
                                        : selected.length == 1
                                            ? '${selected.first.name} (${selected.first.email})'
                                            : '${selected.length} clients selected',
                                    style: getTextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      lineHeight: 16,
                                      color: selected.isEmpty
                                          ? AppColors.uiMuted
                                          : AppColors.uiTitle,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 18.sp,
                                  color: AppColors.uiMuted,
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                      SizedBox(height: 8.sp),
                      Obx(() {
                        final selected = controller.selectedUsers;
                        if (selected.length <= 1)
                          return const SizedBox.shrink();
                        return Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: selected
                              .take(8)
                              .map(
                                (u) => Chip(
                                  label: Text(
                                    u.name,
                                    style: getTextStyle(
                                      fontSize: 10,
                                      color: AppColors.uiTitle,
                                    ),
                                  ),
                                  deleteIcon: const Icon(
                                    Icons.close,
                                    size: 16,
                                    color: AppColors.uiMuted,
                                  ),
                                  onDeleted: () =>
                                      controller.toggleSelectedUser(u.id),
                                  visualDensity: VisualDensity.compact,
                                ),
                              )
                              .toList(),
                        );
                      }),
                      SizedBox(height: 10.sp),
                      Text(
                        'SELECT A PRESET',
                        style: getTextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          lineHeight: 16,
                          color: AppColors.uiTitle,
                        ),
                      ),
                      SizedBox(height: 8.sp),
                      Obx(
                        () => Column(
                          children: List<Widget>.generate(
                              controller.presets.length, (index) {
                            final selected =
                                controller.selectedPreset.value == index;
                            return Padding(
                              padding: EdgeInsets.only(bottom: 8.sp),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(10.sp),
                                onTap: () => controller.setPreset(index),
                                child: Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12.sp, vertical: 11.sp),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? const Color(0xFFEFF5FF)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10.sp),
                                    border: Border.all(
                                      color: selected
                                          ? const Color(0xFFB7CCF5)
                                          : AppColors.uiMuted,
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Text(
                                    controller.presets[index],
                                    style: getTextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w400,
                                      lineHeight: 15,
                                      color: AppColors.uiMuted,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      SizedBox(height: 8.sp),
                      Text(
                        'WRITE MESSAGE',
                        style: getTextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          lineHeight: 16,
                          color: AppColors.uiTitle,
                        ),
                      ),
                      SizedBox(height: 8.sp),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.sp, vertical: 8.sp),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFEFF0),
                          border:
                              Border.all(color: AppColors.uiMuted, width: 0.7),
                          borderRadius: BorderRadius.circular(10.sp),
                        ),
                        child: TextField(
                          controller: controller.messageController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            isCollapsed: true,
                          ),
                          style: getTextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            lineHeight: 16,
                            color: AppColors.uiMuted,
                          ),
                        ),
                      ),
                      SizedBox(height: 6.sp),
                      Obx(
                        () => controller.lastSendSummary.value.isEmpty
                            ? const SizedBox.shrink()
                            : Text(
                                controller.lastSendSummary.value,
                                style: getTextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                  lineHeight: 14,
                                  color: AppColors.uiMuted,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 42.sp,
                      child: OutlinedButton(
                        onPressed: Get.back,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.uiBorder),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.sp),
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: getTextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            lineHeight: 16,
                            color: AppColors.uiTitle,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.sp),
                  Expanded(
                    child: SizedBox(
                      height: 42.sp,
                      child: Obx(() {
                        final selected = controller.selectedUsers;
                        final sending = controller.isSending.value;
                        final label = sending
                            ? 'Sending...'
                            : selected.isEmpty
                                ? 'Send'
                                : selected.length == 1
                                    ? 'Send To ${selected.first.name}'
                                    : 'Send To ${selected.length} Clients';
                        return ElevatedButton.icon(
                          onPressed: sending ? null : controller.sendMotivation,
                          style: ElevatedButton.styleFrom(
                            side: BorderSide.none,
                            backgroundColor: AppColors.primarybutton,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.sp),
                            ),
                          ),
                          icon: Icon(
                            LucideIcons.send,
                            size: 14.sp,
                            color: Colors.white,
                          ),
                          label: Text(
                            label,
                            style: getTextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              lineHeight: 16,
                              color: Colors.white,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClientAvatar extends StatelessWidget {
  const _ClientAvatar({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return AppProfileAvatar(
      radius: 16,
      imageUrl: _normalizeUrl(imageUrl),
    );
  }

  String? _normalizeUrl(String? url) {
    final value = (url ?? '').trim();
    if (value.isEmpty) return null;
    if (value.startsWith('http://')) {
      return 'https://${value.substring(7)}';
    }
    return value;
  }
}
