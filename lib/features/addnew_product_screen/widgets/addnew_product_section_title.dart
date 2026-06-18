import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/addnew_product_screen/data/addnew_product_data.dart';
import 'package:flutter/material.dart';

class AddNewProductSectionTitle extends StatelessWidget {
  const AddNewProductSectionTitle({
    super.key,
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: appBoldStyle(
        fontSize: 17,
        lineHeight: 21,
        color: AddNewProductScreenVariables.titleColor,
      ),
    );
  }
}
