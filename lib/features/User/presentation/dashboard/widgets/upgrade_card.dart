import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:flutter/material.dart';

class UpgradeCard extends StatelessWidget {
  const UpgradeCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF2F8FB1), Color(0xFF6E45D8)],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            'Ready to level up?',
            style: appBoldStyle(
              fontSize: 16,
              lineHeight: 22,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Upgrade to premium for advanced AI insights',
            style: appRegularStyle(
              fontSize: 14,
              lineHeight: 18,
              color: const Color(0xFFE4EAF8),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: onTap,
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF2A61EB),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text(
                'Upgrade Now',
                style: appMediumStyle(
                  fontSize: 14,
                  lineHeight: 18,
                  color: const Color(0xFF2A61EB),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
