import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/addnew_product_screen/data/addnew_product_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddNewProductHeader extends StatelessWidget {
  const AddNewProductHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AddNewProductScreenVariables.headerColor,
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.arrow_back_rounded, size: 24),
                  color: const Color(0xFF3F4A5E),
                ),
                Expanded(
                  child: Text(
                    AddNewProductScreenVariables.title,
                    textAlign: TextAlign.center,
                    style: appBoldStyle(
                      fontSize: 18,
                      lineHeight: 22,
                      color: AddNewProductScreenVariables.titleColor,
                    ),
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),
            const SizedBox(height: 4),
            const Divider(height: 1, color: Color(0xFFDCE1E8)),
          ],
        ),
      ),
    );
  }
}
