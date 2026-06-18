import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';

class AiProjectionCard extends StatelessWidget {
  const AiProjectionCard({
    super.key,
    required this.onTapGenerate,
  });

  final VoidCallback onTapGenerate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.center, colors: [
          const Color(0xFFD7E6FF).withValues(alpha: 0.6),
          const Color(0xFFD7E6FF).withValues(alpha: 0.2),
          AppColors.primaryBackground,
        ]),
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD7E6FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AI-Powered Body Projections',
            style: appBoldStyle(
              fontSize: 18,
              lineHeight: 28,
              color: const Color(0xFF1E64F2),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Upload your photo and see your future body\ntransformation with AI projections',
            style: appRegularStyle(
              fontSize: 14,
              lineHeight: 20,
              color: const Color(0xFF5A667B),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: onTapGenerate,
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFF16A5A8),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(
                'Generate AI Body Projections ->',
                style: appMediumStyle(
                  fontSize: 14,
                  lineHeight: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF7FAFF),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: const Color(0xFFD8E5FB)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CURRENT GOAL',
                  style: appMediumStyle(
                    fontSize: 11,
                    lineHeight: 14,
                    color: const Color(0xFF7C8698),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Build Athletic Lean Mass',
                  style: appSemiBoldStyle(
                    fontSize: 16,
                    lineHeight: 18,
                    color: const Color(0xFF1E64F2),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
