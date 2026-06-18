import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/My_product_screen/data/my_product_data.dart';
import 'package:flutter/material.dart';

class MyProductStatusChip extends StatelessWidget {
  const MyProductStatusChip({
    super.key,
    required this.isDraft,
    required this.label,
  });

  final bool isDraft;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: isDraft
            ? MyProductScreenVariables.statusDraftBg
            : MyProductScreenVariables.statusActiveBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: appMediumStyle(
          fontSize: 10,
          lineHeight: 12,
          color: isDraft
              ? MyProductScreenVariables.statusDraftText
              : MyProductScreenVariables.statusActiveText,
        ),
      ),
    );
  }
}

class MyProductActionIconButton extends StatelessWidget {
  const MyProductActionIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.iconColor = const Color(0xFF495265),
    this.isLoading = false,
    this.isEnabled = true,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;
  final bool isLoading;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isEnabled ? const Color(0xFFF0F2F5) : const Color(0xFFE6E9EE),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: isEnabled && !isLoading ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 38,
          height: 38,
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(iconColor),
                    ),
                  )
                : Icon(icon, size: 20, color: iconColor),
          ),
        ),
      ),
    );
  }
}
