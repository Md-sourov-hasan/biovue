import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/supplier_match_suggestion/widgets/supplier_match_suggestion_styles.dart';
import 'package:flutter/material.dart';

class SupplierMatchSuggestionSectionHeader extends StatelessWidget {
  const SupplierMatchSuggestionSectionHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.auto_awesome_outlined,
          color: SupplierMatchSuggestionStyles.teal,
          size: 24,
        ),
        const SizedBox(width: 10),
        Text(
          'Matched Products',
          style: appBoldStyle(
            fontSize: 20,
            lineHeight: 24,
            color: SupplierMatchSuggestionStyles.title,
          ),
        ),
      ],
    );
  }
}
