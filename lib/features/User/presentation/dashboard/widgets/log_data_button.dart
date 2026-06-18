import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class LogDataButton extends StatelessWidget {
  const LogDataButton({
    super.key,
    required this.onPressed,
    this.isBusy = false,
  });

  final VoidCallback onPressed;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isBusy ? null : onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF15A7A5),
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2615A7A5),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isBusy ? Iconsax.refresh : Iconsax.chart_2,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                isBusy ? 'Connecting...' : "Log today's Data",
                style: appMediumStyle(
                  fontSize: 13,
                  lineHeight: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white,
                size: 13,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
