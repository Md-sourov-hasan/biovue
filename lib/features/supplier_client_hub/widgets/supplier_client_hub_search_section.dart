import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/supplier_client_hub/widgets/supplier_client_hub_styles.dart';
import 'package:flutter/material.dart';

class SupplierClientHubSearchSection extends StatelessWidget {
  const SupplierClientHubSearchSection({
    super.key,
    required this.onChanged,
  });

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: SupplierClientHubStyles.introIconBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.groups_2_outlined,
                size: 24,
                color: SupplierClientHubStyles.introIcon,
              ),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recommended Clients',
                  style: appBoldStyle(
                    fontSize: 19,
                    lineHeight: 22,
                    color: SupplierClientHubStyles.title,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'AI-ranked product fit opportunities',
                  style: appRegularStyle(
                    fontSize: 13,
                    lineHeight: 16,
                    color: SupplierClientHubStyles.subtitle,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        TextField(
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: 'Search by name, goal, status or reason',
            hintStyle: appRegularStyle(
              fontSize: 12,
              lineHeight: 15,
              color: SupplierClientHubStyles.muted,
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: SupplierClientHubStyles.muted,
              size: 22,
            ),
            filled: true,
            fillColor: SupplierClientHubStyles.surface,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide:
                  const BorderSide(color: SupplierClientHubStyles.cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: SupplierClientHubStyles.button,
                width: 1.2,
              ),
            ),
          ),
          style: appRegularStyle(
            fontSize: 13,
            lineHeight: 16,
            color: SupplierClientHubStyles.title,
          ),
        ),
      ],
    );
  }
}
