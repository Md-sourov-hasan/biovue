import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VisualizeController extends GetxController
    with GetSingleTickerProviderStateMixin {
  // ─── Reactive state ────────────────────────────────────────────────
  final RxDouble sliderValue = 0.0.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isToday = true.obs;
  final RxDouble imageOpacity = 1.0.obs;
  final RxBool showScanEffect = false.obs;

  // ─── Slider animation ──────────────────────────────────────────────
  late AnimationController _sliderAnimController;
  late Animation<double> _sliderAnimation;

  // ─── Labels ────────────────────────────────────────────────────────
  String get leftLabel => 'Today';
  String get rightLabel => '1 Year Later';
  String get badgeLabel => isToday.value ? 'Today' : '1 year later';
  String get currentImage => isToday.value
      ? 'assets/images/visualizeone.png'
      : 'assets/images/visualizetwo.png';
  String get projectionQuote =>
      '"Your personalized projections will show how\nlifestyle choices affect your future self"';

  // ─── Lifecycle ─────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();

    // Slow, smooth slider animation — 2.2 seconds total
    _sliderAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _sliderAnimation = CurvedAnimation(
      parent: _sliderAnimController,
      curve: Curves.easeInOutCubic, // smooth acceleration + deceleration
    );

    _sliderAnimation.addListener(() {
      sliderValue.value = _sliderAnimation.value;
    });

    // Start after screen has fully settled
    Future.delayed(const Duration(milliseconds: 1000), _playIntroOnce);
  }

  // ─── One-time cinematic intro: Today → 1 Year Later ───────────────
  Future<void> _playIntroOnce() async {
    // 1. Begin slider animation (runs for 2200ms total)
    _sliderAnimController.reset();
    _sliderAnimController.forward();

    // 2. Wait a moment then trigger the scan overlay
    await Future.delayed(const Duration(milliseconds: 600));
    showScanEffect.value = true;

    // 3. Slowly fade the image out
    imageOpacity.value = 0.0;

    // 4. Hold the blank frame briefly for effect
    await Future.delayed(const Duration(milliseconds: 700));

    // 5. Swap to "1 Year Later" image
    isToday.value = false;

    // 6. Slowly fade the new image back in
    imageOpacity.value = 1.0;

    // 7. Hold scan effect a little longer for drama
    await Future.delayed(const Duration(milliseconds: 800));

    // 8. Dismiss scan overlay — done
    showScanEffect.value = false;
  }

  // ─── Manual slider drag ────────────────────────────────────────────
  void onSliderChanged(double value) {
    sliderValue.value = value;
    isToday.value = value < 0.5;
  }

  // ─── CTA ───────────────────────────────────────────────────────────
  Future<void> onCreateProjection() async {
    if (isSubmitting.value) return;
    isSubmitting.value = true;
    try {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          Get.offAndToNamed(AppRoute.getCompleteProfileScreen());
        } catch (navError) {}
      });
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    _sliderAnimController.dispose();
    super.onClose();
  }
}
