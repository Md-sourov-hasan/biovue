import 'package:flutter/material.dart';

import 'package:biovue/core/utils/constants/colors.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum SubscriptionFeatureState {
  included,
  locked,
  excluded,
  highlight,
}

class SubscriptionFeature {
  final String text;
  final SubscriptionFeatureState state;
  final IconData? iconOverride;

  const SubscriptionFeature({
    required this.text,
    this.state = SubscriptionFeatureState.included,
    this.iconOverride,
  });
}

class SubscriptionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String price;
  final String period;
  final String? billingNote;
  final String? trialNote;
  final String description;
  final List<SubscriptionFeature> features;
  final String buttonText;
  final VoidCallback onButtonPressed;
  final bool isLoading;
  final String? footnote;
  final Color? accentColor;
  final Color? buttonColor;
  final Color? buttonTextColor;

  const SubscriptionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.price,
    required this.period,
    this.billingNote,
    this.trialNote,
    required this.description,
    required this.features,
    required this.buttonText,
    required this.onButtonPressed,
    this.isLoading = false,
    this.footnote,
    this.accentColor,
    this.buttonColor,
    this.buttonTextColor,
  });

  @override
  Widget build(BuildContext context) {
    final Color resolvedAccent = accentColor ?? AppColors.subscriptionTitle;
    final Color resolvedButtonColor =
        buttonColor ?? AppColors.subscriptionButton;
    final Color resolvedButtonTextColor =
        buttonTextColor ?? AppColors.subscriptionButtonText;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.subscriptionBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: resolvedAccent,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                style: const TextStyle(
                  color: AppColors.subscriptionBodyText,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 8),
            if (subtitle != null) ...[
              const Divider(color: AppColors.subscriptionDivider, height: 1),
              const SizedBox(height: 8),
            ],
            RichText(
              text: TextSpan(
                style: const TextStyle(color: AppColors.subscriptionPrice),
                children: [
                  TextSpan(
                    text: price,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (period.isNotEmpty)
                    TextSpan(
                      text: " $period",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.subscriptionMutedText,
                      ),
                    ),
                ],
              ),
            ),
            if (billingNote != null) ...[
              const SizedBox(height: 6),
              Text(
                billingNote!,
                style: const TextStyle(
                  color: AppColors.subscriptionMutedText,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            if (trialNote != null) ...[
              const SizedBox(height: 6),
              Text(
                trialNote!,
                style: const TextStyle(
                  color: AppColors.subscriptionTrialNote,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 12),
            const Divider(color: AppColors.subscriptionDivider, height: 1),
            const SizedBox(height: 12),
            if (description.isNotEmpty) ...[
              Text(
                description,
                style: const TextStyle(
                  color: AppColors.subscriptionBodyText,
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
            ],
            ...features.map(_buildFeatureRow),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : onButtonPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: resolvedButtonColor,
                  foregroundColor: resolvedButtonTextColor,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        buttonText,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
              ),
            ),
            if (footnote != null) ...[
              const SizedBox(height: 10),
              Center(
                child: Text(
                  footnote!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.subscriptionMutedText,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureRow(SubscriptionFeature feature) {
    final bool isExcluded = feature.state == SubscriptionFeatureState.excluded;
    final bool isLocked = feature.state == SubscriptionFeatureState.locked;
    final bool isHighlight = feature.state == SubscriptionFeatureState.highlight;

    final Color iconColor;
    final Color? iconBackground;
    IconData iconData;

    if (feature.iconOverride != null) {
      iconData = feature.iconOverride!;
    } else if (isHighlight) {
      iconData = Icons.bolt;
    } else if (isLocked) {
      iconData = LucideIcons.lock;
    } else if (isExcluded) {
      iconData = Icons.close;
    } else {
      iconData = Icons.check;
    }

    if (isHighlight) {
      iconColor = AppColors.subscriptionHighlightIcon;
      iconBackground = null;
    } else if (isLocked) {
      iconColor = AppColors.subscriptionLockedIcon;
      iconBackground = AppColors.subscriptionLockedBackground;
    } else if (isExcluded) {
      iconColor = AppColors.subscriptionExcludedIcon;
      iconBackground = null;
    } else {
      iconColor = AppColors.subscriptionCheckIcon;
      iconBackground = AppColors.subscriptionCheckBackground;
    }

    final TextStyle textStyle = TextStyle(
      color: isExcluded
          ? AppColors.subscriptionExcludedText
          : AppColors.subscriptionBodyText,
      fontSize: 13,
      fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w500,
      decoration: isExcluded ? TextDecoration.lineThrough : TextDecoration.none,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (iconBackground != null)
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: iconBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(iconData, size: 14, color: iconColor),
            )
          else
            Icon(iconData, size: 18, color: iconColor),
          const SizedBox(width: 10),
          Expanded(child: Text(feature.text, style: textStyle)),
        ],
      ),
    );
  }
}
