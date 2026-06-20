import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/profile_placeholder_widgets.dart';
import 'package:biovue/core/models/user_model.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/controllers/messaging_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/presentation/screens/massage_details.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/User/presentation/menubar/user_menubar.dart';
import 'package:biovue/features/User/widgets/user_plan_feature_gate.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sizer/sizer.dart';

class UserConversationlist extends StatelessWidget {
  const UserConversationlist({super.key});

  MessagingController get _controller => Get.isRegistered<MessagingController>()
      ? Get.find<MessagingController>()
      : Get.put(MessagingController(autoFetch: true, autoRefresh: false));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GlobalAppBar(
        showMenuIcon: true,
        showUserActions: true,
        hasNotification: false,
      ),
      drawer: const UserMenuBar(selectedIndex: 8),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: UserPlanFeatureGate(
          feature: UserPlanFeature.message,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.sp, 12.sp, 16.sp, 20.sp),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 14.sp),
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
                            const Center(child: Text("No users found")),
                          ],
                        );
                      }
                      return ListView.separated(
                        itemCount: _controller.filteredUsers.length,
                        separatorBuilder: (context, index) =>
                            SizedBox(height: 10.sp),
                        itemBuilder: (context, index) {
                          final user = _controller.filteredUsers[index];
                          return _ConversationCard(
                            controller: _controller,
                            user: user,
                            onTap: () => Get.to(
                              () => MassageDetailsScreen(user: user),
                            ),
                          );
                        },
                      );
                    }),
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
                hintText: "Search Users",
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
  final VoidCallback onTap;

  const _ConversationCard({
    required this.controller,
    required this.user,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    controller.ensureUserProfileImage(user.id, seedUser: user);

    final lastMessage = controller.lastMessageForUser(user.id);
    final String lastMessageText = lastMessage?.message.trim() ?? '';
    final bool sentByCurrentUser =
        lastMessage?.senderId == controller.currentUserId;
    final String previewText = lastMessageText.isNotEmpty
        ? '${sentByCurrentUser ? "You: " : ""}$lastMessageText'
        : 'No messages yet';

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
            AppProfileAvatar(
              radius: 20.sp,
              imageUrl: controller.resolveUserImage(
                user.id,
                user: user,
              ),
            ),
            SizedBox(width: 12.sp),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: getTextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      lineHeight: 18,
                      color: AppColors.uiTitle,
                    ),
                  ),
                  SizedBox(height: 4.sp),
                  Text(
                    previewText,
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
                  _relativeTime(lastMessage?.createdAt),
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
                    height: 7.sp,
                    width: 7.sp,
                    decoration: const BoxDecoration(
                      color: Color(0xFF0FA1A6),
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
    if (diff.isNegative || diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    if (diff.inDays < 365) return '${(diff.inDays / 30).floor()}mo ago';
    return '${(diff.inDays / 365).floor()}y ago';
  }
}
