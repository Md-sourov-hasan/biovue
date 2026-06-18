import 'package:flutter/material.dart';

import 'package:biovue/core/utils/constants/colors.dart';

class AppShimmer extends StatefulWidget {
  const AppShimmer({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1400),
    this.widthFactor = 1.0,
    this.alignment = Alignment.center,
  });

  final Widget child;
  final Duration duration;
  final double widthFactor;
  final Alignment alignment;

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double rawFactor = widget.widthFactor;
        final double factor = rawFactor.isFinite ? rawFactor : 1.0;
        final double clampedFactor = factor <= 0 ? 1.0 : (factor > 1 ? 1.0 : factor);
        final Widget shimmer = AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final double shift = _controller.value * 2 - 1;
            return ShaderMask(
              shaderCallback: (bounds) {
                return LinearGradient(
                  begin: Alignment(-1.0 - shift, -0.3),
                  end: Alignment(1.0 - shift, 0.3),
                  colors: const [
                    AppColors.shimmerBase,
                    AppColors.shimmerHighlight,
                    AppColors.shimmerBase,
                  ],
                  stops: const [0.1, 0.5, 0.9],
                ).createShader(bounds);
              },
              blendMode: BlendMode.srcATop,
              child: child,
            );
          },
          child: widget.child,
        );

        final bool hasFiniteWidth =
            constraints.hasBoundedWidth && constraints.maxWidth.isFinite;
        if (!hasFiniteWidth || constraints.maxWidth <= 0) {
          return shimmer;
        }

        final double width = constraints.maxWidth * clampedFactor;
        return Align(
          alignment: widget.alignment,
          child: SizedBox(width: width, child: shimmer),
        );
      },
    );
  }
}
