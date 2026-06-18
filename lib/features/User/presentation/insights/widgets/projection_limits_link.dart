import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:flutter/material.dart';

class ProjectionLimitsLink extends StatelessWidget {
  const ProjectionLimitsLink({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: onTap,
          child: Text(
            'View Remain Projection Limits',
            style: appMediumStyle(
              fontSize: 14,
              lineHeight: 18,
              color: const Color(0xFF2A333F),
            ).copyWith(
          
              decorationColor: const Color(0xFF2A333F),
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onTap,
          child: const Icon(
            Icons.info_outline,
            size: 22,
            color: Color(0xFF5E6B7C),
          ),
        ),
      ],
    );
  }
}
