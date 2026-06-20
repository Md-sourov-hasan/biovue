import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/profile_placeholder_widgets.dart';
import 'package:biovue/core/models/message_model.dart';
import 'package:biovue/core/models/user_model.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/controllers/message_details_ui_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/controllers/messaging_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

class MassageDetailsScreen extends StatefulWidget {
  const MassageDetailsScreen({
    super.key,
    required this.user,
  });

  final UserModel user;

  @override
  State<MassageDetailsScreen> createState() => _MassageDetailsScreenState();
}

class _MassageDetailsScreenState extends State<MassageDetailsScreen> {
  late final MessageDetailsUiController _ui;

  MessagingController get _messagingController =>
      Get.find<MessagingController>();

  String get _tag => 'chat_${widget.user.id}';

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<MessageDetailsUiController>(tag: _tag)) {
      _ui = Get.find<MessageDetailsUiController>(tag: _tag);
    } else {
      _ui = Get.put(
        MessageDetailsUiController(userId: widget.user.id),
        tag: _tag,
      );
    }
    _messagingController.ensureUserProfileImage(
      widget.user.id,
      seedUser: widget.user,
    );
    if (_messagingController.currentUserId > 0) {
      _messagingController.ensureUserProfileImage(
        _messagingController.currentUserId,
      );
    }
  }

  @override
  void dispose() {
    if (Get.isRegistered<MessageDetailsUiController>(tag: _tag)) {
      Get.delete<MessageDetailsUiController>(tag: _tag);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = _ui;
    final user = widget.user;
    final bool isSelfChat = user.id == _messagingController.currentUserId;
    final String headerName =
        isSelfChat ? 'You' : (user.name.trim().isEmpty ? 'Client' : user.name);
    final double keyboardInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFFF3F4F6),
      body: SafeArea(
        top: true,
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(10.sp, 8.sp, 10.sp, 6.sp),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: () => Get.back(),
                      borderRadius: BorderRadius.circular(100.sp),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 3.sp,
                          vertical: 4.sp,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.arrow_back_ios,
                              size: 15.sp,
                              color: AppColors.uiMuted,
                            ),
                            SizedBox(width: 3.sp),
                            Text(
                              'Back to Messages',
                              style: getTextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                lineHeight: 16,
                                color: AppColors.uiMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 8.sp),
                  Row(
                    children: [
                      Obx(
                        () {
                          // Always read from RxMap to ensure Obx registers a reactive dependency
                          _messagingController.userProfileImages[user.id];
                          return _UserAvatar(
                            imageUrl: _messagingController.resolveUserImage(
                              user.id,
                              user: user,
                            ),
                            radius: 14.sp,
                          );
                        },
                      ),
                      SizedBox(width: 8.sp),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            headerName,
                            style: getTextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              lineHeight: 20,
                              color: AppColors.uiTitle,
                            ),
                          ),
                          Text(
                            user.userType,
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
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.uiBorder),
            Expanded(
              child: Obx(() {
                if (_messagingController.isLoadingMessages.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (_messagingController.messages.isEmpty) {
                  return Center(
                    child: Text(
                      _messagingController.messagesError.value.isNotEmpty
                          ? _messagingController.messagesError.value
                          : 'No messages with $headerName',
                      style: getTextStyle(color: AppColors.uiMuted),
                    ),
                  );
                }
                return ListView.builder(
                  controller: ui.scrollController,
                  padding: EdgeInsets.fromLTRB(8.sp, 14.sp, 8.sp, 12.sp),
                  itemCount: _messagingController.messages.length,
                  itemBuilder: (context, index) {
                    final message = _messagingController.messages[index];
                    final isMe =
                        message.senderId == _messagingController.currentUserId;
                    return _ChatBubble(
                      message: message,
                      isMe: isMe,
                      peerName: headerName,
                      peerImageUrl: _messagingController.resolveUserImage(
                        user.id,
                        user: user,
                      ),
                      selfImageUrl: _messagingController.resolveUserImage(
                        _messagingController.currentUserId,
                      ),
                      isSelfChat: isSelfChat,
                      dateText: ui.formatMessageDate(message.createdAt),
                    );
                  },
                );
              }),
            ),
            Obx(() {
              final unseen = ui.unseenDownCount.value;
              final left = ui.remainingDownCount.value;
              if (unseen == 0 && left == 0) {
                return const SizedBox.shrink();
              }
              final text = unseen > 0
                  ? '${ui.formatBadgeCount(unseen)} new • ${ui.formatBadgeCount(left)} left'
                  : '${ui.formatBadgeCount(left)} left';
              return Padding(
                padding: EdgeInsets.fromLTRB(12.sp, 0, 12.sp, 8.sp),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    onTap: ui.jumpToBottom,
                    borderRadius: BorderRadius.circular(20.sp),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.sp,
                        vertical: 7.sp,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20.sp),
                        border: Border.all(color: AppColors.uiBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: AppColors.uiTitle,
                          ),
                          SizedBox(width: 4.sp),
                          Text(
                            text,
                            style: getTextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              lineHeight: 14,
                              color: AppColors.uiTitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
      bottomNavigationBar: AnimatedPadding(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: SafeArea(
          top: false,
          child: _Composer(
            controller: _messagingController,
            uiController: ui,
          ),
        ),
      ),
    );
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

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
    required this.isMe,
    required this.peerName,
    required this.peerImageUrl,
    required this.selfImageUrl,
    required this.isSelfChat,
    required this.dateText,
  });

  final MessageModel message;
  final bool isMe;
  final String peerName;
  final String? peerImageUrl;
  final String? selfImageUrl;
  final bool isSelfChat;
  final String dateText;

  @override
  Widget build(BuildContext context) {
    final bubbleColor = isMe ? const Color(0xFFC8D9F8) : Colors.white;
    final border = isMe ? Colors.transparent : Colors.white;
    final String safePeerName = peerName.trim().isEmpty ? 'Client' : peerName;
    final senderName = isSelfChat ? 'You' : (isMe ? 'You' : safePeerName);
    final messagingController = Get.find<MessagingController>();
    final int currentUserId = messagingController.currentUserId;
    final status =
        isMe ? messagingController.deliveryStatusForMessage(message) : '';
    final String? senderImage = _resolveSenderImage(
      currentUserId: currentUserId,
      peerImageUrl: peerImageUrl,
      selfImageUrl: selfImageUrl,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: 10.sp, left: 8.sp, right: 8.sp),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            _UserAvatar(imageUrl: senderImage, radius: 11.sp),
            SizedBox(width: 6.sp),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Text(
                  senderName,
                  style: getTextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    lineHeight: 14,
                    color: AppColors.uiMuted,
                  ),
                ),
                SizedBox(height: 2.sp),
                Container(
                  constraints: BoxConstraints(maxWidth: 68.w),
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.sp, vertical: 10.sp),
                  decoration: BoxDecoration(
                    color: bubbleColor,
                    borderRadius: BorderRadius.circular(14.sp),
                    border: Border.all(color: border),
                  ),
                  child: Text(
                    message.message,
                    style: getTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      lineHeight: 16,
                      color: AppColors.uiBody,
                    ),
                  ),
                ),
                SizedBox(height: 2.sp),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _safeRelativeTime(dateText, message.createdAt),
                      style: getTextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                        lineHeight: 14,
                        color: AppColors.uiMuted,
                      ),
                    ),
                    if (isMe && status.isNotEmpty) ...[
                      SizedBox(width: 6.sp),
                      Text(
                        status,
                        style: getTextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          lineHeight: 14,
                          color: AppColors.uiMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (isMe) ...[
            SizedBox(width: 6.sp),
            _UserAvatar(imageUrl: senderImage, radius: 11.sp),
          ],
        ],
      ),
    );
  }

  String? _resolveSenderImage({
    required int currentUserId,
    required String? peerImageUrl,
    required String? selfImageUrl,
  }) {
    String? normalize(dynamic value) {
      final String raw = (value ?? '').toString().trim();
      if (raw.isEmpty || raw.toLowerCase() == 'null') {
        return null;
      }
      if (raw.startsWith('http://')) {
        return 'https://${raw.substring(7)}';
      }
      return raw;
    }

    String? firstNonEmpty(List<dynamic> values) {
      for (final dynamic value in values) {
        final String? resolved = normalize(value);
        if (resolved != null) {
          return resolved;
        }
      }
      return null;
    }

    final UserModel? senderUser = message.sender;
    final UserModel? receiverUser = message.receiver;

    final String? senderImage = firstNonEmpty(<dynamic>[
      senderUser?.profile?.image,
      senderUser?.imageUrl,
    ]);
    final String? receiverImage = firstNonEmpty(<dynamic>[
      receiverUser?.profile?.image,
      receiverUser?.imageUrl,
    ]);

    if (isMe) {
      if (message.senderId == currentUserId && senderImage != null) {
        return senderImage;
      }
      if (message.receiverId == currentUserId && receiverImage != null) {
        return receiverImage;
      }
      return firstNonEmpty(<dynamic>[selfImageUrl, senderImage, receiverImage]);
    }

    if (message.senderId != currentUserId && senderImage != null) {
      return senderImage;
    }
    if (message.receiverId != currentUserId && receiverImage != null) {
      return receiverImage;
    }
    return firstNonEmpty(<dynamic>[peerImageUrl, senderImage, receiverImage]);
  }

  String _safeRelativeTime(String relativeCandidate, String rawDate) {
    final candidate = relativeCandidate.trim();
    if (candidate.isNotEmpty &&
        !candidate.contains('T') &&
        !candidate.contains('-')) {
      return candidate;
    }

    final parsed = DateTime.tryParse(rawDate.trim());
    if (parsed == null) return 'Just now';
    final diff = DateTime.now().difference(parsed.toLocal());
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

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.uiController,
  });

  final MessagingController controller;
  final MessageDetailsUiController uiController;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(10.sp, 10.sp, 10.sp, 10.sp),
      decoration: const BoxDecoration(
        color: Color(0xFFF7F8F8),
        border: Border(top: BorderSide(color: AppColors.uiBorder)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 11.sp),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F2F3),
                borderRadius: BorderRadius.circular(10.sp),
                border: Border.all(color: AppColors.uiBorder),
              ),
              child: TextField(
                controller: uiController.inputController,
                minLines: 1,
                maxLines: 4,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                onTap: uiController.jumpToBottom,
                decoration: InputDecoration(
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: 'Type your message...',
                  border: InputBorder.none,
                  hintStyle: getTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    lineHeight: 16,
                    color: const Color(0xFFA8AFBA),
                  ),
                ),
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  lineHeight: 16,
                  color: AppColors.uiTitle,
                ),
              ),
            ),
          ),
          SizedBox(width: 7.sp),
          InkWell(
            borderRadius: BorderRadius.circular(10.sp),
            onTap: uiController.sendCurrentMessage,
            child: Obx(
              () => Container(
                height: 30.sp,
                width: 30.sp,
                decoration: BoxDecoration(
                  color: controller.isSendingMessage.value
                      ? const Color(0xFF9ED8E4)
                      : const Color(0xFF08B5D5),
                  borderRadius: BorderRadius.circular(10.sp),
                ),
                child: controller.isSendingMessage.value
                    ? const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(
                        Icons.send,
                        size: 14,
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
