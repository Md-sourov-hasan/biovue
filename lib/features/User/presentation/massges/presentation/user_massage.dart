import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/profile_placeholder_widgets.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

class UserMassage extends StatelessWidget {
  final String name;

  const UserMassage({
    super.key,
    this.name = "Sarah Jenkins",
  });

  @override
  Widget build(BuildContext context) {
    const bubbles = [
      _BubbleData(text: "Hi coach, feeling good about this week!", isMe: false),
      _BubbleData(text: "Hi coach, feeling good about this week!", isMe: true),
      _BubbleData(text: "Hi coach, feeling good about this week!", isMe: false),
      _BubbleData(text: "Hi coach, feeling good about this week!", isMe: true),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(10.sp, 8.sp, 10.sp, 6.sp),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: Get.back,
                      borderRadius: BorderRadius.circular(100.sp),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 3.sp, vertical: 4.sp),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_back_ios,
                                size: 15.sp, color: AppColors.uiMuted),
                            SizedBox(width: 3.sp),
                            Text(
                              "Back to Messages",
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
                      AppProfileAvatar(
                        radius: 14.sp,
                      ),
                      SizedBox(width: 8.sp),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: getTextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              lineHeight: 20,
                              color: AppColors.uiTitle,
                            ),
                          ),
                          Text(
                            name,
                            style: getTextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w400,
                              lineHeight: 14,
                              color: AppColors.uiMuted,
                            ),
                          ),
                        ],
                      )
                    ],
                  )
                ],
              ),
            ),
            Divider(height: 1, color: AppColors.uiBorder),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.fromLTRB(8.sp, 14.sp, 8.sp, 12.sp),
                itemCount: bubbles.length,
                itemBuilder: (context, index) =>
                    _ChatBubble(data: bubbles[index]),
              ),
            ),
            _Composer(
              onSend: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final _BubbleData data;

  const _ChatBubble({required this.data});

  @override
  Widget build(BuildContext context) {
    final alignment = data.isMe ? Alignment.centerRight : Alignment.centerLeft;
    final bubbleColor =
        data.isMe ? const Color(0xFFC8D9F8) : const Color(0xFFF7FAFD);
    final border = data.isMe ? Colors.transparent : const Color(0xFFBBD2F8);

    return Align(
      alignment: alignment,
      child: Padding(
        padding: EdgeInsets.only(bottom: 10.sp),
        child: Column(
          crossAxisAlignment:
              data.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              constraints: BoxConstraints(maxWidth: 72.w),
              padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 10.sp),
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.circular(14.sp),
                border: Border.all(color: border),
              ),
              child: Text(
                data.text,
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  lineHeight: 16,
                  color: AppColors.uiBody,
                ),
              ),
            ),
            SizedBox(height: 2.sp),
            Text(
              "Today - 8:30 AM",
              style: getTextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w400,
                lineHeight: 14,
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
  final VoidCallback onSend;

  const _Composer({required this.onSend});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(10.sp, 10.sp, 10.sp, 10.sp),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8F8),
        border: Border(top: BorderSide(color: AppColors.uiBorder)),
      ),
      child: Row(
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
                decoration: InputDecoration(
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: "Type your message...",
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
            onTap: onSend,
            child: Container(
              height: 30.sp,
              width: 30.sp,
              decoration: BoxDecoration(
                color: const Color(0xFF08B5D5),
                borderRadius: BorderRadius.circular(10.sp),
              ),
              child: Icon(
                LucideIcons.send,
                size: 14.sp,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BubbleData {
  final String text;
  final bool isMe;

  const _BubbleData({
    required this.text,
    required this.isMe,
  });
}
