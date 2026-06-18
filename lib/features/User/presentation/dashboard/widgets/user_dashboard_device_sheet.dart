import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class UserDashboardDeviceSheet extends StatelessWidget {
  const UserDashboardDeviceSheet({
    super.key,
    required this.isBusy,
    required this.hasConnectedDevice,
    required this.connectionSummary,
    required this.onConnectFitbit,
    this.onRefreshFitbit,
    this.onDisconnectFitbit,
  });

  final bool isBusy;
  final bool hasConnectedDevice;
  final String connectionSummary;
  final Future<void> Function() onConnectFitbit;
  final Future<void> Function()? onRefreshFitbit;
  final VoidCallback? onDisconnectFitbit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFD7DFEA),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Connect device data',
              style: appBoldStyle(
                fontSize: 18,
                lineHeight: 24,
                color: const Color(0xFF1F2A39),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Choose a wearable source to bring health metrics into the dashboard.',
              style: appRegularStyle(
                fontSize: 13,
                lineHeight: 18,
                color: const Color(0xFF5B677A),
              ),
            ),
            const SizedBox(height: 18),
            _DeviceActionTile(
              icon: Iconsax.activity,
              title: 'Connect Fitbit',
              subtitle: hasConnectedDevice
                  ? 'Reconnect to refresh steps, sleep and heart rate from Fitbit.'
                  : 'Authorize Fitbit and load steps, sleep and heart rate.',
              chipLabel: hasConnectedDevice ? 'Connected' : 'Available',
              chipColor: hasConnectedDevice
                  ? const Color(0xFFE6F8F5)
                  : const Color(0xFFEAF1FF),
              chipTextColor: hasConnectedDevice
                  ? const Color(0xFF118A75)
                  : const Color(0xFF2468F5),
              onTap: isBusy ? null : onConnectFitbit,
            ),
            if (hasConnectedDevice && connectionSummary.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6FAFE),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFDCE7F3)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Iconsax.watch,
                      color: Color(0xFF2468F5),
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        connectionSummary,
                        style: appMediumStyle(
                          fontSize: 13,
                          lineHeight: 18,
                          color: const Color(0xFF304154),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (hasConnectedDevice) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isBusy ? null : onDisconnectFitbit,
                      icon: const Icon(Iconsax.close_circle, size: 16),
                      label: const Text('Disconnect'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: isBusy ? null : onRefreshFitbit,
                      icon: const Icon(Iconsax.refresh, size: 16),
                      label: const Text('Sync Again'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF15A7A5),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DeviceActionTile extends StatelessWidget {
  const _DeviceActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.chipLabel,
    required this.chipColor,
    required this.chipTextColor,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String chipLabel;
  final Color chipColor;
  final Color chipTextColor;
  final Future<void> Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF8FBFD),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap == null ? null : () => onTap!(),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFDDE7F1)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F8F6),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: const Color(0xFF15A7A5), size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: appSemiBoldStyle(
                              fontSize: 15,
                              lineHeight: 20,
                              color: const Color(0xFF1F2A39),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: chipColor,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            chipLabel,
                            style: appMediumStyle(
                              fontSize: 11,
                              lineHeight: 14,
                              color: chipTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: appRegularStyle(
                        fontSize: 13,
                        lineHeight: 18,
                        color: const Color(0xFF5B677A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
