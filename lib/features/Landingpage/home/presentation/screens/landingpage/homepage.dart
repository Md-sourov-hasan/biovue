import 'package:biovue/core/common/faq/presentation/faq_screen.dart';
import 'package:biovue/core/common/widgets/app_cached_network_image.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/core/utils/constants/icon_path.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../controllers/landing_page_controller.dart';

class Homepage extends StatelessWidget {
  const Homepage({super.key});

  static const List<_FeatureData> _features = <_FeatureData>[
    _FeatureData(
      icon: Icons.camera_alt_outlined,
      title: 'AI Photo Analysis',
      description:
          'Upload your photo and let AI analyze your current body composition and health markers.',
      accent: Color(0xFF4A7DE8),
    ),
    _FeatureData(
      icon: Icons.trending_up_rounded,
      title: 'Future Projections',
      description:
          'See AI-generated images of your future body based on lifestyle choices.',
      accent: Color(0xFF8B5CF6),
    ),
    _FeatureData(
      icon: Icons.favorite_border,
      title: 'Health Insights',
      description:
          'Get personalized recommendations based on your health profile, lifestyle, and goals.',
      accent: Color(0xFF00BFA6),
    ),
    _FeatureData(
      icon: Icons.insights_outlined,
      title: 'Smart Analytics',
      description:
          'Track your progress with detailed charts and metrics that adapt to your journey.',
      accent: Color(0xFFE879F9),
    ),
    _FeatureData(
      icon: Icons.shield_outlined,
      title: 'Risk Assessment',
      description:
          'Understand potential health risks and get evidence-based guidance to mitigate them.',
      accent: Color(0xFFFFA726),
    ),
    _FeatureData(
      icon: Icons.flash_on_outlined,
      title: 'Instant Results',
      description:
          'Get immediate feedback and projections powered by advanced AI technology.',
      accent: Color(0xFF29B6F6),
    ),
  ];

  static const List<_HowItWorksData> _steps = <_HowItWorksData>[
    _HowItWorksData(
      icon: Icons.person_outline,
      title: 'Complete Your Profile',
      subtitle:
          'Share your health information, lifestyle habits, and wellness goals with our secure platform',
    ),
    _HowItWorksData(
      icon: Icons.camera_alt_outlined,
      title: 'Upload your Photo',
      subtitle:
          'Take or upload and let our AI analyze your current body composition.',
    ),
    _HowItWorksData(
      icon: Icons.auto_awesome_outlined,
      title: 'Get Your Projections',
      subtitle:
          'Receive AI-generated future body projections and personalized health recommendations.',
    ),
  ];

  static const List<_SocialLink> _socialLinks = <_SocialLink>[
    _SocialLink(
      asset: IconPath.youtube,
      label: 'YouTube',
      url: 'https://youtube.com/@biovuedigitalwellness?si=D7r18OL89lVnDMMb',
    ),
    _SocialLink(
      asset: IconPath.twitter,
      label: 'X',
      url: 'https://x.com/biovuedw?s=21',
    ),
    _SocialLink(
      asset: IconPath.facebook,
      label: 'Facebook',
      url: 'https://www.facebook.com/share/1DkAYaFVRH/?mibextid=wwXIfr',
    ),
    _SocialLink(
      asset: IconPath.linkedin,
      label: 'LinkedIn',
      url:
          'https://www.linkedin.com/in/biovue-digital-wellness%E2%84%A2-30a083391?utm_source=share&utm_campaign=share_via&utm_content=profile&utm_medium=ios_app',
    ),
    _SocialLink(
      asset: IconPath.instagram,
      label: 'Instagram',
      url:
          'https://www.instagram.com/biovuedigitalwellness?igsh=MW9nMGxhNmFpMmxlOQ%3D%3D&utm_source=qr',
    ),
    _SocialLink(
      asset: IconPath.tiktok,
      label: 'TikTok',
      url: 'https://www.tiktok.com/@biovue.digital.we?_r=1&_t=ZN-94xdSHaY0pi',
    ),
  ];

  LandingPageController _resolveController() {
    if (Get.isRegistered<LandingPageController>()) {
      return Get.find<LandingPageController>();
    }
    return Get.put(LandingPageController());
  }

  Future<void> _openExternalLink(BuildContext context, String url) async {
    final Uri uri = Uri.parse(url);
    final bool launched =
        await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (launched) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('We could not open this link right now.')),
    );
  }

  void _openPlansSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose a plan',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1F2D2E),
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'Pick how you will use BioVue. You can upgrade anytime.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF6B7A7B),
                      height: 1.45,
                    ),
              ),
              const SizedBox(height: 14),
              _PlanTile(
                icon: Icons.person_outline,
                title: 'For Individual',
                subtitle: 'For personal wellness tracking.',
                onTap: () {
                  Navigator.of(context).pop();
                  Get.toNamed(AppRoute.pricinglist, arguments: 'individual');
                },
              ),
              const SizedBox(height: 10),
              _PlanTile(
                icon: Icons.workspace_premium_outlined,
                title: 'For Professional',
                subtitle: 'For coaches and practitioners.',
                onTap: () {
                  Navigator.of(context).pop();
                  Get.toNamed(AppRoute.pricinglist, arguments: 'professional');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _openFaqSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      clipBehavior: Clip.antiAlias,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.9,
          child: const ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            child: FaqScreen(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final LandingPageController controller = _resolveController();
    controller.configureFeatureAutoScroll(totalFeatures: _features.length);
    final double width = MediaQuery.sizeOf(context).width;
    final bool isTablet = width >= 700;
    final double horizontalPadding =
        isTablet ? _rw(5.4, min: 24, max: 56) : _rw(4.6, min: 16, max: 20);

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF6FCFB), Color(0xFFEFF7F6)],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _HomepageTopBar(
                  isTablet: isTablet,
                  horizontalPadding: horizontalPadding,
                  onFaqTap: () => _openFaqSheet(context),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  _rh(1.2, min: 10, max: 16), // increased top gap under topbar
                  horizontalPadding,
                  _rh(12.0,
                      min: 96, max: 128), // increased bottom breathing room
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    <Widget>[
                      _HomepageMainContent(
                        isTablet: isTablet,
                        controller: controller,
                        features: _features,
                        steps: _steps,
                        socialLinks: _socialLinks,
                        onViewPricing: () => _openPlansSheet(context),
                        onOpenExternalLink: (String url) =>
                            _openExternalLink(context, url),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomepageTopBar extends StatelessWidget {
  const _HomepageTopBar({
    required this.isTablet,
    required this.horizontalPadding,
    required this.onFaqTap,
  });

  final bool isTablet;
  final double horizontalPadding;
  final VoidCallback onFaqTap;

  @override
  Widget build(BuildContext context) {
    final double barHeight =
        isTablet ? _rh(6.7, min: 50, max: 58) : _rh(6.2, min: 46, max: 52);
    final double logoHeight =
        isTablet ? _rh(6.0, min: 44, max: 52) : _rh(5.6, min: 40, max: 48);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        _rh(1.4,
            min: 10, max: 14), // increased top padding for more air above logo
        horizontalPadding,
        _rh(1.2, min: 9, max: 13), // slightly more space below topbar
      ),
      child: SizedBox(
        height: barHeight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Image.asset(
              IconPath.logo,
              height: logoHeight,
              fit: BoxFit.contain,
            ),
            IconButton(
              onPressed: onFaqTap,
              tooltip: 'FAQ',
              style: IconButton.styleFrom(
                side: BorderSide.none,
                foregroundColor: const Color(0xFF0D9D9D),
                iconSize: _rs(19.5, min: 18, max: 22),
              ),
              icon: const Icon(Icons.help_outline),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomepageMainContent extends StatelessWidget {
  const _HomepageMainContent({
    required this.isTablet,
    required this.controller,
    required this.features,
    required this.steps,
    required this.socialLinks,
    required this.onViewPricing,
    required this.onOpenExternalLink,
  });

  final bool isTablet;
  final LandingPageController controller;
  final List<_FeatureData> features;
  final List<_HowItWorksData> steps;
  final List<_SocialLink> socialLinks;
  final VoidCallback onViewPricing;
  final Future<void> Function(String url) onOpenExternalLink;

  @override
  Widget build(BuildContext context) {
    final double maxContentWidth =
        isTablet ? _rw(86, min: 700, max: 900) : double.infinity;
    final double sectionGap =
        _rh(1.6, min: 13, max: 18); // increased section gap
    final double blockGap = _rh(2.6, min: 30, max: 38); // increased block gap
    final double carouselHeight =
        isTablet ? _rh(21, min: 180, max: 220) : _rh(18, min: 150, max: 190);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxContentWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _HeroCard(
              isTablet: isTablet,
              onViewPricing: onViewPricing,
              onGetStarted: controller.onGetStartedPressed,
            ),
            SizedBox(height: blockGap),
            const _SectionHeader(
              title: 'Powerful Features',
              subtitle: 'Everything you need to transform your health journey',
            ),
            SizedBox(height: sectionGap),
            SizedBox(
              height: carouselHeight,
              child: PageView.builder(
                controller: controller.featurePager,
                itemCount: features.length,
                onPageChanged: (int value) =>
                    controller.onFeaturePageChanged(value: value),
                itemBuilder: (_, index) {
                  return Padding(
                    padding: EdgeInsets.only(right: _rw(2.2, min: 6, max: 12)),
                    child: _FeatureCard(data: features[index]),
                  );
                },
              ),
            ),
            SizedBox(height: sectionGap),
            Obx(
              () => _PagerDots(
                length: features.length,
                index: controller.featureIndex.value,
              ),
            ),
            SizedBox(height: blockGap),
            const _SectionHeader(
              title: 'How It Works',
              subtitle: 'Three simple steps to transform your health',
            ),
            SizedBox(height: sectionGap),
            ...steps.asMap().entries.map(
              (entry) {
                final bool isLast = entry.key == steps.length - 1;
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: isLast ? 0 : _rh(1.2, min: 10, max: 14),
                  ),
                  child: _StepCard(index: entry.key + 1, step: entry.value),
                );
              },
            ),
            SizedBox(height: blockGap),
            _ProfessionalCard(onGetStarted: controller.onGetStartedPressed),
            SizedBox(height: blockGap),
            _PartnersSection(controller: controller),
            SizedBox(height: blockGap),
            _SocialCard(
              links: socialLinks,
              onOpenExternalLink: onOpenExternalLink,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.isTablet,
    required this.onViewPricing,
    required this.onGetStarted,
  });

  final bool isTablet;
  final VoidCallback onViewPricing;
  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final double titleSize =
        isTablet ? _rs(26, min: 30, max: 38) : _rs(24, min: 28, max: 34);
    final double bodySize = _rs(11.7, min: 13, max: 16);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: _rw(2.8, min: 10, max: 18),
            vertical: _rh(0.7, min: 6, max: 10),
          ),
          decoration: BoxDecoration(
            color: AppColors.backgroundMint,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '✦',
                style: TextStyle(
                  color: const Color(0xFF0D9D9D),
                  fontWeight: FontWeight.w900,
                  fontSize: _rs(13, min: 12, max: 15),
                ),
              ),
              SizedBox(width: _rw(2.2, min: 8, max: 12)),
              Text(
                'AI-Powered Health Transformation',
                style: TextStyle(
                  color: const Color(0xFF1F2D2E),
                  fontSize: _rs(11.2, min: 12, max: 14),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
            height: _rh(2.4, min: 18, max: 26)), // more space before headline
        Text(
          'See Your Future.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: const Color(0xFF1F2D2E),
                fontWeight: FontWeight.w900,
                height: 1.05,
                fontSize: titleSize,
              ),
        ),
        SizedBox(height: _rh(0.35, min: 3, max: 5)),
        Text(
          'Change Your Path.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: const Color(0xFF6B5BFF),
                fontWeight: FontWeight.w900,
                height: 1.05,
                fontSize: titleSize,
              ),
        ),
        SizedBox(
            height: _rh(1.6, min: 13, max: 18)), // more space before body text
        Text(
          'Transform your wellness journey with AI-powered body projections. See your future self and get personalized insights to achieve your health goals.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF6B7A7B),
                height: 1.5,
                fontSize: bodySize,
              ),
        ),
        SizedBox(
            height: _rh(2.2, min: 18, max: 24)), // more space before CTA button
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: onGetStarted,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primarybutton,
              foregroundColor: Colors.white,
              minimumSize: Size(double.infinity, _rh(5.8, min: 46, max: 54)),
              shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(_rw(3.6, min: 14, max: 18))),
            ),
            child: Text(
              'Start your journey',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: _rs(12.5, min: 14, max: 17),
              ),
            ),
          ),
        ),
        SizedBox(height: _rh(1.5, min: 12, max: 16)),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onViewPricing,
            icon: Text(
              r'$',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: _rs(12, min: 14, max: 17),
              ),
            ),
            label: Text(
              'View Pricing',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: _rs(12, min: 14, max: 17),
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF1F2D2E),
              side: BorderSide(
                  color: AppColors.primarybutton.withValues(alpha: 0.9),
                  width: 1.3),
              minimumSize: Size(double.infinity, _rh(5.8, min: 46, max: 54)),
              shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(_rw(3.6, min: 14, max: 18))),
            ),
          ),
        ),
        SizedBox(height: _rh(1.8, min: 14, max: 20)), // more space before chips
        const _ChipsRow(
          items: [
            _ChipItem(
                icon: Icons.check_circle_outline, text: 'Credit Card Required'),
            _ChipItem(icon: Icons.check_circle_outline, text: 'Free to Start'),
          ],
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: const Color(0xFF6B5BFF),
                fontWeight: FontWeight.w900,
                fontSize: _rs(15.6, min: 23, max: 30),
              ),
        ),
        SizedBox(
            height: _rh(0.6,
                min: 5,
                max: 9)), // slightly more gap between title and subtitle
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF6B7A7B),
                height: 1.4,
                fontSize: _rs(11.2, min: 14, max: 16),
              ),
        ),
      ],
    );
  }
}

class _FeatureData {
  const _FeatureData({
    required this.icon,
    required this.title,
    required this.description,
    required this.accent,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color accent;
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.data});

  final _FeatureData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: _rw(12, min: 42, max: 50),
          height: _rw(12, min: 42, max: 50),
          decoration: BoxDecoration(
            color: data.accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(_rw(3.6, min: 14, max: 18)),
          ),
          child: Icon(data.icon,
              size: _rs(17, min: 20, max: 24), color: data.accent),
        ),
        SizedBox(
            height: _rh(1.6,
                min: 12, max: 17)), // more space between icon and title
        Text(
          data.title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: const Color(0xFF1F2D2E),
                fontWeight: FontWeight.w800,
                fontSize: _rs(12.5, min: 16, max: 19),
              ),
        ),
        SizedBox(
            height: _rh(0.85,
                min: 7, max: 10)), // more space between title and description
        Text(
          data.description,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF6B7A7B),
                height: 1.45,
                fontSize: _rs(10.8, min: 13, max: 15),
              ),
        ),
      ],
    );
  }
}

class _PagerDots extends StatelessWidget {
  const _PagerDots({required this.length, required this.index});

  final int length;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(length, (dotIndex) {
        final bool selected = dotIndex == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: EdgeInsets.symmetric(horizontal: _rw(0.8, min: 3, max: 5)),
          height: _rh(0.8, min: 7, max: 9),
          width:
              selected ? _rw(4.8, min: 18, max: 24) : _rh(0.8, min: 7, max: 9),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primarybutton
                : AppColors.primarybutton.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}

class _HowItWorksData {
  const _HowItWorksData(
      {required this.icon, required this.title, required this.subtitle});

  final IconData icon;
  final String title;
  final String subtitle;
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.index, required this.step});

  final int index;
  final _HowItWorksData step;

  @override
  Widget build(BuildContext context) {
    return _HomepageAccentFrame(
      radius: _rw(3.8, min: 14, max: 18),
      padding: EdgeInsets.all(
          _rw(4.0, min: 14, max: 18)), // more inner padding in step cards
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: _rw(8.8, min: 32, max: 38),
            height: _rw(8.8, min: 32, max: 38),
            decoration: BoxDecoration(
              color: AppColors.primarybutton.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(_rw(2.6, min: 10, max: 13)),
            ),
            alignment: Alignment.center,
            child: Text(
              '$index',
              style: TextStyle(
                color: AppColors.primarybutton,
                fontWeight: FontWeight.w900,
                fontSize: _rs(10.8, min: 12, max: 14),
              ),
            ),
          ),
          SizedBox(width: _rw(2.8, min: 10, max: 14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(step.icon,
                        size: _rs(12.5, min: 15, max: 18),
                        color: AppColors.primarybutton),
                    SizedBox(width: _rw(1.7, min: 6, max: 9)),
                    Expanded(
                      child: Text(
                        step.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: const Color(0xFF1F2D2E),
                              fontWeight: FontWeight.w800,
                              fontSize: _rs(12, min: 15, max: 18),
                            ),
                      ),
                    ),
                  ],
                ),
                SizedBox(
                    height: _rh(0.65,
                        min: 5,
                        max: 9)), // more gap between step title and subtitle
                Text(
                  step.subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF6B7A7B),
                        height: 1.4,
                        fontSize: _rs(10.3, min: 12, max: 14),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfessionalCard extends StatelessWidget {
  const _ProfessionalCard({required this.onGetStarted});

  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    return _HomepageAccentFrame(
      radius: _rw(6.3, min: 24, max: 30),
      padding: EdgeInsets.symmetric(
        horizontal: _rw(6.4, min: 22, max: 32),
        vertical:
            _rh(4.4, min: 32, max: 44), // more vertical padding inside pro card
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'For Fitness & Nutrition',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF6B4DFF),
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                  fontSize: _rs(17, min: 24, max: 31),
                ),
          ),
          Text(
            'Professionals',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF6B4DFF),
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                  fontSize: _rs(17, min: 24, max: 31),
                ),
          ),
          SizedBox(
              height:
                  _rh(2.2, min: 17, max: 22)), // more space before body text
          Text(
            'Built for the experts who deliver measurable outcomes. Use AI-driven insights to visualize progress, personalize plans, and align training plus nutrition decisions with every client\'s goal.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF78909C),
                  height: 1.55,
                  fontSize: _rs(11.1, min: 13, max: 16),
                ),
          ),
          SizedBox(
              height:
                  _rh(3.4, min: 26, max: 34)), // more space before CTA button
          SizedBox(
            width: double.infinity,
            child: CustomAppButton(
              text: 'Get Start for Free',
              onPressed: onGetStarted,
              fillColor: const Color(0xFF14949C),
              textColor: Colors.white,
              radious: _rw(3.8, min: 14, max: 18),
              suffixIcon: null,
              fontSize: _rs(12.6, min: 15, max: 18),
              showShadow: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialLink {
  const _SocialLink(
      {required this.asset, required this.label, required this.url});

  final String asset;
  final String label;
  final String url;
}

class _PartnersSection extends StatelessWidget {
  const _PartnersSection({required this.controller});

  final LandingPageController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingPartners.value) {
        return const SizedBox(
          height: 160,
          child: Center(child: CircularProgressIndicator()),
        );
      }

      if (controller.partners.isEmpty) {
        if (controller.partnersError.value.isEmpty) {
          return const SizedBox.shrink();
        }

        return SizedBox(
          height: 120,
          child: Center(
            child: TextButton.icon(
              onPressed: controller.fetchPartners,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try loading partners again'),
            ),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Our Partners',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: const Color(0xFF0D9D9D),
                  fontWeight: FontWeight.w900,
                  fontSize: _rs(22, min: 30, max: 42),
                ),
          ),
          SizedBox(height: _rh(1.2, min: 10, max: 16)),
          Text(
            'Collaborating with trusted leaders to provide premium wellness experiences.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: const Color(0xFF637477),
                  height: 1.4,
                  fontSize: _rs(11.4, min: 14, max: 18),
                ),
          ),
          SizedBox(height: _rh(3.2, min: 28, max: 44)),
          SizedBox(
            height: _rh(19, min: 150, max: 180),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool isTablet = constraints.maxWidth >= 700;
                final double viewportFraction = isTablet ? 0.35 : 0.68;
                controller.configurePartnersPageController(viewportFraction);
                controller.configurePartnerAutoScroll(
                  totalPartners: controller.partners.length,
                );

                final double cardGap = _rw(1.5, min: 8, max: 14);
                final double cardWidth =
                    (constraints.maxWidth * viewportFraction) - (cardGap * 2);

                return PageView.builder(
                  controller: controller.partnersPageController,
                  physics: const BouncingScrollPhysics(),
                  itemCount: controller.partners.length,
                  onPageChanged: (int index) =>
                      controller.onPartnerPageChanged(value: index),
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: cardGap,
                      ),
                      child: _PartnerCard(
                        partner: controller.partners[index],
                        width: cardWidth,
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SizedBox(height: _rh(1.6, min: 13, max: 18)),
          _PagerDots(
            length: controller.partners.length,
            index: controller.partnerIndex.value,
          ),
        ],
      );
    });
  }
}

class _PartnerCard extends StatelessWidget {
  const _PartnerCard({required this.partner, required this.width});

  final LandingPartner partner;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${partner.company} partner logo',
      image: true,
      child: Container(
        width: width,
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF79CDD1)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1414949C),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: partner.imageUrl.isEmpty
                  ? const Center(
                      child: Icon(
                        Icons.handshake_outlined,
                        color: Color(0xFF0D9D9D),
                        size: 48,
                      ),
                    )
                  : AppCachedNetworkImage(
                      imageUrl: partner.imageUrl,
                      width: width * 0.55,
                      fit: BoxFit.contain,
                      placeholder: (_, __) => const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      errorWidget: (_, __, ___) => const Center(
                        child: Icon(Icons.image_not_supported_outlined),
                      ),
                    ),
            ),
            const SizedBox(height: 10),
            Text(
              partner.company,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF0D9D9D),
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialCard extends StatelessWidget {
  const _SocialCard({required this.links, required this.onOpenExternalLink});

  final List<_SocialLink> links;
  final Future<void> Function(String url) onOpenExternalLink;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        _rw(4.2, min: 14, max: 26),
        _rh(2.0, min: 16, max: 24),
        _rw(4.2, min: 14, max: 26),
        _rh(1.8, min: 14, max: 22),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF2FBF8),
        borderRadius: BorderRadius.circular(_rw(5.2, min: 18, max: 24)),
        border: Border.all(
          color: const Color(0xFF14949C).withValues(alpha: 0.16),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0514949C),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: 12,
          ),
          Text(
            'Follow BioVue Digital Wellness',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF1F2D2E),
                  fontWeight: FontWeight.w900,
                  fontSize: _rs(13.4, min: 18, max: 22),
                ),
          ),
          SizedBox(height: _rh(0.65, min: 5, max: 9)),
          Text(
            'Stay connected across all channels',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF6B7A7B),
                  fontSize: _rs(10.6, min: 12, max: 14),
                  height: 1.35,
                ),
          ),
          SizedBox(height: _rh(0.7, min: 16, max: 19)),
          LayoutBuilder(
            builder: (context, constraints) {
              final double maxWidth = constraints.maxWidth;
              final int crossAxisCount = maxWidth >= 860
                  ? 6
                  : maxWidth >= 620
                      ? 4
                      : 3;
              final double tileHeight = maxWidth >= 620
                  ? _rw(16.5, min: 80, max: 100)
                  : _rw(21, min: 70, max: 90);

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: links.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: _rh(0.55, min: 4, max: 8),
                  crossAxisSpacing: _rw(1.8, min: 7, max: 11),
                  mainAxisExtent: tileHeight,
                ),
                itemBuilder: (_, index) {
                  final _SocialLink social = links[index];
                  return _SocialLinkTile(
                    social: social,
                    onTap: () => onOpenExternalLink(social.url),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SocialLinkTile extends StatelessWidget {
  const _SocialLinkTile({
    required this.social,
    required this.onTap,
  });

  final _SocialLink social;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: social.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(_rw(2.9, min: 10, max: 14)),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: _rw(9.2, min: 34, max: 40),
              height: _rw(9.2, min: 34, max: 40),
              decoration: BoxDecoration(
                color: AppColors.backgroundMint,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.uiBorder),
              ),
              child: Center(
                child: Image.asset(
                  social.asset,
                  width: _rw(3.9, min: 14, max: 18),
                  height: _rw(3.9, min: 14, max: 18),
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
            SizedBox(height: _rh(0.22, min: 2, max: 4)),
            Text(
              social.label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: const Color(0xFF1F2D2E),
                fontSize: _rs(8.8, min: 10, max: 11.5),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomepageAccentFrame extends StatelessWidget {
  const _HomepageAccentFrame({
    required this.radius,
    required this.padding,
    required this.child,
  });

  final double radius;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GradientBorderPainter(radius: radius),
      child: Container(
        padding: padding,
        decoration: _homepageCardDecoration(radius: radius),
        child: child,
      ),
    );
  }
}

class _GradientBorderPainter extends CustomPainter {
  const _GradientBorderPainter({required this.radius});

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint paint = Paint()
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..shader = const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          Color(0x9914949C),
          Color(0x0014949C),
          Color(0x0014949C),
          Color(0x9914949C),
        ],
        stops: [0.0, 0.3, 0.7, 1.0],
      ).createShader(rect);

    final RRect rRect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(radius),
    );
    canvas.drawRRect(rRect, paint);
  }

  @override
  bool shouldRepaint(covariant _GradientBorderPainter oldDelegate) {
    return oldDelegate.radius != radius;
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(_rw(4.3, min: 16, max: 20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(_rw(4.3, min: 16, max: 20)),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_rw(4.3, min: 16, max: 20)),
            border:
                Border.all(color: AppColors.uiBorder.withValues(alpha: 0.9)),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: _rw(3.8, min: 14, max: 18),
              vertical: _rh(1.35, min: 11, max: 15),
            ),
            child: Row(
              children: [
                Container(
                  width: _rw(11.2, min: 40, max: 48),
                  height: _rw(11.2, min: 40, max: 48),
                  decoration: BoxDecoration(
                    color: AppColors.primarybutton.withValues(alpha: 0.12),
                    borderRadius:
                        BorderRadius.circular(_rw(3.2, min: 12, max: 16)),
                  ),
                  child: Icon(
                    icon,
                    color: AppColors.primarybutton,
                    size: _rs(12.8, min: 16, max: 20),
                  ),
                ),
                SizedBox(width: _rw(3.2, min: 12, max: 15)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF1F2D2E),
                                  fontSize: _rs(12.2, min: 15, max: 18),
                                ),
                      ),
                      SizedBox(height: _rh(0.2, min: 2, max: 4)),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: const Color(0xFF6B7A7B),
                              height: 1.35,
                              fontSize: _rs(10.1, min: 12, max: 14),
                            ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: const Color(0xFF6B7A7B),
                  size: _rs(16, min: 20, max: 24),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChipItem {
  const _ChipItem({required this.icon, required this.text});

  final IconData icon;
  final String text;
}

class _ChipsRow extends StatelessWidget {
  const _ChipsRow({required this.items});

  final List<_ChipItem> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: _rw(2.6, min: 10, max: 14),
      runSpacing: _rh(1.1, min: 10, max: 14),
      alignment: WrapAlignment.center,
      children: items.map((item) {
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: _rw(2.8, min: 10, max: 14),
            vertical: _rh(0.9, min: 8, max: 11),
          ),
          decoration: BoxDecoration(
            color: AppColors.backgroundMint,
            borderRadius: BorderRadius.circular(999),
            border:
                Border.all(color: AppColors.uiBorder.withValues(alpha: 0.9)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.icon,
                  size: _rs(12.2, min: 15, max: 18),
                  color: AppColors.primarybutton),
              SizedBox(width: _rw(2.2, min: 8, max: 10)),
              Text(
                item.text,
                style: TextStyle(
                  color: const Color(0xFF1F2D2E),
                  fontSize: _rs(10.8, min: 12.5, max: 14.5),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      }).toList(growable: false),
    );
  }
}

double _rw(double value, {double min = 0, double max = double.infinity}) {
  return value.w.clamp(min, max).toDouble();
}

double _rh(double value, {double min = 0, double max = double.infinity}) {
  return value.h.clamp(min, max).toDouble();
}

double _rs(double value, {double min = 0, double max = double.infinity}) {
  return value.sp.clamp(min, max).toDouble();
}

BoxDecoration _homepageCardDecoration({required double radius}) {
  return BoxDecoration(
    color: const Color(0xFFF7FBFB),
    borderRadius: BorderRadius.circular(radius),
    boxShadow: const [
      BoxShadow(
        color: Color(0x07000000),
        blurRadius: 6,
        offset: Offset(0, 2),
      ),
    ],
  );
}
