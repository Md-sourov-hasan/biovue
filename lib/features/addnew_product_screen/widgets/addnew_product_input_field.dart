import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/addnew_product_screen/data/addnew_product_data.dart';
import 'package:flutter/material.dart';

class AddNewProductInputField extends StatelessWidget {
  const AddNewProductInputField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
    this.prefixText,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? minLines;
  final String? prefixText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: appSemiBoldStyle(
            fontSize: 14,
            lineHeight: 18,
            color: AddNewProductScreenVariables.labelColor,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          minLines: minLines,
          style: appRegularStyle(
            fontSize: 14,
            lineHeight: 18,
            color: AddNewProductScreenVariables.labelColor,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: appRegularStyle(
              fontSize: 14,
              lineHeight: 18,
              color: AddNewProductScreenVariables.hintColor,
            ),
            prefixText: prefixText,
            prefixStyle: appSemiBoldStyle(
              fontSize: 16,
              lineHeight: 18,
              color: AddNewProductScreenVariables.labelColor,
            ),
            filled: true,
            fillColor: Colors.transparent,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                  color: AddNewProductScreenVariables.borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                  color: AddNewProductScreenVariables.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                  color: AddNewProductScreenVariables.primaryButtonColor),
            ),
          ),
        ),
      ],
    );
  }
}
