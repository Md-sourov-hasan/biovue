import 'package:biovue/core/common/faq/controllers/faq_controller.dart';
import 'package:biovue/core/common/faq/models/faq_item_model.dart';
import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<FaqController>()
        ? Get.find<FaqController>()
        : Get.put(FaqController());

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
          'FAQ',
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
            return const _FaqShimmer();
          }

          if (controller.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.live_help_outlined,
                      size: 42,
                      color: Color(0xFF7C8A9B),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      controller.errorMessage.value.isEmpty
                          ? 'No FAQs are available right now.'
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
                      onPressed: controller.fetchFaqs,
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

          return RefreshIndicator(
            color: const Color(0xFF15A7A5),
            onRefresh: controller.fetchFaqs,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
                const _FaqHero(),
                const SizedBox(height: 14),
                ...controller.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _FaqCard(item: item),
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

class _FaqHero extends StatelessWidget {
  const _FaqHero();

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
            'Frequently Asked Questions',
            style: appBoldStyle(
              fontSize: 22,
              lineHeight: 30,
              color: const Color(0xFF1E2A3A),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Quick answers to common BioVue questions. Tap any question to expand the answer.',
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

class _FaqCard extends StatelessWidget {
  const _FaqCard({required this.item});

  static final RegExp _urlPattern = RegExp(
    r'(https?:\/\/[^\s]+)',
    caseSensitive: false,
  );

  final FaqItemModel item;

  Future<void> _openUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      return;
    }

    Get.snackbar(
      'Link Unavailable',
      'We could not open this link right now.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  List<InlineSpan> _buildAnswerSpans(String text) {
    final Iterable<RegExpMatch> matches = _urlPattern.allMatches(text);
    if (matches.isEmpty) {
      return <InlineSpan>[TextSpan(text: text)];
    }

    final List<InlineSpan> spans = <InlineSpan>[];
    int currentIndex = 0;

    for (final RegExpMatch match in matches) {
      if (match.start > currentIndex) {
        spans.add(TextSpan(text: text.substring(currentIndex, match.start)));
      }

      final String url = match.group(0) ?? '';
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: GestureDetector(
            onTap: () => _openUrl(url),
            child: Text(
              url,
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

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          iconColor: const Color(0xFF15A7A5),
          collapsedIconColor: const Color(0xFF617184),
          title: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F8F6),
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${item.id}',
                  style: appSemiBoldStyle(
                    fontSize: 11.5,
                    lineHeight: 15,
                    color: const Color(0xFF0D8F8B),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.question,
                  style: appSemiBoldStyle(
                    fontSize: 15,
                    lineHeight: 21,
                    color: const Color(0xFF1E2A3A),
                  ),
                ),
              ),
            ],
          ),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF7FBFD),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE0E9F0)),
              ),
              child: RichText(
                text: TextSpan(
                  style: appRegularStyle(
                    fontSize: 13.5,
                    lineHeight: 21,
                    color: const Color(0xFF4E5D70),
                  ),
                  children: _buildAnswerSpans(item.answer),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FaqShimmer extends StatelessWidget {
  const _FaqShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        _shimmerCard(height: 126, radius: 20),
        const SizedBox(height: 14),
        _faqTileShimmer(),
        const SizedBox(height: 12),
        _faqTileShimmer(),
        const SizedBox(height: 12),
        _faqTileShimmer(),
      ],
    );
  }

  Widget _faqTileShimmer() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD6DEE8)),
      ),
      child: Row(
        children: [
          _shimmerCard(height: 28, width: 28, radius: 9),
          const SizedBox(width: 12),
          Expanded(child: _shimmerLine(widthFactor: 0.72, height: 16)),
          const SizedBox(width: 12),
          _shimmerCard(height: 20, width: 20, radius: 10),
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
