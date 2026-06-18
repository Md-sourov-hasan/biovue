import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/dashboard_screen/data/dashboard_data.dart';
import 'package:biovue/features/dashboard_screen/data/dashboard_models.dart';
import 'package:biovue/features/dashboard_screen/widgets/recent_product_card.dart';
import 'package:flutter/material.dart';

class RecentProductsSection extends StatelessWidget {
  const RecentProductsSection({
    super.key,
    required this.products,
    required this.onViewAllTap,
  });

  final List<DashboardProductModel> products;
  final VoidCallback onViewAllTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              DashboardScreenVariables.recentProductsTitle,
              style: appBoldStyle(
                fontSize: 18,
                lineHeight: 22,
                color: DashboardScreenVariables.titleColor,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: onViewAllTap,
              style: TextButton.styleFrom(
                foregroundColor: DashboardScreenVariables.accentColor,
                textStyle: appSemiBoldStyle(
                  fontSize: 13,
                  lineHeight: 18,
                  color: DashboardScreenVariables.accentColor,
                ),
              ),
              child: const Text(DashboardScreenVariables.viewAllLabel),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (products.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: DashboardScreenVariables.cardBackgroundColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DashboardScreenVariables.cardBorderColor),
            ),
            child: Text(
              'No products found',
              style: appMediumStyle(
                fontSize: 14,
                color: DashboardScreenVariables.subtitleColor,
              ),
            ),
          )
        else
          ...List.generate(products.length, (index) {
            return Padding(
              padding:
                  EdgeInsets.only(bottom: index == products.length - 1 ? 0 : 10),
              child: RecentProductCard(product: products[index]),
            );
          }),
      ],
    );
  }
}
