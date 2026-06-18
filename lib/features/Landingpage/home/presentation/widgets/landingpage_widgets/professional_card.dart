import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';


class ProfessionalCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String description;
  final VoidCallback onPrimaryTap;
  final VoidCallback onSecondaryTap;

  const ProfessionalCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.onPrimaryTap,
    required this.onSecondaryTap,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: GradientBorderPainter(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // --- TITLE SECTION ---
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF6B4DFF), // Vibrant purple
                fontSize: 24,
                fontWeight: FontWeight.bold,
                height: 1.1,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              subtitle,
              style: const TextStyle(
                color: Color(0xFF6B4DFF),
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // --- DESCRIPTION ---
            Text(
              description,
              style: const TextStyle(
                color: Color(0xFF78909C), // Slate grey for readability
                fontSize: 15,
                fontWeight: FontWeight.w400,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // --- PRIMARY BUTTON ---
            SizedBox(
              width: double.infinity,
              child: CustomAppButton(
                      radious: 8.sp,
                text: "Get Start for Free",
                onPressed: onPrimaryTap,
                fillColor: const Color(0xFF14949C),
                textColor: Colors.white,
                fontSize: 17,
              ),
            ),
            // const SizedBox(height: 16),

            // --- SECONDARY BUTTON ---
            // SizedBox(
            //   width: double.infinity,
            //   child: CustomAppButton(
            //     radious: 8.sp,
                
            //     text: "View Pricing",
            //     onPressed: onSecondaryTap,
            //     fillColor: Colors.white,
            //     textColor: const Color(0xFF1F2D2E),
            //     borderColor: AppColors.asentmintdart,
            //     suffixIcon: null,
            //     fontSize: 17,
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}

// --- CUSTOM GRADIENT BORDER PAINTER ---
class GradientBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..shader = const LinearGradient(
        begin: Alignment.topRight, // Start color here
        end: Alignment.bottomLeft, // And here
        colors: [
          Color(0x9914949C), // Top-Right: Low opacity teal
          Color(0x0014949C), // Middle: Transparent
          Color(0x0014949C), // Transition
          Color(0x9914949C), // Bottom-Left: Low opacity teal
        ],
        stops: [0.0, 0.3, 0.7, 1.0], // Controls where the fade happens
      ).createShader(rect);

    final rRect = RRect.fromRectAndRadius(rect, const Radius.circular(24));
    canvas.drawRRect(rRect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
