import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/create_profile/visualize/controller/visualize_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class VisualizeScreen extends StatelessWidget {
  const VisualizeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<VisualizeController>()
        ? Get.find<VisualizeController>()
        : Get.put(VisualizeController());

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: 48.h),
                      const _SectionHeader(),
                      SizedBox(height: 20.h),
                      _PhotoCard(controller: controller),
                      SizedBox(height: 14.h),
                      _TimelineSlider(controller: controller),
                      SizedBox(height: 22.h),
                      _QuoteText(controller: controller),
                      SizedBox(height: 32.h),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w)
                  .copyWith(bottom: 28.h, top: 8.h),
              child: _CreateProjectionButton(controller: controller),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Section Header
// ─────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  const _SectionHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/icons/visual.png', width: 24.w, height: 24.w),
            SizedBox(width: 8.w),
            Text(
              'Visualize Your Future',
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryBlue,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Text(
          "See what's possible with BioVue",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.sp,
            color: AppColors.subtitleGrey,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Photo Card — fade swap + scan effect
// ─────────────────────────────────────────────
class _PhotoCard extends StatelessWidget {
  final VisualizeController controller;
  const _PhotoCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return ClipRRect(
        borderRadius: BorderRadius.circular(18.r),
        child: Stack(
          children: [
            // ── Image with AnimatedOpacity fade ──
            AnimatedOpacity(
              opacity: controller.imageOpacity.value,
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOut,
              child: SizedBox(
                width: double.infinity,
                height: 250.h,
                child: Image.asset(
                  controller.currentImage,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: double.infinity,
                    height: 250.h,
                    color: const Color(0xFF2C3040),
                    child: Icon(
                      Icons.person,
                      size: 80.sp,
                      color: Colors.white24,
                    ),
                  ),
                ),
              ),
            ),

            // ── Scan / editing overlay (shown during transition) ──
            if (controller.showScanEffect.value) _ScanOverlay(),

            // ── Badge slides left ↔ right + color changes ──
            AnimatedPositioned(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
              top: 16.h,
              left: controller.isToday.value ? 16.w : null,
              right: controller.isToday.value ? null : 16.w,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: controller.isToday.value
                      ? AppColors.badgeBg
                      : AppColors.primaryBlue,
                  borderRadius: BorderRadius.circular(30.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 10.r,
                      offset: Offset(0, 3.h),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!controller.isToday.value) ...[
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 14.r,
                        color: AppColors.scaffoldBg,
                      ),
                      SizedBox(width: 5.w),
                    ],
                    Text(
                      controller.badgeLabel,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: controller.isToday.value
                            ? AppColors.badgeText
                            : AppColors.scaffoldBg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

// ─────────────────────────────────────────────
// Scan overlay — AI editing effect
// ─────────────────────────────────────────────
class _ScanOverlay extends StatefulWidget {
  @override
  State<_ScanOverlay> createState() => _ScanOverlayState();
}

class _ScanOverlayState extends State<_ScanOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _line;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _line = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _line,
      builder: (_, __) => CustomPaint(
        painter: _ScanPainter(progress: _line.value),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                const Color(0xFF00ACC1).withOpacity(0.08 * _line.value),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScanPainter extends CustomPainter {
  final double progress;
  _ScanPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * progress;

    // Glowing scan line
    final linePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          const Color(0xFF00ACC1).withOpacity(0.9),
          Colors.white.withOpacity(0.6),
          const Color(0xFF00ACC1).withOpacity(0.9),
          Colors.transparent,
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, y - 1, size.width, 2))
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);

    // Tint above scan line
    final tintPaint = Paint()
      ..color = const Color(0xFF00ACC1).withOpacity(0.06)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, y), tintPaint);

    // Corner bracket markers
    final bracketPaint = Paint()
      ..color = const Color(0xFF00ACC1).withOpacity(0.7)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    const b = 18.0;
    const m = 8.0;
    // TL
    canvas.drawPath(
        Path()
          ..moveTo(m, m + b)
          ..lineTo(m, m)
          ..lineTo(m + b, m),
        bracketPaint);
    // TR
    canvas.drawPath(
        Path()
          ..moveTo(size.width - m - b, m)
          ..lineTo(size.width - m, m)
          ..lineTo(size.width - m, m + b),
        bracketPaint);
    // BL
    canvas.drawPath(
        Path()
          ..moveTo(m, size.height - m - b)
          ..lineTo(m, size.height - m)
          ..lineTo(m + b, size.height - m),
        bracketPaint);
    // BR
    canvas.drawPath(
        Path()
          ..moveTo(size.width - m - b, size.height - m)
          ..lineTo(size.width - m, size.height - m)
          ..lineTo(size.width - m, size.height - m - b),
        bracketPaint);
  }

  @override
  bool shouldRepaint(_ScanPainter old) => old.progress != progress;
}

// ─────────────────────────────────────────────
// Timeline Slider
// ─────────────────────────────────────────────
class _TimelineSlider extends StatelessWidget {
  final VisualizeController controller;
  const _TimelineSlider({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              controller.leftLabel,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryBlue,
              ),
            ),
            Text(
              controller.rightLabel,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.rightLabel,
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Obx(
          () => SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3.h,
              activeTrackColor: AppColors.primaryBlue,
              inactiveTrackColor: AppColors.sliderTrack,
              thumbColor: AppColors.sliderTrack,
              thumbShape: RoundSliderThumbShape(enabledThumbRadius: 0.r),
              overlayShape: RoundSliderOverlayShape(overlayRadius: 18.r),
              overlayColor: AppColors.primaryBlue.withOpacity(0.15),
            ),
            child: Slider(
              value: controller.sliderValue.value,
              min: 0,
              max: 1,
              onChanged: controller.onSliderChanged,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Quote Text
// ─────────────────────────────────────────────
class _QuoteText extends StatelessWidget {
  final VisualizeController controller;
  const _QuoteText({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Text(
        controller.projectionQuote,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 13.sp,
          fontStyle: FontStyle.italic,
          color: AppColors.quoteGrey,
          height: 1.55,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// CTA Button
// ─────────────────────────────────────────────
class _CreateProjectionButton extends StatelessWidget {
  final VisualizeController controller;
  const _CreateProjectionButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => GestureDetector(
        onTap: controller.isSubmitting.value
            ? null
            : controller.onCreateProjection,
        child: SizedBox(
          width: double.infinity,
          height: 58.h,
          child: Container(
            decoration: BoxDecoration(
              color: controller.isSubmitting.value
                  ? AppColors.teal.withOpacity(0.7)
                  : AppColors.teal,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  controller.isSubmitting.value
                      ? 'Creating...'
                      : 'Create My Projection!',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                    color: Colors.white,
                  ),
                ),
                if (!controller.isSubmitting.value) ...[
                  SizedBox(width: 8.w),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 20.sp,
                    color: Colors.white,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
