import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/common/widgets/profile_placeholder_widgets.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/presentation/support/models/support_professional.dart';
import 'package:biovue/features/User/presentation/support/presentation/beforeSupport/support_connection_secured.dart';
import 'package:biovue/features/User/widgets/user_appbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SupportMessagesScreen extends StatelessWidget {
  const SupportMessagesScreen({
    super.key,
    required this.coach,
  });

  final SupportProfessional coach;

  @override
  Widget build(BuildContext context) {
    const bubbles = <_BubbleData>[
      _BubbleData(text: 'Hi coach, feeling good about this week!', isMe: false),
      _BubbleData(text: 'Hi coach, feeling good about this week!', isMe: true),
      _BubbleData(text: 'Hi coach, feeling good about this week!', isMe: false),
      _BubbleData(text: 'Hi coach, feeling good about this week!', isMe: true),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: UserSectionAppBar(
        backLabel: 'Back to Messages',
        onBack: Get.back,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: AppColors.uiBorder),
                ),
              ),
              child: Row(
                children: [
                  AppProfileAvatar(
                    radius: 17,
                    assetPath: coach.imageAsset,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          coach.name,
                          style: appSemiBoldStyle(
                            fontSize: 34 / 2,
                            lineHeight: 18,
                            color: AppColors.uiTitle,
                          ),
                        ),
                        Text(
                          coach.role,
                          style: appMediumStyle(
                            fontSize: 12,
                            lineHeight: 14,
                            color: const Color(0xFF6B4CF7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    child: CustomAppButton(
                      text: 'Connect With This Coach',
                      onPressed: () {
                        Get.to(
                            () => SupportConnectionSecuredScreen(coach: coach));
                      },
                      fillColor: const Color(0xFF18A8AA),
                      textColor: Colors.white,
                      suffixIcon: null,
                      fontSize: 12,
                      radious: 8,
                      showShadow: false,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
                itemCount: bubbles.length,
                itemBuilder: (context, index) =>
                    _ChatBubble(data: bubbles[index]),
              ),
            ),
            const _Composer(),
          ],
        ),
      ),
    );
  }
}

class _BubbleData {
  const _BubbleData({
    required this.text,
    required this.isMe,
  });

  final String text;
  final bool isMe;
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.data});

  final _BubbleData data;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: data.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment:
              data.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              constraints: const BoxConstraints(maxWidth: 240),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: data.isMe
                    ? const Color(0xFFC5D9F7)
                    : const Color(0xFFF8FBFF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color:
                      data.isMe ? Colors.transparent : const Color(0xFFBBD2F8),
                ),
              ),
              child: Text(
                data.text,
                style: appRegularStyle(
                  fontSize: 15 / 1.2,
                  lineHeight: 18,
                  color: const Color(0xFF304153),
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Today - 8:30 AM',
              style: appRegularStyle(
                fontSize: 12,
                lineHeight: 15,
                color: AppColors.uiMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4F6),
        border: Border(top: BorderSide(color: AppColors.uiBorder)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F5F7),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.uiBorder),
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Type your message...',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintStyle: appRegularStyle(
                    fontSize: 13,
                    lineHeight: 16,
                    color: const Color(0xFFA8AFBA),
                  ),
                ),
                style: appMediumStyle(
                  fontSize: 13,
                  lineHeight: 16,
                  color: AppColors.uiTitle,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF0CB5CF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.send_outlined,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
