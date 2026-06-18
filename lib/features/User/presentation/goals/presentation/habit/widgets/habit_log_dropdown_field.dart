import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/models/habit_model.dart';
import 'package:flutter/material.dart';

class HabitLogTextField extends StatelessWidget {
  const HabitLogTextField({
    super.key,
    required this.field,
    required this.controller,
    this.maxLines = 1,
  });

  final HabitLogFieldModel field;
  final TextEditingController controller;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final bool isMultiline = maxLines > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: 20,
              width: 20,
              decoration: BoxDecoration(
                color: field.iconBackgroundColor,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(field.icon, size: 14, color: field.iconColor),
            ),
            const SizedBox(width: 8),
            Text(
              field.label,
              style: appMediumStyle(
                fontSize: 14,
                lineHeight: 18,
                color: const Color(0xFF31465F),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: field.keyboardType,
          maxLines: maxLines,
          textAlignVertical:
              isMultiline ? TextAlignVertical.top : TextAlignVertical.center,
          decoration: InputDecoration(
            hintText: field.placeholder.isEmpty
                ? 'Enter ${field.label.toLowerCase()}'
                : field.placeholder,
            hintStyle: appRegularStyle(
              fontSize: 14,
              lineHeight: 18,
              color: const Color(0xFF94A3B8),
            ),
            filled: true,
            fillColor: const Color(0xFFF8FBFF),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: isMultiline ? 14 : 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFCCDCEF)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFCCDCEF)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFF3A6ECF), width: 1.2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEF4444)),
            ),
          ),
        ),
      ],
    );
  }
}
