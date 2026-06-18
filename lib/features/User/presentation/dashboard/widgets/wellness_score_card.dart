import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';

class WellnessScoreCard extends StatelessWidget {
  const WellnessScoreCard({
    super.key,
    required this.score,
    required this.maxScore,
    required this.trend,
  });

  final double score;
  final double maxScore;
  final String trend;

  @override
  Widget build(BuildContext context) {
    debugPrint(
        '\x1B[94m💙 [WellnessScoreCard Build] \x1B[92mScore: ${score.toInt()}/${maxScore.toInt()} \x1B[93m| Trend: $trend\x1B[0m');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD7E6FF)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WELLNESS SCORE',
                  style: appMediumStyle(
                    fontSize: 13,
                    lineHeight: 16,
                    color: const Color(0xFF7A8598),
                  ),
                ),
                const SizedBox(height: 6),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: score.toInt().toString(),
                        style: appSemiBoldStyle(
                          fontSize: 24,
                          lineHeight: 30,
                          color: const Color(0xFF192231),
                        ),
                      ),
                      TextSpan(
                        text: '/${maxScore.toInt()}',
                        style: appSemiBoldStyle(
                          fontSize: 24,
                          lineHeight: 30,
                          color: const Color(0xFF7A8598),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  trend,
                  style: appMediumStyle(
                    fontSize: 13,
                    lineHeight: 16,
                    color: const Color(0xFF1DAF58),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 84,
            width: 84,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const SizedBox(
                  height: 84,
                  width: 84,
                  child: CircularProgressIndicator(
                    value: 1,
                    strokeWidth: 4,
                    color: Color(0xFFA8C1EA),
                  ),
                ),
                Transform.rotate(
                  angle: -1.5708,
                  child: SizedBox(
                    height: 84,
                    width: 84,
                    child: CircularProgressIndicator(
                      value: maxScore <= 0
                          ? 0
                          : (score / maxScore).clamp(0.0, 1.0),
                      strokeWidth: 4,
                      color: const Color(0xFF3D7EF8),
                      backgroundColor: Colors.transparent,
                    ),
                  ),
                ),
                Image.asset(
                  'assets/icons/dashboard_icon.png',
                  height: 40,
                  width: 40,
                  color: const Color(0xFF3D7EF8),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
