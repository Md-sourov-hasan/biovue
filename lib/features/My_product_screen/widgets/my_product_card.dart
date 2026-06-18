import 'package:biovue/core/common/widgets/app_cached_network_image.dart';
import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/My_product_screen/data/my_product_data.dart';
import 'package:biovue/features/My_product_screen/data/my_product_models.dart';
import 'package:biovue/features/My_product_screen/widgets/my_product_card_helpers.dart';
import 'package:flutter/material.dart';

class MyProductCard extends StatelessWidget {
  const MyProductCard({
    super.key,
    required this.product,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
    this.isDeleting = false,
  });

  final MyProductItemModel product;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool isDeleting;

  @override
  Widget build(BuildContext context) {
    final isDraft = product.isDraft;
    final String imageUrl = product.imageUrl.trim();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onView,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: MyProductScreenVariables.cardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE3E6EC)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: imageUrl.isEmpty
                        ? const _ProductImageFallback()
                        : AppCachedNetworkImage(
                            imageUrl: imageUrl,
                            width: 54,
                            height: 54,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) =>
                                const _ProductImageFallback(),
                          ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: appBoldStyle(
                            fontSize: 14,
                            lineHeight: 18,
                            color: MyProductScreenVariables.primaryTextColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          product.redirectUrl,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: appRegularStyle(
                            fontSize: 12,
                            lineHeight: 14,
                            color: MyProductScreenVariables.secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  MyProductStatusChip(isDraft: isDraft, label: product.status),
                  const Spacer(),
                  Text(
                    '\$${product.price}',
                    style: appBoldStyle(
                      fontSize: 17,
                      lineHeight: 19,
                      color: MyProductScreenVariables.primaryTextColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  MyProductActionIconButton(
                      icon: Icons.remove_red_eye_outlined, onTap: onView),
                  const SizedBox(width: 6),
                  MyProductActionIconButton(
                      icon: Icons.edit_outlined, onTap: onEdit),
                  const SizedBox(width: 6),
                  MyProductActionIconButton(
                    icon: Icons.delete_outline_rounded,
                    iconColor: const Color(0xFFEB0014),
                    isLoading: isDeleting,
                    isEnabled: !isDeleting,
                    onTap: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductImageFallback extends StatelessWidget {
  const _ProductImageFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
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
