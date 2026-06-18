import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/view_product/data/view_product_data.dart';
import 'package:flutter/material.dart';

class ViewProductTitlePriceRow extends StatelessWidget {
  const ViewProductTitlePriceRow({
    super.key,
    required this.name,
    required this.price,
  });

  final String name;
  final double price;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            name,
            style: appBoldStyle(
              fontSize: 23,
              lineHeight: 29,
              color: ViewProductScreenVariables.primaryTextColor,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '\$${price.toStringAsFixed(2)}',
          style: appBoldStyle(
            fontSize: 23,
            lineHeight: 29,
            color: ViewProductScreenVariables.primaryTextColor,
          ),
        ),
      ],
    );
  }
}
