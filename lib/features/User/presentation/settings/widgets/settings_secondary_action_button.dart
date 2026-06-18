import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';

class SettingsSecondaryActionButton extends StatelessWidget {
  const SettingsSecondaryActionButton({
    super.key,
    required this.text,
    required this.onTap,
  });

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFBED2FF)),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: appMediumStyle(
            fontSize: 14.2,
            lineHeight: 17,
            color: AppColors.uiTitle,
          ),
        ),
      ),
    );
  }
}
