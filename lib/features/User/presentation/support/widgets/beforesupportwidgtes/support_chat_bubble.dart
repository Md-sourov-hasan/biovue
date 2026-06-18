import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';

class SupportChatBubbleData {
  const SupportChatBubbleData({
    required this.text,
    required this.isMe,
  });

  final String text;
  final bool isMe;
}

class SupportChatBubble extends StatelessWidget {
  const SupportChatBubble({
    super.key,
    required this.data,
  });

  final SupportChatBubbleData data;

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
