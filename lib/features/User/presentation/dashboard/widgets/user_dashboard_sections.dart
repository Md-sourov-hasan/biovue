import 'package:flutter/material.dart';
import 'package:biovue/core/common/styles/global_text_style.dart';

class DashboardSectionTitle extends StatelessWidget {
  const DashboardSectionTitle({
    super.key,
    required this.title,
    this.actionText,
    this.onActionTap,
  });

  final String title;
  final String? actionText;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: appBoldStyle(
              fontSize: 18,
              lineHeight: 26,
              color: const Color(0xFF222E3A),
            ),
          ),
        ),
        if (actionText != null)
          InkWell(
            onTap: onActionTap,
            child: Text(
              actionText!,
              style: appMediumStyle(
                fontSize: 14,
                lineHeight: 20,
                color: const Color(0xFF119DD0),
              ),
            ),
          ),
      ],
    );
  }
}

class DashboardWelcomeHeader extends StatelessWidget {
  const DashboardWelcomeHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: appBoldStyle(
            fontSize: 20,
            lineHeight: 34,
            color: const Color(0xFF273241),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: appRegularStyle(
            fontSize: 14,
            lineHeight: 20,
            color: const Color(0xFF5B677A),
          ),
        ),
      ],
    );
  }
}

class TrendTabs extends StatelessWidget {
  const TrendTabs({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    const tabs = ['Weekly', 'Monthly', 'Last 3 months'];
    return Row(
      children: List.generate(tabs.length, (index) {
        final selected = index == selectedIndex;
        return GestureDetector(
          onTap: () => onChanged(index),
          child: Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFF2464EA) : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFD5DEE9)),
            ),
            child: Text(
              tabs[index],
              style: appMediumStyle(
                fontSize: 13,
                lineHeight: 16,
                color: selected ? Colors.white : const Color(0xFF4D5A6D),
              ),
            ),
          ),
        );
      }),
    );
  }
}
