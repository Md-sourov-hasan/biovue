import 'package:biovue/core/core.dart';
import 'package:flutter/material.dart';

class SettingsNotificationTile extends StatelessWidget {
  const SettingsNotificationTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: appSemiBoldStyle(
                  fontSize: 18 / 1.2,
                  lineHeight: 17,
                  color: const Color(0xFF253041),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                style: appRegularStyle(
                  fontSize: 12,
                  lineHeight: 14,
                  color: AppColors.uiRowText,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,

          inactiveThumbColor: Colors.white,
          activeTrackColor: const Color(0xFF12ADD0),
          inactiveTrackColor: const Color(0xFFC7CED8),
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          splashRadius: 0,
          overlayColor: WidgetStateProperty.all(Colors.transparent),
          // Remove the default border on the track that appears in some themes
          trackOutlineColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const Color(0xFF12ADD0);
            }
            return const Color(0xFFC7CED8);
          }),
        ),
      ],
    );
  }
}
