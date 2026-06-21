import 'dart:io';
import 'dart:ui';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/app_cached_network_image.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/controllers/projection/projection_controller.dart';
import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/features/User/presentation/menubar/user_menubar.dart';
import 'package:biovue/features/User/presentation/projection/models/projection_model.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class AfterProjectionScreen extends StatelessWidget {
  const AfterProjectionScreen({super.key});

  ProjectionController get _controller =>
      Get.isRegistered<ProjectionController>()
          ? Get.find<ProjectionController>()
          : Get.put(ProjectionController());

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: const GlobalAppBar(
        showMenuIcon: true,
        showUserActions: true,
        hasNotification: false,
      ),
      drawer: const UserMenuBar(selectedIndex: 1),
      body: SafeArea(
        child: Obx(() {
          final projecting = controller.isProjecting.value;
          final progress = controller.progress.value;
          final currentProjection = controller.currentLifestyleProjection.value;
          final improvedProjection =
              controller.improvedLifestyleProjection.value;
          final bool hasAnyProjection =
              currentProjection != null || improvedProjection != null;
          final String selectedDuration = _resolveSelectedDuration(
            controller: controller,
            currentProjection: currentProjection,
            improvedProjection: improvedProjection,
          );
          final bool showProjectionCards = hasAnyProjection;

          return Stack(
            alignment: Alignment.center,
            children: [
              Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 6),
                          Center(
                            child: Text(
                              'Projection Results',
                              style: appBoldStyle(
                                fontSize: 38 / 2,
                                lineHeight: 24,
                                color: const Color(0xFF1C5EF0),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: Text(
                              'Visualizing your trajectory over the next $selectedDuration.',
                              textAlign: TextAlign.center,
                              style: appRegularStyle(
                                fontSize: 12.5,
                                lineHeight: 16,
                                color: const Color(0xFF637287),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (showProjectionCards)
                            Column(
                              children: [
                                _ProjectionSummaryCard(
                                  hasBothProjections:
                                      currentProjection != null &&
                                          improvedProjection != null,
                                ),
                                const SizedBox(height: 12),
                                if (currentProjection != null) ...[
                                  _ResultCard(
                                    data: currentProjection,
                                    headline: _resolveProjectionHeadline(
                                      currentProjection,
                                      fallback: 'Current Lifestyle Projection',
                                    ),
                                    badgeLabel: 'Current Lifestyle',
                                    accentColor: const Color(0xFF2F71FF),
                                    accentBackgroundColor:
                                        const Color(0xFFE1EBFF),
                                    isNetworkImage: true,
                                  ),
                                  const SizedBox(height: 12),
                                  DottedLine(
                                    dashLength: 6,
                                    dashGapLength: 4,
                                    lineThickness: 2,
                                    dashColor: Colors.grey,
                                  ),
                                  SizedBox(height: 12),
                                ],
                                if (improvedProjection != null) ...[
                                  _ResultCard(
                                    data: improvedProjection,
                                    headline: _resolveProjectionHeadline(
                                      improvedProjection,
                                      fallback: 'BioVue Guided Projection',
                                    ),
                                    badgeLabel: 'BioVue Guided',
                                    accentColor: const Color(0xFF10A6A6),
                                    accentBackgroundColor:
                                        const Color(0xFFE4F7F5),
                                    isNetworkImage: true,
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                if (controller.hasPartialProjectionFailure)
                                  const _PartialProjectionNotice(),
                              ],
                            )
                          else if (projecting)
                            Column(
                              children: const [
                                _ResultCardShimmer(),
                                SizedBox(height: 12),
                                DottedLine(
                                  dashLength: 6,
                                  dashGapLength: 4,
                                  lineThickness: 2,
                                  dashColor: Colors.grey,
                                ),
                                SizedBox(height: 12),
                                _ResultCardShimmer(),
                                SizedBox(height: 12),
                              ],
                            )
                          else if (!projecting)
                            _EmptyProjectionState(
                              onBack: () => Get.offAllNamed(
                                AppRoute.getUserDashboard(),
                              ),
                            ),
                          // const SizedBox(height: 12),
                          // Container(
                          //   width: double.infinity,
                          //   padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
                          //   decoration: BoxDecoration(
                          //     color: const Color(0xFFE9F3FA),
                          //     borderRadius: BorderRadius.circular(10),
                          //     border:
                          //         Border.all(color: const Color(0xFFD3E4F2)),
                          //   ),
                          //   child: Text(
                          //     'Illustrative projection: Visuals show relative change based on statistical modeling, not exact or guaranteed outcomes. This interface is for motivational purposes and does not constitute medical advice.',
                          //     style: appRegularStyle(
                          //       fontSize: 11.5,
                          //       lineHeight: 17,
                          //       color: const Color(0xFF52657A),
                          //     ),
                          //   ),
                          // ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: CustomAppButton(
                              text: 'View Insights based on this projection',
                              onPressed: () {
                                if (!hasAnyProjection) {
                                  EasyLoading.showInfo(
                                    'Generate a projection first to unlock related insights.',
                                  );
                                  return;
                                }
                                Get.toNamed(AppRoute.getProjectionInsights());
                              },
                              fillColor: const Color(0xFF11AECB),
                              textColor: Colors.white,
                              suffixIcon: null,
                              fontSize: 16,
                              radious: 20,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: CustomAppButton(
                              text: 'Return to Dashboard',
                              onPressed: () {
                                Get.until(
                                  (route) =>
                                      route.settings.name ==
                                      AppRoute.getUserDashboard(),
                                );
                                if (Get.currentRoute !=
                                    AppRoute.getUserDashboard()) {
                                  Get.offAllNamed(AppRoute.getUserDashboard());
                                }
                              },
                              fillColor: Colors.transparent,
                              borderColor: AppColors.textSecondary
                                  .withValues(alpha: 0.1),
                              textColor: AppColors.backgroundDark,
                              prefixIcon: Icons.arrow_back,
                              suffixIcon: null,
                              fontSize: 16,
                              radious: 20,
                              showShadow: false,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (projecting)
                Positioned.fill(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                    child:
                        Container(color: Colors.white.withValues(alpha: 0.30)),
                  ),
                ),
              if (projecting)
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: Center(
                              child: _ProjectionLoadingOverlay(
                                progress: progress,
                                showPercent: true,
                                useIndeterminateProgress: false,
                                title: controller.projectionStatusTitle.value,
                                message:
                                    controller.projectionStatusMessage.value,
                                elapsedLabel: _formatElapsedDuration(
                                  controller.elapsedProjectionSeconds.value,
                                ),
                                baselineImagePath: controller.baselineImagePath,
                                currentCompleted:
                                    controller.currentLifestyleCompleted.value,
                                currentSucceeded:
                                    controller.currentLifestyleSucceeded.value,
                                improvedCompleted:
                                    controller.improvedLifestyleCompleted.value,
                                improvedSucceeded:
                                    controller.improvedLifestyleSucceeded.value,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}

String _resolveSelectedDuration({
  required ProjectionController controller,
  required ProjectionApiResponse? currentProjection,
  required ProjectionApiResponse? improvedProjection,
}) {
  final String selected = controller.selectDuration.value.trim();
  if (selected.isNotEmpty) {
    return selected;
  }

  final String currentTimeframe = currentProjection?.timeframe.trim() ?? '';
  if (currentTimeframe.isNotEmpty) {
    return currentTimeframe;
  }

  final String improvedTimeframe = improvedProjection?.timeframe.trim() ?? '';
  if (improvedTimeframe.isNotEmpty) {
    return improvedTimeframe;
  }

  return 'your selected timeframe';
}

String _resolveProjectionHeadline(
  ProjectionApiResponse projection, {
  required String fallback,
}) {
  final String route = projection.displayRoute.trim();
  return route.isNotEmpty ? route : fallback;
}

String _buildProjectionImageUrl(String projectionUrl) {
  return ApiEndpoints.resolveProjectionAssetUrl(projectionUrl);
}

ImageProvider<Object> _buildProjectionNetworkImageProvider(
  BuildContext context,
  String projectionUrl,
) {
  final String resolvedUrl = _buildProjectionImageUrl(projectionUrl);
  return buildAppCachedNetworkImageProvider(
        resolvedUrl,
        cacheWidth: _projectionImageCacheWidth(context),
      ) ??
      const AssetImage('assets/images/projection.webp');
}

int _projectionImageCacheWidth(BuildContext context) {
  final double logicalWidth = MediaQuery.sizeOf(context).width - 20;
  final double devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
  final int targetWidth = (logicalWidth * devicePixelRatio).round();
  return targetWidth.clamp(720, 1440);
}

String _formatElapsedDuration(int totalSeconds) {
  final Duration duration = Duration(seconds: totalSeconds);
  final String minutes = duration.inMinutes.toString().padLeft(2, '0');
  final String seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.data,
    required this.headline,
    required this.badgeLabel,
    required this.accentColor,
    required this.accentBackgroundColor,
    this.isNetworkImage = false,
  });

  final ProjectionApiResponse data;
  final String headline;
  final String badgeLabel;
  final Color accentColor;
  final Color accentBackgroundColor;
  final bool isNetworkImage;

  @override
  Widget build(BuildContext context) {
    final String resolvedProjectionUrl =
        _buildProjectionImageUrl(data.projectionUrl);
    final ImageProvider<Object>? networkImageProvider =
        isNetworkImage && resolvedProjectionUrl.isNotEmpty
            ? _buildProjectionNetworkImageProvider(
                context,
                resolvedProjectionUrl,
              )
            : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F3F5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD5DCE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    headline,
                    style: appMediumStyle(
                      fontSize: 17,
                      lineHeight: 21,
                      color: const Color(0xFF223144),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: accentBackgroundColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    badgeLabel,
                    style: appSemiBoldStyle(
                      fontSize: 10.5,
                      lineHeight: 12,
                      color: accentColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: accentBackgroundColor.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Projected outcome for ${data.displayTimeframe.toLowerCase()} based on this scenario.',
              style: appRegularStyle(
                fontSize: 11.5,
                lineHeight: 16,
                color: const Color(0xFF546477),
              ),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => _showFullScreenPreview(
              context,
              networkImageProvider,
              data.projectionUrl,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: networkImageProvider != null
                  ? Image(
                      image: networkImageProvider,
                      height: 500,
                      width: double.infinity,
                      fit: BoxFit.fitWidth,
                      loadingBuilder: (
                        context,
                        child,
                        loadingProgress,
                      ) {
                        if (loadingProgress == null) return child;
                        return const _ImageShimmer(height: 500);
                      },
                      errorBuilder: (context, error, stackTrace) {
                        debugPrint(
                          'PROJECTION_IMAGE_LOAD_FAILED: '
                          'raw=${data.projectionUrl}, '
                          'resolved=$resolvedProjectionUrl, '
                          'error=$error',
                        );
                        return Container(
                          height: 500,
                          color: const Color(0xFFE5E9F0),
                          alignment: Alignment.center,
                          child: Text(
                            'Image failed to load',
                            style: appRegularStyle(
                              fontSize: 12,
                              lineHeight: 16,
                              color: const Color(0xFF6B778C),
                            ),
                          ),
                        );
                      },
                    )
                  : Image.asset(
                      data.projectionUrl,
                      height: 500,
                      width: double.infinity,
                      fit: BoxFit.fitWidth,
                    ),
            ),
          ),
          const SizedBox(height: 10),
          _MetricRow(
            icon: Icons.calendar_today_rounded,
            label: 'Timeframe',
            value: data.displayTimeframe,
            iconColor: const Color(0xFF835AF6),
            iconBg: const Color(0xFFF0EAFF),
          ),
          _MetricRow(
            icon: Icons.show_chart_rounded,
            label: 'East. BMI:',
            value: data.displayEstimatedBmi,
            iconColor: const Color(0xFF0FA7A9),
            iconBg: const Color(0xFFE2F5F4),
          ),
          _MetricRow(
            icon: Icons.monitor_weight_outlined,
            label: 'Est. Weight:',
            value: data.displayEstimatedWeight,
            iconColor: const Color(0xFF3D7BF0),
            iconBg: const Color(0xFFEAF1FF),
          ),
          const Divider(height: 18, color: Color(0xFFD9DEE7)),
          Text(
            'Expected Changes:',
            style: appSemiBoldStyle(
              fontSize: 16,
              lineHeight: 18,
              color: const Color(0xFF222F40),
            ),
          ),
          const SizedBox(height: 8),
          ...data.displayExpectedChanges.map((line) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    height: 18,
                    width: 18,
                    decoration: const BoxDecoration(
                      color: Color(0xFF0D9A91),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      line,
                      style: appRegularStyle(
                        fontSize: 12.5,
                        lineHeight: 16,
                        color: const Color(0xFF566377),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showFullScreenPreview(
    BuildContext context,
    ImageProvider<Object>? provider,
    String assetPath,
  ) {
    showDialog(
      context: context,
      barrierColor: Colors.black,
      builder: (BuildContext context) {
        return Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 28),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: provider != null
                  ? Image(
                      image: provider,
                      fit: BoxFit.contain,
                    )
                  : Image.asset(
                      assetPath,
                      fit: BoxFit.contain,
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _ProjectionSummaryCard extends StatelessWidget {
  const _ProjectionSummaryCard({
    required this.hasBothProjections,
  });

  final bool hasBothProjections;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFE7F2FF),
            Color(0xFFE8FBF7),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD1E5F3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hasBothProjections ? 'Comparison Ready' : 'Projection Ready',
            style: appSemiBoldStyle(
              fontSize: 15,
              lineHeight: 18,
              color: const Color(0xFF223144),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hasBothProjections
                ? 'Review how your current lifestyle compares with the BioVue-guided path.'
                : 'One projection is ready. If the second scenario fails again, try generating once more.',
            style: appRegularStyle(
              fontSize: 12,
              lineHeight: 16,
              color: const Color(0xFF5B697C),
            ),
          ),
        ],
      ),
    );
  }
}

class _PartialProjectionNotice extends StatelessWidget {
  const _PartialProjectionNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF0D79C)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: Color(0xFFB58100),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'One scenario finished successfully, but the other did not return in time. You can still review the available projection.',
              style: appRegularStyle(
                fontSize: 11.5,
                lineHeight: 16,
                color: const Color(0xFF6A5730),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyProjectionState extends StatelessWidget {
  const _EmptyProjectionState({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F5FA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD8E0EA)),
      ),
      child: Column(
        children: [
          const Icon(Icons.image_not_supported_outlined,
              size: 42, color: Color(0xFF8C9AAF)),
          const SizedBox(height: 10),
          Text(
            'No projection data yet',
            style: appSemiBoldStyle(
              fontSize: 16,
              lineHeight: 20,
              color: const Color(0xFF2A3A4D),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Generate a projection to see your results here.',
            textAlign: TextAlign.center,
            style: appRegularStyle(
              fontSize: 12.5,
              lineHeight: 16,
              color: const Color(0xFF607187),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onBack,
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFF15A7A5),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Return to Dashboard',
              style: appSemiBoldStyle(
                fontSize: 13,
                lineHeight: 16,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectionLoadingOverlay extends StatelessWidget {
  const _ProjectionLoadingOverlay({
    required this.progress,
    required this.showPercent,
    required this.useIndeterminateProgress,
    required this.title,
    required this.message,
    required this.elapsedLabel,
    required this.baselineImagePath,
    required this.currentCompleted,
    required this.currentSucceeded,
    required this.improvedCompleted,
    required this.improvedSucceeded,
  });

  final double progress;
  final bool showPercent;
  final bool useIndeterminateProgress;
  final String title;
  final String message;
  final String elapsedLabel;
  final String? baselineImagePath;
  final bool currentCompleted;
  final bool currentSucceeded;
  final bool improvedCompleted;
  final bool improvedSucceeded;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: showPercent
                  ? Text(
                      '${(progress * 100).round()}%',
                      key: const ValueKey<String>('progress-percent'),
                      style: appBoldStyle(
                        fontSize: 30,
                        lineHeight: 34,
                        color: const Color(0xFF1C5EF0),
                      ),
                    )
                  : Row(
                      key: const ValueKey<String>('progress-finalizing'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Color(0xFF1C5EF0),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Almost done',
                          style: appBoldStyle(
                            fontSize: 24,
                            lineHeight: 28,
                            color: const Color(0xFF1C5EF0),
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                minHeight: 9,
                value: useIndeterminateProgress ? null : progress,
                backgroundColor: const Color(0xFFE7ECF3),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF2F71FF),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Projection in progress',
              style: appSemiBoldStyle(
                fontSize: 18,
                lineHeight: 22,
                color: const Color(0xFF132238),
              ),
            ),
            const SizedBox(height: 10),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Column(
                key: ValueKey<String>(title),
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: appSemiBoldStyle(
                      fontSize: 15,
                      lineHeight: 18,
                      color: const Color(0xFF223144),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: appRegularStyle(
                      fontSize: 11.5,
                      lineHeight: 16,
                      color: const Color(0xFF627285),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if ((baselineImagePath ?? '').trim().isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(baselineImagePath!),
                  width: 110,
                  height: 128,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'BASELINE PHOTO',
                style: appSemiBoldStyle(
                  fontSize: 10,
                  lineHeight: 12,
                  color: const Color(0xFF8E95A3),
                ),
              ),
              const SizedBox(height: 14),
            ],
            _ProjectionStageTile(
              title: 'Current lifestyle',
              subtitle: 'Reactive projection based on existing habits',
              completed: currentCompleted,
              succeeded: currentSucceeded,
              accentColor: const Color(0xFF2F71FF),
              accentBackgroundColor: const Color(0xFFE1EBFF),
            ),
            const SizedBox(height: 10),
            _ProjectionStageTile(
              title: 'BioVue guided',
              subtitle: 'Improved projection with BioVue guidance',
              completed: improvedCompleted,
              succeeded: improvedSucceeded,
              accentColor: const Color(0xFF10A6A6),
              accentBackgroundColor: const Color(0xFFE4F7F5),
            ),
            const SizedBox(height: 12),
            Text(
              'Elapsed $elapsedLabel • Usually takes 60-90 seconds',
              style: appRegularStyle(
                fontSize: 11,
                lineHeight: 14,
                color: const Color(0xFF7A8798),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectionStageTile extends StatelessWidget {
  const _ProjectionStageTile({
    required this.title,
    required this.subtitle,
    required this.completed,
    required this.succeeded,
    required this.accentColor,
    required this.accentBackgroundColor,
  });

  final String title;
  final String subtitle;
  final bool completed;
  final bool succeeded;
  final Color accentColor;
  final Color accentBackgroundColor;

  @override
  Widget build(BuildContext context) {
    final bool showError = completed && !succeeded;
    final bool showSuccess = completed && succeeded;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      decoration: BoxDecoration(
        color: accentBackgroundColor.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: showError
              ? const Color(0xFFE6C5C5)
              : accentColor.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        children: [
          Container(
              height: 34,
              width: 34,
              decoration: BoxDecoration(
                color:
                    showError ? const Color(0xFFFFEFEF) : accentBackgroundColor,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child:
                  Icon(Icons.image_aspect_ratio, size: 18, color: accentColor)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: appSemiBoldStyle(
                    fontSize: 13,
                    lineHeight: 16,
                    color: const Color(0xFF223144),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  showSuccess
                      ? 'Projection complete'
                      : showError
                          ? 'Unable to complete this scenario'
                          : subtitle,
                  style: appRegularStyle(
                    fontSize: 11,
                    lineHeight: 14,
                    color: const Color(0xFF617184),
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

class _ResultCardShimmer extends StatelessWidget {
  const _ResultCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F3F5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD5DCE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          _ShimmerLine(widthFactor: 0.6, height: 12),
          SizedBox(height: 10),
          _ImageShimmer(height: 500),
          SizedBox(height: 12),
          _ShimmerLine(widthFactor: 0.5, height: 10),
          SizedBox(height: 8),
          _ShimmerLine(widthFactor: 0.7, height: 10),
          SizedBox(height: 8),
          _ShimmerLine(widthFactor: 0.6, height: 10),
          SizedBox(height: 12),
          _ShimmerLine(widthFactor: 0.45, height: 10),
          SizedBox(height: 8),
          _ShimmerLine(widthFactor: 0.8, height: 10),
        ],
      ),
    );
  }
}

class _ImageShimmer extends StatelessWidget {
  const _ImageShimmer({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}

class _ShimmerLine extends StatelessWidget {
  const _ShimmerLine({required this.widthFactor, required this.height});

  final double widthFactor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return AppShimmer(
          child: Container(
            width: constraints.maxWidth * widthFactor,
            height: height,
            decoration: BoxDecoration(
              color: AppColors.shimmerBase,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      },
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
    required this.iconBg,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;
  final Color iconBg;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            height: 22,
            width: 22,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 13, color: iconColor),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: appRegularStyle(
              fontSize: 14,
              lineHeight: 16,
              color: const Color(0xFF2E3B4E),
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: appRegularStyle(
              fontSize: 14,
              lineHeight: 16,
              color: const Color(0xFF2E3B4E),
            ),
          ),
        ],
      ),
    );
  }
}
