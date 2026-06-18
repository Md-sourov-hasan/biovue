import 'package:biovue/core/common/widgets/app_cached_network_image.dart';
import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/dashboard_screen/data/dashboard_data.dart';
import 'package:biovue/features/dashboard_screen/data/dashboard_models.dart';
import 'package:flutter/material.dart';

class RecentProductCard extends StatelessWidget {
  const RecentProductCard({
    super.key,
    required this.product,
  });

  final DashboardProductModel product;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: DashboardScreenVariables.cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardScreenVariables.cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: product.imageUrl != null
                ? AppCachedNetworkImage(
                    imageUrl: product.imageUrl!,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _buildErrorImage(),
                  )
                : _buildErrorImage(),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: appBoldStyle(
                    fontSize: 15,
                    lineHeight: 19,
                    color: DashboardScreenVariables.titleColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  product.shopUrl,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: appRegularStyle(
                    fontSize: 12,
                    lineHeight: 16,
                    color: DashboardScreenVariables.subtitleColor,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: DashboardScreenVariables.statusBackgroundColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        product.status,
                        style: appMediumStyle(
                          fontSize: 12,
                          lineHeight: 15,
                          color: DashboardScreenVariables.statusTextColor,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      product.price,
                      style: appBoldStyle(
                        fontSize: 16,
                        lineHeight: 18,
                        color: DashboardScreenVariables.titleColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorImage() {
    return Container(
      width: 56,
      height: 56,
      color: const Color(0xFFE7EBEF),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: Color(0xFF8A94A6),
        size: 18,
      ),
    );
  }
}
