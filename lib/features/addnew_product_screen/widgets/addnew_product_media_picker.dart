import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/addnew_product_screen/data/addnew_product_data.dart';
import 'package:flutter/material.dart';

class AddNewProductMediaPicker extends StatelessWidget {
  const AddNewProductMediaPicker({
    super.key,
    required this.selectedImageName,
    required this.onTap,
  });

  final String? selectedImageName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        height: 156,
        decoration: BoxDecoration(
          border: Border.all(
              color: AddNewProductScreenVariables.borderColor, width: 1.5),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selectedImageName == null
                  ? Icons.file_upload_outlined
                  : Icons.check_circle_outline,
              size: 40,
              color: const Color(0xFFA4ACBA),
            ),
            const SizedBox(height: 6),
            Text(
              selectedImageName ??
                  AddNewProductScreenVariables.mediaPrimaryText,
              textAlign: TextAlign.center,
              style: appSemiBoldStyle(
                fontSize: 14,
                lineHeight: 18,
                color: const Color(0xFF445064),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              AddNewProductScreenVariables.mediaSecondaryText,
              textAlign: TextAlign.center,
              style: appRegularStyle(
                fontSize: 12,
                lineHeight: 14,
                color: const Color(0xFF7B8495),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
