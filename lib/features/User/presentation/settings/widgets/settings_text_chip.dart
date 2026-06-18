import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:flutter/material.dart';

class SettingsTextChip extends StatelessWidget {
  const SettingsTextChip({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFE5F8FD) : const Color(0xFFF7F8FA),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? const Color(0xFF00B2DD) : const Color(0xFFD7DEE7),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: appMediumStyle(
            fontSize: 13,
            lineHeight: 16,
            color: active ? const Color(0xFF049DCC) : const Color(0xFF505D6D),
          ),
        ),
      ),
    );
  }
}
