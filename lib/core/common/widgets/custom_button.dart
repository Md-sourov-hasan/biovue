import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';

class CustomAppButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color fillColor;
  final Color textColor;
  final Color? borderColor;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final double fontSize;
  final double radious;
  final bool showShadow;
  final double prefixIconSize;
  final bool isLoading;

  const CustomAppButton(
      {super.key,
      required this.text,
      required this.onPressed,
      this.fillColor = AppColors.primarybutton, // Default teal
      this.textColor = Colors.white,
      this.borderColor, // Optional border
      this.prefixIcon, // Optional icon at start
      this.suffixIcon = Icons.north_east, // Default arrow from your image
      this.fontSize = 24,
      this.radious = 12,
      this.showShadow = true,
      this.prefixIconSize = 24,
      this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isLoading ? null : onPressed,
      borderRadius: BorderRadius.circular(radious),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isLoading ? fillColor.withValues(alpha: 0.7) : fillColor,
          borderRadius: BorderRadius.circular(radious),
          border: borderColor != null
              ? Border.all(color: borderColor!, width: 2)
              : null,
          boxShadow: showShadow
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: isLoading
            ? Center(
                child: SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    color: textColor,
                    strokeWidth: 2,
                  ),
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (prefixIcon != null) ...[
                    Icon(prefixIcon, color: textColor, size: prefixIconSize),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: textColor,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (suffixIcon != null) ...[
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        suffixIcon,
                        color: Colors.black87,
                        size: 20,
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
