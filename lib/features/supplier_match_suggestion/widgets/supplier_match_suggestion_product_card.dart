import 'package:biovue/core/common/widgets/app_cached_network_image.dart';
import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/supplier_match_suggestion/model/supplier_match_suggestion_model.dart';
import 'package:biovue/features/supplier_match_suggestion/widgets/supplier_match_suggestion_styles.dart';
import 'package:flutter/material.dart';

class SupplierMatchSuggestionProductCard extends StatelessWidget {
  const SupplierMatchSuggestionProductCard({
    super.key,
    required this.item,
    required this.onOpenProduct,
  });

  final SupplierMatchSuggestionItemModel item;
  final VoidCallback onOpenProduct;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SupplierMatchSuggestionStyles.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SupplierMatchSuggestionStyles.cardBorder),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: SupplierMatchSuggestionStyles.cardShadow,
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.hasImage) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AppCachedNetworkImage(
                imageUrl: item.imageUrl,
                width: double.infinity,
                height: 160,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => _ProductImagePlaceholder(
                  title: item.title,
                ),
              ),
            ),
            const SizedBox(height: 18),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: appBoldStyle(
                        fontSize: 18,
                        lineHeight: 22,
                        color: SupplierMatchSuggestionStyles.title,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _InfoChip(label: item.resolvedCategory),
                        if (item.formattedPrice.isNotEmpty)
                          _InfoChip(label: item.formattedPrice),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${item.matchScore}%',
                    style: appBoldStyle(
                      fontSize: 22,
                      lineHeight: 24,
                      color: SupplierMatchSuggestionStyles.score,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Match Score',
                    style: appRegularStyle(
                      fontSize: 12,
                      lineHeight: 14,
                      color: SupplierMatchSuggestionStyles.subtitle,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            item.resolvedDescription,
            style: appRegularStyle(
              fontSize: 14,
              lineHeight: 18,
              color: SupplierMatchSuggestionStyles.subtitle,
            ),
          ),
          if (item.matchReason.trim().isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'Why it matches',
              style: appSemiBoldStyle(
                fontSize: 14,
                lineHeight: 16,
                color: SupplierMatchSuggestionStyles.title,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.matchReason,
              style: appRegularStyle(
                fontSize: 13,
                lineHeight: 18,
                color: SupplierMatchSuggestionStyles.subtitle,
              ),
            ),
          ],
          if (item.healthBenefits.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'Health Benefits',
              style: appSemiBoldStyle(
                fontSize: 14,
                lineHeight: 16,
                color: SupplierMatchSuggestionStyles.title,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: item.healthBenefits
                  .map(
                    (String benefit) => _HighlightChip(
                      label: benefit,
                      backgroundColor:
                          SupplierMatchSuggestionStyles.successLight,
                      textColor: SupplierMatchSuggestionStyles.success,
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
          if (item.warnings.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'Warnings',
              style: appSemiBoldStyle(
                fontSize: 14,
                lineHeight: 16,
                color: SupplierMatchSuggestionStyles.title,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: item.warnings
                  .map(
                    (String warning) => _HighlightChip(
                      label: warning,
                      backgroundColor:
                          SupplierMatchSuggestionStyles.warningLight,
                      textColor: SupplierMatchSuggestionStyles.warning,
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            height: 46,
            child: ElevatedButton.icon(
              onPressed: onOpenProduct,
              style: ElevatedButton.styleFrom(
                backgroundColor: SupplierMatchSuggestionStyles.teal,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: Text(
                item.hasRedirectUrl ? 'Open Product' : 'No Link Available',
                style: appSemiBoldStyle(
                  fontSize: 14,
                  lineHeight: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductImagePlaceholder extends StatelessWidget {
  const _ProductImagePlaceholder({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 160,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[
            SupplierMatchSuggestionStyles.placeholderTop,
            SupplierMatchSuggestionStyles.placeholderBottom,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            color: Colors.white,
            size: 24,
          ),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: appBoldStyle(
              fontSize: 18,
              lineHeight: 22,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: SupplierMatchSuggestionStyles.chipBackground,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: appRegularStyle(
          fontSize: 11,
          lineHeight: 14,
          color: SupplierMatchSuggestionStyles.chipText,
        ),
      ),
    );
  }
}

class _HighlightChip extends StatelessWidget {
  const _HighlightChip({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: appMediumStyle(
          fontSize: 11,
          lineHeight: 14,
          color: textColor,
        ),
      ),
    );
  }
}
