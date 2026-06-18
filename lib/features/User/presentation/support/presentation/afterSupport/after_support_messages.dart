import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/profile_placeholder_widgets.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/presentation/support/models/support_professional.dart';
import 'package:biovue/features/User/presentation/support/widgets/beforesupportwidgtes/support_chat_bubble.dart';
import 'package:biovue/features/User/presentation/support/widgets/beforesupportwidgtes/support_composer.dart';
import 'package:biovue/features/User/widgets/user_appbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AfterSupportMessagesScreen extends StatelessWidget {
  const AfterSupportMessagesScreen({
    super.key,
    required this.coach,
  });

  final SupportProfessional coach;

  @override
  Widget build(BuildContext context) {
    const bubbles = <SupportChatBubbleData>[
      SupportChatBubbleData(
        text: 'Hi coach, feeling good about this week!',
        isMe: false,
      ),
      SupportChatBubbleData(
        text: 'Hi coach, feeling good about this week!',
        isMe: true,
      ),
      SupportChatBubbleData(
        text: 'Hi coach, feeling good about this week!',
        isMe: false,
      ),
      SupportChatBubbleData(
        text: 'Hi coach, feeling good about this week!',
        isMe: true,
      ),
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
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
                itemCount: bubbles.length,
                itemBuilder: (context, index) =>
                    SupportChatBubble(data: bubbles[index]),
              ),
            ),
            const SupportComposer(),
          ],
        ),
      ),
    );
  }
}
