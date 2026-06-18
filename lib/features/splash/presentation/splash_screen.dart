// ignore_for_file: deprecated_member_use

import 'dart:math' as math;
import 'package:biovue/features/splash/controllers/splash_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.onFinished});

  final VoidCallback? onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final SplashController c;

  // entrance + float
  late final AnimationController intro;
  late final Animation<double> fade;
  late final Animation<double> slideY;
  late final AnimationController floaty;

  @override
  void initState() {
    super.initState();

    c = SplashController(vsync: this);

    intro = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    fade = CurvedAnimation(parent: intro, curve: Curves.easeOut);
    slideY = Tween<double>(begin: 10, end: 0).animate(
      CurvedAnimation(parent: intro, curve: Curves.easeOutCubic),
    );

    floaty =
        AnimationController(vsync: this, duration: const Duration(seconds: 6))
          ..repeat();

    intro.forward();
    c.start(
      onDone: () async {
        if (!mounted) return;
        final decision = await c.getNextRoute();
        if (!mounted) return;
        Get.offNamed(decision.route, arguments: decision.arguments);
        widget.onFinished?.call();
      },
    );
  }

  @override
  void dispose() {
    c.dispose();
    intro.dispose();
    floaty.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF003366);
    const secondary = Color(0xFFA8E6CF);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);

    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  const Spacer(),

                  // Logo + Title block (fade + slide + float)
                  AnimatedBuilder(
                    animation: Listenable.merge([intro, floaty]),
                    builder: (_, __) {
                      final floatOffset =
                          math.sin(floaty.value * math.pi * 2) * -10;
                      return Opacity(
                        opacity: fade.value,
                        child: Transform.translate(
                          offset: Offset(0, slideY.value + floatOffset),
                          child: Column(
                            children: [
                              const SizedBox(height: 18),
                              Text(
                                'BioVue',
                                style: TextStyle(
                                  fontSize: 44,
                                  fontWeight: FontWeight.w800,
                                  fontStyle: FontStyle.italic,
                                  letterSpacing: -0.5,
                                  color: isDark ? Colors.white : primary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'DIGITAL WELLNESS',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 3.2,
                                  color: isDark
                                      ? secondary
                                      : primary.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const Spacer(),

                  const SizedBox(height: 14),
                  // Progress bar
                  SizedBox(
                    width: 220,
                    child: AnimatedBuilder(
                      animation: c.progress,
                      builder: (_, __) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: c.progress.value,
                            minHeight: 6,
                            backgroundColor: (isDark ? Colors.white : primary)
                                .withOpacity(0.12),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isDark ? secondary : primary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Footer trust row
                  Column(
                    children: [
                      Text(
                        'TRUSTED HEALTH INSIGHTS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.6,
                          color: (isDark ? Colors.white : primary)
                              .withOpacity(0.5),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shield_outlined,
                              size: 16,
                              color: (isDark ? Colors.white : primary)
                                  .withOpacity(0.3)),
                          const SizedBox(width: 16),
                          Icon(Icons.verified_outlined,
                              size: 16,
                              color: (isDark ? Colors.white : primary)
                                  .withOpacity(0.3)),
                          const SizedBox(width: 16),
                          Icon(Icons.lock_outline,
                              size: 16,
                              color: (isDark ? Colors.white : primary)
                                  .withOpacity(0.3)),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Bottom handle
                  Container(
                    width: 130,
                    height: 6,
                    decoration: BoxDecoration(
                      color:
                          (isDark ? Colors.white : primary).withOpacity(0.20),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
