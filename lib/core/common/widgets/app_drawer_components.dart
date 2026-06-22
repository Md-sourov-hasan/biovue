import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';

class AppDrawerHeaderCard extends StatelessWidget {
  const AppDrawerHeaderCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.logoAssetPath,
    required this.onClose,
    this.logoSize = 28,
    this.statusChild,
    this.onUpgradeTap,
  });

  final String title;
  final String subtitle;
  final String logoAssetPath;
  final double logoSize;
  final VoidCallback onClose;
  final Widget? statusChild;
  final VoidCallback? onUpgradeTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onUpgradeTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 15, 8, 15),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.uiBorder.withValues(alpha: 0.75),
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF5F4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.uiBorder.withValues(alpha: 0.9),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Image.asset(
                      logoAssetPath,
                      fit: BoxFit.contain,
                      height: logoSize,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              overflow: TextOverflow.ellipsis,
                              style: getTextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                lineHeight: 18,
                                color: const Color(0xFF1F2D2E),
                              ),
                            ),
                          ),
                          if (onUpgradeTap != null) ...[
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: onUpgradeTap,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF15A7A5),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.workspace_premium_rounded,
                                      color: Colors.white,
                                      size: 12.5,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Upgrade',
                                      style: getTextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        lineHeight: 13,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: getTextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          lineHeight: 15,
                          color: const Color(0xFF7A8793),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onClose,
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFF2F7F8),
                    foregroundColor: AppColors.textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
              ],
            ),
            if (statusChild != null) ...[
              const SizedBox(height: 8),
              GestureDetector(
                onTap:
                    () {}, // Consume tap to prevent triggering upgrade screen
                child: statusChild!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AppDrawerStatusCard extends StatelessWidget {
  const AppDrawerStatusCard({
    super.key,
    required this.creditsLabel,
    required this.expiryLabel,
    required this.isExpired,
    this.creditsCount,
    this.daysLeft,
    this.totalCycleDays,
  });

  final String creditsLabel;
  final int? creditsCount;
  final String expiryLabel;
  final int? daysLeft;
  final int? totalCycleDays;
  final bool isExpired;

  @override
  Widget build(BuildContext context) {
    final int? resolvedCreditsCount =
        creditsCount ?? _tryParseCreditsCount(creditsLabel);
    final int? resolvedDaysLeft = daysLeft ?? _tryParseDaysLeft(expiryLabel);
    final bool resolvedExpired = isExpired || _isExpiredLabel(expiryLabel);
    final _DrawerStatusTone expiryTone = _resolveExpiryToneFromValues(
      daysLeft: resolvedDaysLeft,
      totalCycleDays: totalCycleDays,
      hasExpired: resolvedExpired,
    );
    final _DrawerStatusTone creditsTone = _resolveCreditsToneFromValues(
      credits: resolvedCreditsCount,
      expiryTone: expiryTone,
      hasExpired: resolvedExpired,
    );
    final bool showAlertBorder = creditsTone == _DrawerStatusTone.alert ||
        expiryTone == _DrawerStatusTone.alert;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: showAlertBorder
              ? const Color(0xFFF7C4C8)
              : const Color(0xFFD8E4EE),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _AppDrawerStatusSegment(
              icon: Icons.info_outline_rounded,
              label: 'CREDITS',
              value: creditsLabel,
              isPrimary: true,
              tone: creditsTone,
            ),
          ),
          Container(
            width: 1,
            height: 34,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            color: const Color(0xFFE8EDF2),
          ),
          Expanded(
            child: _AppDrawerStatusSegment(
              icon: Icons.calendar_today_outlined,
              label: 'EXPIRES',
              value: expiryLabel,
              isPrimary: false,
              tone: expiryTone,
            ),
          ),
        ],
      ),
    );
  }

  _DrawerStatusTone _resolveCreditsToneFromValues({
    required int? credits,
    required _DrawerStatusTone expiryTone,
    required bool hasExpired,
  }) {
    if (credits == null) {
      return _DrawerStatusTone.neutral;
    }
    if (hasExpired) {
      return _DrawerStatusTone.alert;
    }
    if (credits > 1 && expiryTone != _DrawerStatusTone.alert) {
      return _DrawerStatusTone.success;
    }
    return _DrawerStatusTone.alert;
  }

  _DrawerStatusTone _resolveExpiryToneFromValues({
    required int? daysLeft,
    required int? totalCycleDays,
    required bool hasExpired,
  }) {
    if (hasExpired) {
      return _DrawerStatusTone.alert;
    }
    if (daysLeft == null) {
      return _DrawerStatusTone.neutral;
    }
    final int warningThreshold = _resolveWarningThreshold(totalCycleDays ?? 0);
    if (daysLeft <= warningThreshold) {
      return _DrawerStatusTone.alert;
    }
    return _DrawerStatusTone.success;
  }

  int _resolveWarningThreshold(int cycleDays) {
    if (cycleDays <= 0) {
      return 0;
    }
    if (cycleDays <= 7) {
      return 2;
    }
    if (cycleDays <= 31) {
      return 7;
    }
    if (cycleDays <= 186) {
      return 30;
    }
    return 60;
  }

  int? _tryParseCreditsCount(String value) {
    final RegExpMatch? match = RegExp(r'(\d+)').firstMatch(value);
    if (match == null) {
      return null;
    }
    return int.tryParse(match.group(1)!);
  }

  int? _tryParseDaysLeft(String value) {
    final String normalized = value.trim().toUpperCase();
    if (normalized.isEmpty || normalized == '--') {
      return null;
    }
    if (normalized == 'TODAY') {
      return 0;
    }
    if (normalized == 'EXPIRED') {
      return 0;
    }

    final RegExpMatch? match = RegExp(r'(\d+)').firstMatch(normalized);
    if (match == null) {
      return null;
    }
    return int.tryParse(match.group(1)!);
  }

  bool _isExpiredLabel(String value) {
    return value.trim().toUpperCase() == 'EXPIRED';
  }
}

enum _DrawerStatusTone {
  success,
  alert,
  neutral,
}

class _AppDrawerStatusSegment extends StatelessWidget {
  const _AppDrawerStatusSegment({
    required this.icon,
    required this.label,
    required this.value,
    required this.isPrimary,
    required this.tone,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isPrimary;
  final _DrawerStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final List<Color> gradientColors = _primaryGradientForTone(tone);
    final Color secondaryColor = _secondaryColorForTone(tone);
    final Color titleColor =
        isPrimary ? Colors.white.withValues(alpha: 0.88) : secondaryColor;
    final Color valueColor = isPrimary ? Colors.white : secondaryColor;

    return Container(
      // height: 48,
      padding: EdgeInsets.symmetric(
        horizontal: isPrimary ? 11 : 5,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        gradient: isPrimary
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              )
            : null,
        color: isPrimary ? null : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isPrimary
            ? [
                BoxShadow(
                  color: gradientColors.last.withValues(alpha: 0.18),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: valueColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: getTextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    lineHeight: 10,
                    color: titleColor,
                  ).copyWith(letterSpacing: 0.4),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: getTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    lineHeight: 16,
                    color: valueColor,
                  ),
                ),
              ],
            ),
          ),
          if (!isPrimary)
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: secondaryColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: secondaryColor.withValues(alpha: 0.24),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<Color> _primaryGradientForTone(_DrawerStatusTone tone) {
    switch (tone) {
      case _DrawerStatusTone.success:
        return const <Color>[
          Color(0xFF20C76C),
          Color(0xFF0F9D57),
        ];
      case _DrawerStatusTone.alert:
        return const <Color>[
          Color(0xFFFF4352),
          Color(0xFFE00018),
        ];
      case _DrawerStatusTone.neutral:
        return const <Color>[
          Color(0xFF98A2B3),
          Color(0xFF667085),
        ];
    }
  }

  Color _secondaryColorForTone(_DrawerStatusTone tone) {
    switch (tone) {
      case _DrawerStatusTone.success:
        return const Color(0xFF067647);
      case _DrawerStatusTone.alert:
        return const Color(0xFFD92D20);
      case _DrawerStatusTone.neutral:
        return const Color(0xFF667085);
    }
  }
}

class AppDrawerNavTile extends StatelessWidget {
  const AppDrawerNavTile({
    super.key,
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
    this.isLocked = false,
    this.activeColor = AppColors.subscriptionTitle,
  });

  final String label;
  final IconData icon;
  final bool isActive;
  final bool isLocked;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDimmed = isLocked && !isActive;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color:
                isActive ? activeColor.withValues(alpha: 0.14) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isActive
                  ? activeColor.withValues(alpha: 0.4)
                  : AppColors.uiBorder.withValues(alpha: 0.7),
            ),
          ),
          child: Opacity(
            opacity: isDimmed ? 0.52 : 1.0,
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: isActive
                        ? activeColor.withValues(alpha: 0.16)
                        : const Color(0xFFF2F6F8),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    icon,
                    size: 16,
                    color: isActive ? activeColor : AppColors.uiActionIcon,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: getTextStyle(
                      fontSize: 14,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                      lineHeight: 20,
                      color: isActive ? activeColor : AppColors.uiRowText,
                    ),
                  ),
                ),
                Icon(
                  isLocked
                      ? Icons.lock_outline_rounded
                      : Icons.chevron_right_rounded,
                  size: 18,
                  color: isActive
                      ? activeColor.withValues(alpha: 0.9)
                      : AppColors.uiActionIcon.withValues(alpha: 0.72),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AppDrawerUtilityTile extends StatelessWidget {
  const AppDrawerUtilityTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor = AppColors.uiActionIcon,
    this.textColor = AppColors.uiRowText,
  });

  final IconData icon;
  final String label;
  final Color iconColor;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
          child: Row(
            children: [
              Icon(icon, size: 17, color: iconColor),
              const SizedBox(width: 10),
              Text(
                label,
                style: getTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  lineHeight: 20,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
