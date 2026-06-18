import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/view_product/data/view_product_data.dart';
import 'package:flutter/material.dart';

class ViewProductDescriptionBlock extends StatelessWidget {
  const ViewProductDescriptionBlock({
    super.key,
    required this.url,
    required this.description,
  });

  final String url;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          url,
          style: appRegularStyle(
            fontSize: 15,
            lineHeight: 20,
            color: ViewProductScreenVariables.secondaryTextColor,
          ),
        ),
        const SizedBox(height: 22),
        Text(
          description,
          style: appRegularStyle(
            fontSize: 14,
            lineHeight: 26,
            color: ViewProductScreenVariables.bodyTextColor,
          ),
        ),
      ],
    );
  }
}
