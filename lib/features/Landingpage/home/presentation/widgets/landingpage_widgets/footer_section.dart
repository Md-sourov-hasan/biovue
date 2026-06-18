import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/icon_path.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

class FooterSection extends StatelessWidget {
  const FooterSection({super.key});

  static const List<_FooterSocialLink> _links = <_FooterSocialLink>[
    _FooterSocialLink(
      label: 'X',
      assetPath: IconPath.twitter,
      url: 'https://x.com/biovuedw?s=21',
      backgroundColor: AppColors.uiSurface,
    ),
    _FooterSocialLink(
      label: 'TikTok',
      assetPath: IconPath.tiktok,
      url: 'https://www.tiktok.com/@biovue.digital.we?_r=1&_t=ZN-94xdSHaY0pi',
      backgroundColor: AppColors.uiSurface,
    ),
    _FooterSocialLink(
      label: 'Facebook',
      assetPath: IconPath.facebook,
      url: 'https://www.facebook.com/share/1DkAYaFVRH/?mibextid=wwXIfr',
      backgroundColor: AppColors.uiSurface,
    ),
    _FooterSocialLink(
      label: 'Instagram',
      assetPath: IconPath.instagram,
      url:
          'https://www.instagram.com/biovuedigitalwellness?igsh=MW9nMGxhNmFpMmxlOQ%3D%3D&utm_source=qr',
      backgroundColor: AppColors.uiSurface,
    ),
    _FooterSocialLink(
      label: 'LinkedIn',
      assetPath: IconPath.linkedin,
      url:
          'https://www.linkedin.com/in/biovue-digital-wellness%E2%84%A2-30a083391?utm_source=share&utm_campaign=share_via&utm_content=profile&utm_medium=ios_app',
      backgroundColor: AppColors.uiSurface,
    ),
    _FooterSocialLink(
      label: 'YouTube',
      assetPath: IconPath.youtube,
      url: 'https://youtube.com/@biovuedigitalwellness?si=D7r18OL89lVnDMMb',
      backgroundColor: AppColors.uiSurface,
    ),
  ];

  Future<void> _openLink(BuildContext context, String url) async {
    final Uri uri = Uri.parse(url);
    final bool launched =
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (launched) {
      return;
    }

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('We could not open this link right now.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Divider(
          height: 1,
          color: AppColors.uiBorder.withValues(alpha: 0.75),
        ),
        SizedBox(height: 18.sp),
        Text(
          'Follow BioVue Digital Wellness',
          textAlign: TextAlign.center,
          style: appSemiBoldStyle(
            fontSize: 15,
            lineHeight: 20,
            color: AppColors.uiBody,
          ),
        ),
        SizedBox(height: 6.sp),
        Text(
          'Tap an icon to open our official page.',
          textAlign: TextAlign.center,
          style: appRegularStyle(
            fontSize: 12.5,
            lineHeight: 18,
            color: AppColors.uiSubtitle,
          ),
        ),
        SizedBox(height: 14.sp),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: _links.map((link) {
            return _FooterSocialChip(
              link: link,
              onTap: () => _openLink(context, link.url),
            );
          }).toList(growable: false),
        ),
        SizedBox(height: 18.sp),
        Text(
          '© 2026 BioVue Digital Wellness',
          textAlign: TextAlign.center,
          style: getTextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            lineHeight: 16,
            color: AppColors.uiSubtitle,
          ),
        ),
        SizedBox(height: 4.sp),
        Text(
          'All rights reserved.',
          textAlign: TextAlign.center,
          style: appRegularStyle(
            fontSize: 11.5,
            lineHeight: 16,
            color: AppColors.uiMuted,
          ),
        ),
      ],
    );
  }
}

class _FooterSocialChip extends StatelessWidget {
  const _FooterSocialChip({
    required this.link,
    required this.onTap,
  });

  final _FooterSocialLink link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Ink(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: AppColors.primaryBackground,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.uiBorder),
          boxShadow: [
            BoxShadow(
              color: AppColors.uiCardShadow,
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: link.backgroundColor,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Image.asset(
              link.assetPath,
              width: 18,
              height: 18,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterSocialLink {
  const _FooterSocialLink({
    required this.label,
    required this.assetPath,
    required this.url,
    required this.backgroundColor,
  });

  final String label;
  final String assetPath;
  final String url;
  final Color backgroundColor;
}
