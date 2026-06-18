import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class FaqItem extends StatelessWidget {
  final String question;
  final String answer;

  const FaqItem({
    super.key,
    required this.question,
    required this.answer,
  });

  static final RegExp _urlPattern = RegExp(
    r'(https?:\/\/[^\s]+)',
    caseSensitive: false,
  );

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
                fontSize: 13,
                lineHeight: 20,
                color: const Color(0xFF0D9D9D),
              ).copyWith(
                decoration: TextDecoration.underline,
                decorationColor: const Color(0xFF0D9D9D),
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
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 12),
        iconColor: const Color(0xFF1F2D2E),
        collapsedIconColor: const Color(0xFF1F2D2E),
        leading: Container(
          height: 30,
          width: 30,
          decoration: BoxDecoration(
            color: const Color(0xFFE6F2F1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.help_outline,
            size: 16,
            color: Color(0xFF0D9D9D),
          ),
        ),
        title: Text(
          question,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: const Color(0xFF1F2D2E),
                fontWeight: FontWeight.w600,
              ),
        ),
        children: [
          RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF6B7A7B),
                    height: 1.6,
                  ),
              children: _buildAnswerSpans(answer),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFE7EDED)),
        ],
      ),
    );
  }
}
