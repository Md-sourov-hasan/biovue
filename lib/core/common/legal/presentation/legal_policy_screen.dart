import 'package:biovue/core/common/legal/controllers/legal_policy_controller.dart';
import 'package:biovue/core/common/legal/models/legal_policy_model.dart';
import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class LegalPolicyScreen extends StatelessWidget {
  const LegalPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<LegalPolicyController>()
        ? Get.find<LegalPolicyController>()
        : Get.put(LegalPolicyController());

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: Get.back,
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Color(0xFF1E2A3A),
          ),
        ),
        title: Text(
          'Terms and Conditions',
          style: appSemiBoldStyle(
            fontSize: 17,
            lineHeight: 22,
            color: const Color(0xFF1E2A3A),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: Colors.black.withValues(alpha: 0.05),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Obx(() {
          if (controller.isLoading.value) {
            return const _LegalPolicyShimmer();
          }

          if (controller.policy.value == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.description_outlined,
                      size: 42,
                      color: Color(0xFF7C8A9B),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      controller.errorMessage.value.isEmpty
                          ? 'We could not load the policy right now.'
                          : controller.errorMessage.value,
                      textAlign: TextAlign.center,
                      style: appRegularStyle(
                        fontSize: 14,
                        lineHeight: 20,
                        color: const Color(0xFF617184),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: controller.fetchPolicy,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF15A7A5),
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final policy = controller.policy.value!;
          return RefreshIndicator(
            color: const Color(0xFF15A7A5),
            onRefresh: controller.fetchPolicy,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
                _LegalPolicyHero(title: policy.title),
                const SizedBox(height: 14),
                ...policy.sections.map(
                  (section) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _LegalPolicySectionCard(section: section),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _LegalPolicyHero extends StatelessWidget {
  const _LegalPolicyHero({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE9F8F6),
            Color(0xFFF7FBFF),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFCFE5E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: appBoldStyle(
              fontSize: 22,
              lineHeight: 30,
              color: const Color(0xFF1E2A3A),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Read the latest privacy and policy details in a clean, easy-to-scan format. Pull down anytime to refresh.',
            style: appRegularStyle(
              fontSize: 13.5,
              lineHeight: 20,
              color: const Color(0xFF5C6C80),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegalPolicySectionCard extends StatelessWidget {
  const _LegalPolicySectionCard({required this.section});

  static final RegExp _emailPattern = RegExp(
    r'\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b',
    caseSensitive: false,
  );

  final LegalPolicySection section;

  Future<void> _openEmail(String email) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
    );
    final Uri gmailUri = Uri.parse(
      'https://mail.google.com/mail/?view=cm&fs=1&to=$email',
    );

    if (await launchUrl(emailUri, mode: LaunchMode.externalApplication)) {
      return;
    }

    if (await launchUrl(gmailUri, mode: LaunchMode.externalApplication)) {
      return;
    }

    Get.snackbar(
      'Email Unavailable',
      'We could not open your mail app right now.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  List<InlineSpan> _buildContentSpans(String text) {
    final Iterable<RegExpMatch> matches = _emailPattern.allMatches(text);
    if (matches.isEmpty) {
      return <InlineSpan>[
        TextSpan(text: text),
      ];
    }

    final List<InlineSpan> spans = <InlineSpan>[];
    int currentIndex = 0;

    for (final RegExpMatch match in matches) {
      if (match.start > currentIndex) {
        spans.add(TextSpan(text: text.substring(currentIndex, match.start)));
      }

      final String email = match.group(0) ?? '';
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: GestureDetector(
            onTap: () => _openEmail(email),
            child: Text(
              email,
              style: appSemiBoldStyle(
                fontSize: 13.5,
                lineHeight: 21,
                color: const Color(0xFF0D8F8B),
              ).copyWith(
                decoration: TextDecoration.underline,
                decorationColor: const Color(0xFF0D8F8B),
              ),
            ),
          ),
        ),
      );

      currentIndex = match.end;
    }

    if (currentIndex < text.length) {
      spans.add(TextSpan(text: text.substring(currentIndex)));
    }

    return spans;
  }

  List<String> _buildContentLines() {
    final String normalized = section.content
        .replaceAll(RegExp(r'\s+(?=[a-z]\.\s)', caseSensitive: false), '\n')
        .replaceAll(' - ', '\n- ')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();

    return normalized
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList(growable: false);
  }

  bool _isBulletLine(String line) => line.startsWith('- ');

  bool _isInlineSubheading(String line) =>
      RegExp(r'^[a-z]\.\s', caseSensitive: false).hasMatch(line);

  Widget _buildRichLine(
    String text, {
    TextStyle? style,
  }) {
    return RichText(
      text: TextSpan(
        style: style ??
            appRegularStyle(
              fontSize: 13.5,
              lineHeight: 21,
              color: const Color(0xFF4E5D70),
            ),
        children: _buildContentSpans(text),
      ),
    );
  }

  Widget _buildBulletLine(String line) {
    final String bulletText = line.substring(2).trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF15A7A5),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: _buildRichLine(bulletText)),
        ],
      ),
    );
  }

  Widget _buildSubheadingLine(String line) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _buildRichLine(
        line,
        style: appSemiBoldStyle(
          fontSize: 13.5,
          lineHeight: 21,
          color: const Color(0xFF35506B),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<String> contentLines = _buildContentLines();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD6DEE8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10243E).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F8F6),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${section.id == 0 ? '' : section.id}',
                  style: appSemiBoldStyle(
                    fontSize: 12,
                    lineHeight: 16,
                    color: const Color(0xFF0D8F8B),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  section.heading.isEmpty ? 'Section' : section.heading,
                  style: appSemiBoldStyle(
                    fontSize: 15.5,
                    lineHeight: 21,
                    color: const Color(0xFF1E2A3A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...contentLines.map((line) {
            if (_isBulletLine(line)) {
              return _buildBulletLine(line);
            }
            if (_isInlineSubheading(line)) {
              return _buildSubheadingLine(line);
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildRichLine(line),
            );
          }),
        ],
      ),
    );
  }
}

class _LegalPolicyShimmer extends StatelessWidget {
  const _LegalPolicyShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        _shimmerCard(
          height: 170,
          radius: 20,
        ),
        const SizedBox(height: 14),
        _sectionShimmer(),
        const SizedBox(height: 12),
        _sectionShimmer(),
        const SizedBox(height: 12),
        _sectionShimmer(),
      ],
    );
  }

  Widget _sectionShimmer() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD6DEE8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _shimmerCard(height: 32, width: 32, radius: 10),
              const SizedBox(width: 12),
              Expanded(child: _shimmerLine(widthFactor: 0.55, height: 16)),
            ],
          ),
          const SizedBox(height: 14),
          _shimmerLine(widthFactor: 1, height: 12),
          const SizedBox(height: 8),
          _shimmerLine(widthFactor: 0.92, height: 12),
          const SizedBox(height: 8),
          _shimmerLine(widthFactor: 0.8, height: 12),
        ],
      ),
    );
  }

  Widget _shimmerLine({
    required double widthFactor,
    required double height,
  }) {
    return AppShimmer(
      widthFactor: widthFactor,
      alignment: Alignment.centerLeft,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _shimmerCard({
    required double height,
    double? width,
    double radius = 16,
  }) {
    return AppShimmer(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}
