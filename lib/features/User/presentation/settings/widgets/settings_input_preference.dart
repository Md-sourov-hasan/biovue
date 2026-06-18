import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:flutter/material.dart';

class SettingsInputPreference extends StatelessWidget {
  const SettingsInputPreference({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'DATA INPUT PREFERENCE',
          style: appSemiBoldStyle(
            fontSize: 12,
            lineHeight: 14,
            color: const Color(0xFF7A8698),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            ...options.asMap().entries.map((entry) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: entry.key == options.length - 1 ? 0 : 8,
                  ),
                  child: _Item(
                    label: entry.value,
                    isActive: selectedIndex == entry.key,
                    onTap: () => onChanged(entry.key),
                  ),
                ),
              );
            }),
          ],
        ),
      ],
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFE5F8FD) : const Color(0xFFF7F8FA),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive ? const Color(0xFF00B2DD) : const Color(0xFFD7DEE7),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: appMediumStyle(
            fontSize: 13,
            lineHeight: 16,
            color: isActive ? const Color(0xFF049DCC) : const Color(0xFF505D6D),
          ),
        ),
      ),
    );
  }
}
