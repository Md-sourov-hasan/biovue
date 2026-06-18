import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:flutter/material.dart';

class ProjectionToggleSwitch extends StatelessWidget {
  const ProjectionToggleSwitch({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F2F3),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF1FAAA4)),
      ),
      child: Column(
        children: [
          _ProjectionTabButton(
            text: '5 - Year Porjection',
            selected: selectedIndex == 0,
            onTap: () => onChanged(0),
          ),
          const SizedBox(height: 8),
          _ProjectionTabButton(
            text: 'Current Projection',
            selected: selectedIndex == 1,
            onTap: () => onChanged(1),
          ),
        ],
      ),
    );
  }
}

class _ProjectionTabButton extends StatelessWidget {
  const _ProjectionTabButton({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF149A94) : const Color(0xFFE5EEF8),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFF6EA5FF)),
        ),
        child: Center(
          child: Text(
            text,
            style: appMediumStyle(
              fontSize: 17 / 1.3,
              lineHeight: 16,
              color: selected ? Colors.white : const Color(0xFF2D3B4E),
            ),
          ),
        ),
      ),
    );
  }
}
