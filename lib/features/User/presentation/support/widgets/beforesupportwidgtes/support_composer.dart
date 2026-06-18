import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';

class SupportComposer extends StatelessWidget {
  const SupportComposer({super.key});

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
