import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:flutter/material.dart';

class SettingsDeviceTile extends StatelessWidget {
  const SettingsDeviceTile({
    super.key,
    required this.name,
    required this.subtitle,
    required this.isConnected,
    required this.onTap,
  });

  final String name;
  final String subtitle;
  final bool isConnected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.smartphone_outlined,
          color: Color(0xFF7A8798),
          size: 18,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: appSemiBoldStyle(
                  fontSize: 17 / 1.2,
                  lineHeight: 17,
                  color: const Color(0xFF253041),
                ),
              ),
              const SizedBox(height: 1),
              Text(
                subtitle,
                style: appRegularStyle(
                  fontSize: 12,
                  lineHeight: 14,
                  color: isConnected
                      ? const Color(0xFF05A8D0)
                      : const Color(0xFF6F7D8F),
                ),
              ),
            ],
          ),
        ),
        InkWell(
          onTap: onTap,
          child: Text(
            isConnected ? 'Disconnect' : 'Connect',
            style: appMediumStyle(
              fontSize: 13,
              lineHeight: 16,
              color: isConnected
                  ? const Color(0xFF3B4655)
                  : const Color(0xFF00A9DA),
            ),
          ),
        ),
      ],
    );
  }
}
