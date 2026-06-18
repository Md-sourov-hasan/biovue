import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/models/user_model.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/core/common/widgets/profile_placeholder_widgets.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/controllers/messaging_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/presentation/screens/massage_details.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/presentation/screens/send_motivation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sizer/sizer.dart';

import '../../../../../../../core/common/widgets/common_appbar.dart';
import '../../../../../../../core/common/widgets/global_appdrawer.dart';

class ConversationListScreen extends StatelessWidget {
  const ConversationListScreen({super.key});

  MessagingController get _controller => Get.isRegistered<MessagingController>()
      ? Get.find<MessagingController>()
      : Get.put(MessagingController(autoFetch: true, autoRefresh: false));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const GlobalAppBar(
        // showMenuIcon: true,
        showUserActions: true,
        hasNotification: true,
        notificationDestination: AppBarNotificationDestination.trainer,
      ),
      drawer: const GlobalAppDrawer(),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.sp, 12.sp, 16.sp, 20.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // _HeaderRow(
              //   onBack: () => Get.offAllNamed(AppRoute.getOverview()),
              //   onMenuSelected: (value) {
              //     if (value == _ConversationMenu.preHireInquiries) {
              //       Get.to(() => const PreHiredInquiriesScreen());
              //     }
              //   },
              // ),
              // SizedBox(height: 14.sp),
              Text(
                "Messages",
                style: getTextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  lineHeight: 26,
                  color: AppColors.uiTitle,
                ),
              ),
              SizedBox(height: 4.sp),
              Text(
                "Communicate with your Trainer",
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  lineHeight: 16,
                  color: AppColors.uiSubtitle,
                ),
              ),
              SizedBox(height: 14.sp),
              _SearchField(
                controller: _controller.searchController,
              ),
              SizedBox(height: 12.sp),
              Obx(
                () => _controller.isLoadingConversations.value
                    ? const LinearProgressIndicator(minHeight: 2)
                    : const SizedBox.shrink(),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _controller.refreshUsers,
                  child: Obx(() {
                    if (_controller.isLoadingUsers.value &&
                        _controller.allUsers.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (_controller.filteredUsers.isEmpty) {
                      return ListView(
                        children: [
                          SizedBox(height: 20.h),
                          const Center(child: Text("No conversations yet")),
                        ],
                      );
                    }
                    return ListView.separated(
                      itemCount: _controller.filteredUsers.length,
                      separatorBuilder: (context, index) =>
                          SizedBox(height: 10.sp),
                      itemBuilder: (context, index) {
                        final user = _controller.filteredUsers[index];
                        final lastMessage =
                            _controller.lastMessageForUser(user.id);
                        return _ConversationCard(
                          controller: _controller,
                          user: user,
                          lastMessageText: lastMessage?.message,
                          lastMessageDate: lastMessage?.createdAt,
                          onTap: () => Get.to(
                            () => MassageDetailsScreen(user: user),
                          ),
                        );
                      },
                    );
                  }),
                ),
              ),
              SizedBox(height: 8.sp),
              SizedBox(
                width: double.infinity,
                child: CustomAppButton(
                  fontSize: 16,
                  text: "Send Motivation",
                  onPressed: () => Get.to(
                    () => const SendMotivationScreen(),
                  ),
                  suffixIcon: null,
                  prefixIcon: Icons.send,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;

  const _SearchField({
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46.sp,
      padding: EdgeInsets.symmetric(horizontal: 12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Row(
        children: [
          Icon(Iconsax.search_normal_1, size: 18.sp, color: AppColors.uiMuted),
          SizedBox(width: 8.sp),
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                hintText: "Search Clients",
                hintStyle: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  lineHeight: 16,
                  color: AppColors.uiMuted,
                ),
                border: InputBorder.none,
                isCollapsed: true,
              ),
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                lineHeight: 16,
                color: AppColors.uiTitle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConversationCard extends StatelessWidget {
  final MessagingController controller;
  final UserModel user;
  final String? lastMessageText;
  final String? lastMessageDate;
  final VoidCallback onTap;

  const _ConversationCard({
    required this.controller,
    required this.user,
    this.lastMessageText,
    this.lastMessageDate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14.sp),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.sp),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.sp),
          border: Border.all(color: AppColors.uiBorder),
          boxShadow: const [
            BoxShadow(
              color: AppColors.uiCardShadow,
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _UserAvatar(
              imageUrl: controller.resolveUserImage(
                user.id,
                user: user,
              ),
              radius: 20.sp,
            ),
            SizedBox(width: 12.sp),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.id == controller.currentUserId ? "You" : user.name,
                    style: getTextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      lineHeight: 18,
                      color: AppColors.uiTitle,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.sp),
                  Text(
                    (lastMessageText != null &&
                            lastMessageText!.trim().isNotEmpty)
                        ? "${controller.lastMessageForUser(user.id)?.senderId == controller.currentUserId ? "You: " : ""}$lastMessageText"
                        : user.email,
                    style: getTextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      lineHeight: 16,
                      color: AppColors.uiSubtitle,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.sp),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _relativeTime(lastMessageDate),
                  style: getTextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    lineHeight: 14,
                    color: AppColors.uiMuted,
                  ),
                ),
                SizedBox(height: 8.sp),
                if (controller.hasUnreadForUser(user.id))
                  Container(
                    height: 8.sp,
                    width: 8.sp,
                    decoration: const BoxDecoration(
                      color: Color(0xFF11C26D),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _relativeTime(String? rawDate) {
    final String value = (rawDate ?? '').trim();
    if (value.isEmpty) return '';

    final DateTime? parsed = DateTime.tryParse(value);
    if (parsed == null) return '';

    final Duration diff = DateTime.now().difference(parsed.toLocal());
    if (diff.isNegative) return 'Just now';
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    if (diff.inDays < 365) return '${(diff.inDays / 30).floor()}mo ago';
    return '${(diff.inDays / 365).floor()}y ago';
  }
}

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({
    required this.imageUrl,
    required this.radius,
  });

  final String? imageUrl;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return AppProfileAvatar(
      radius: radius,
      imageUrl: _normalizeUrl(imageUrl),
    );
  }

  String? _normalizeUrl(String? url) {
    final String value = (url ?? '').trim();
    if (value.isEmpty) return null;
    if (value.startsWith('http://')) {
      return 'https://${value.substring(7)}';
    }
    return value;
  }
}
