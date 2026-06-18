import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/supplier_client_hub/model/supplier_client_hub_model.dart';
import 'package:biovue/features/supplier_client_hub/widgets/supplier_client_hub_styles.dart';
import 'package:flutter/material.dart';

class SupplierClientHubClientCard extends StatelessWidget {
  const SupplierClientHubClientCard({
    super.key,
    required this.item,
    required this.onFindMatch,
  });

  final SupplierClientHubItemModel item;
  final VoidCallback onFindMatch;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SupplierClientHubStyles.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SupplierClientHubStyles.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: SupplierClientHubStyles.cardShadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: SupplierClientHubStyles.avatarBackground,
                ),
                alignment: Alignment.center,
                child: Text(
                  item.initials,
                  style: appSemiBoldStyle(
                    fontSize: 15,
                    lineHeight: 16,
                    color: SupplierClientHubStyles.avatarText,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.displayName,
                      style: appBoldStyle(
                        fontSize: 16,
                        lineHeight: 20,
                        color: SupplierClientHubStyles.title,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: appRegularStyle(
                        fontSize: 13,
                        lineHeight: 16,
                        color: SupplierClientHubStyles.subtitle,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _CardChip(label: item.priorityLabel),
              _CardChip(label: item.resolvedStatus),
              _CardChip(label: item.resolvedGoal),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.auto_awesome_outlined,
                size: 16,
                color: SupplierClientHubStyles.muted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.matchReason.isNotEmpty
                      ? item.matchReason
                      : item.activityLabel,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: appRegularStyle(
                    fontSize: 13,
                    lineHeight: 18,
                    color: SupplierClientHubStyles.subtitle,
                  ),
                ),
              ),
            ],
          ),
          if (item.healthConcernsLabel.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.favorite_border_rounded,
                  size: 16,
                  color: SupplierClientHubStyles.muted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.healthConcernsLabel,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: appRegularStyle(
                      fontSize: 12,
                      lineHeight: 16,
                      color: SupplierClientHubStyles.subtitle,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.timeline_rounded,
                size: 16,
                color: SupplierClientHubStyles.muted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.activityLabel,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: appRegularStyle(
                    fontSize: 12,
                    lineHeight: 16,
                    color: SupplierClientHubStyles.subtitle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: onFindMatch,
              style: ElevatedButton.styleFrom(
                backgroundColor: SupplierClientHubStyles.button,
                foregroundColor: SupplierClientHubStyles.buttonText,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.auto_awesome_outlined, size: 16),
              label: Text(
                'Find Match',
                style: appSemiBoldStyle(
                  fontSize: 14,
                  lineHeight: 18,
                  color: SupplierClientHubStyles.buttonText,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardChip extends StatelessWidget {
  const _CardChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: SupplierClientHubStyles.chipBackground,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: appMediumStyle(
          fontSize: 11,
          lineHeight: 13,
          color: SupplierClientHubStyles.chipText,
        ),
      ),
    );
  }
}
