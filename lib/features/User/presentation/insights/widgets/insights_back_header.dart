import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:flutter/material.dart';

class InsightsBackHeader extends StatelessWidget
    implements PreferredSizeWidget {
  const InsightsBackHeader({
    super.key,
    required this.onBack,
  });

  final VoidCallback onBack;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leadingWidth: 42,
      titleSpacing: 0,
      automaticallyImplyLeading: false,
      title: InkWell(
        onTap: onBack,
        borderRadius: BorderRadius.circular(10),
        child: Row(
          children: [
            const Icon(
              Icons.arrow_back,
              size: 18,
              color: Color(0xFF4A5565),
            ),
            const SizedBox(width: 6),
            Text(
              'Back to Dashboard',
              style: appMediumStyle(
                fontSize: 13,
                lineHeight: 16,
                color: const Color(0xFF4A5565),
              ),
            ),
          ],
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(
          height: 1,
          color: const Color(0xFF7B8794).withValues(alpha: 0.22),
        ),
      ),
    );
  }
}
