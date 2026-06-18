import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/supplier_match_suggestion/model/supplier_match_suggestion_model.dart';
import 'package:biovue/features/supplier_match_suggestion/widgets/supplier_match_suggestion_styles.dart';
import 'package:flutter/material.dart';

class SupplierMatchSuggestionHeader extends StatelessWidget {
  const SupplierMatchSuggestionHeader({
    super.key,
    required this.client,
    required this.onClose,
  });

  final SupplierMatchSuggestionClientModel client;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            SupplierMatchSuggestionStyles.headerTop,
            SupplierMatchSuggestionStyles.headerBottom,
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    client.initials,
                    style: appBoldStyle(
                      fontSize: 18,
                      lineHeight: 20,
                      color: SupplierMatchSuggestionStyles.headerText,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: onClose,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints.tightFor(width: 30, height: 30),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: SupplierMatchSuggestionStyles.headerText,
                    size: 28,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              client.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: appBoldStyle(
                fontSize: 21,
                lineHeight: 24,
                color: SupplierMatchSuggestionStyles.headerText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              client.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: appRegularStyle(
                fontSize: 15,
                lineHeight: 18,
                color: SupplierMatchSuggestionStyles.headerText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
