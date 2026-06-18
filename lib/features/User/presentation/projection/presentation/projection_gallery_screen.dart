import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/app_cached_network_image.dart';
import 'package:biovue/core/core.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/User/controllers/projection/projection_controller.dart';
import 'package:biovue/features/User/presentation/menubar/user_menubar.dart';
import 'package:biovue/features/User/presentation/projection/models/projection_model.dart';
import 'package:biovue/features/User/widgets/user_plan_feature_gate.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ProjectionGalleryScreen extends StatelessWidget {
  const ProjectionGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ProjectionController>()
        ? Get.find<ProjectionController>()
        : Get.put(ProjectionController());

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: GlobalAppBar(
        showMenuIcon: true,
        showUserActions: true,
        hasNotification: false,
      ),
      drawer: const UserMenuBar(selectedIndex: 2),
      body: SafeArea(
        child: UserPlanFeatureGate(
          feature: UserPlanFeature.projectionGallery,
          child: Obx(() {
            final bool showInitialLoader =
                controller.isProjectionHistoryLoading.value &&
                    !controller.hasLoadedProjectionHistory.value;
            final List<CombinedProjectionApiResponse> galleryItems =
                controller.projectionHistory.toList(growable: false);
            final String historyError =
                controller.projectionHistoryError.value.trim();
            final int galleryCount =
                controller.projectionHistoryTotalCount.value > 0
                    ? controller.projectionHistoryTotalCount.value
                    : galleryItems.length;

            if (showInitialLoader) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF15A7A5)),
              );
            }

            return RefreshIndicator(
              color: const Color(0xFF15A7A5),
              onRefresh: () => controller.fetchProjectionHistory(
                showLoader: false,
              ),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Projection Gallery',
                      style: appBoldStyle(
                        lineHeight: 26,
                        color: const Color(0xFF1F2C3E),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Browse all of your saved projection comparisons in one place.',
                      style: appRegularStyle(
                        fontSize: 13,
                        lineHeight: 18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Expanded(
                          child: _SectionHeader(
                            icon: Icons.photo_library_outlined,
                            label: 'Projection Gallery',
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: controller.isProjectionHistoryLoading.value
                              ? null
                              : () => controller.fetchProjectionHistory(),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF15A7A5),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          child: controller.isProjectionHistoryLoading.value
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF15A7A5),
                                  ),
                                )
                              : Text(
                                  'Refresh',
                                  style: appSemiBoldStyle(
                                    fontSize: 12,
                                    lineHeight: 16,
                                    color: const Color(0xFF15A7A5),
                                  ),
                                ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD6DEE8)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 1),
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE7F7F6),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.photo_library_outlined,
                              size: 18,
                              color: Color(0xFF15A7A5),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$galleryCount saved projection${galleryCount == 1 ? '' : 's'}',
                                  style: appSemiBoldStyle(
                                    fontSize: 14,
                                    lineHeight: 18,
                                    color: const Color(0xFF1E2A3A),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  galleryItems.isEmpty
                                      ? 'Your saved projections will appear here once you generate them.'
                                      : 'Open any saved comparison to review its baseline image, timeframe, resolution, and both scenario results.',
                                  style: appRegularStyle(
                                    fontSize: 11.5,
                                    lineHeight: 16,
                                    color: const Color(0xFF627285),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (historyError.isNotEmpty && galleryItems.isNotEmpty) ...[
                      _ProjectionHistoryMessageCard(
                        icon: Icons.info_outline_rounded,
                        iconColor: const Color(0xFFB58100),
                        backgroundColor: const Color(0xFFFFF7E8),
                        borderColor: const Color(0xFFF0D79C),
                        message:
                            'We could not refresh your gallery just now. Showing your last available saved projections.',
                        actionLabel: 'Retry',
                        onAction: () => controller.fetchProjectionHistory(),
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (galleryItems.isEmpty)
                      historyError.isNotEmpty
                          ? _ProjectionHistoryMessageCard(
                              icon: Icons.cloud_off_outlined,
                              iconColor: const Color(0xFF9B4D4D),
                              backgroundColor: const Color(0xFFFFEFEF),
                              borderColor: const Color(0xFFF2CACA),
                              message: historyError,
                              actionLabel: 'Try Again',
                              onAction: () =>
                                  controller.fetchProjectionHistory(),
                            )
                          : const _ProjectionHistoryMessageCard(
                              icon: Icons.photo_library_outlined,
                              iconColor: Color(0xFF627285),
                              backgroundColor: Colors.white,
                              borderColor: Color(0xFFD8DEE7),
                              message:
                                  'No projection gallery items yet. Generate your first comparison to start building your gallery.',
                            )
                    else
                      ...List.generate(galleryItems.length, (index) {
                        final CombinedProjectionApiResponse item =
                            galleryItems[index];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == galleryItems.length - 1 ? 0 : 12,
                          ),
                          child: _ProjectionHistoryCard(
                            data: item,
                            isLatest: index == 0,
                          ),
                        );
                      }),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF15A7A5)),
        const SizedBox(width: 8),
        Text(
          label,
          style: appSemiBoldStyle(
            fontSize: 15,
            lineHeight: 18,
            color: const Color(0xFF1E2A3A),
          ),
        ),
      ],
    );
  }
}

String _buildProjectionGalleryImageUrl(String imagePath) {
  return ApiEndpoints.resolveProjectionAssetUrl(imagePath);
}

ImageProvider<Object>? _buildProjectionGalleryImageProvider(
  BuildContext context,
  String imagePath,
) {
  final String resolvedUrl = _buildProjectionGalleryImageUrl(imagePath);
  if (resolvedUrl.isEmpty) {
    return null;
  }

  return buildAppCachedNetworkImageProvider(
    resolvedUrl,
    cacheWidth: _projectionGalleryImageCacheWidth(context),
  );
}

int _projectionGalleryImageCacheWidth(BuildContext context) {
  final double logicalWidth = MediaQuery.sizeOf(context).width - 20;
  final double devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
  final int targetWidth = (logicalWidth * devicePixelRatio).round();
  return targetWidth.clamp(480, 1440);
}

String _formatProjectionCreatedAt(String createdAt) {
  final DateTime? parsed = DateTime.tryParse(createdAt);
  if (parsed == null) {
    return 'Recently generated';
  }
  return DateFormat('dd MMM yyyy, h:mm a').format(parsed.toLocal());
}

class _ProjectionHistoryCard extends StatelessWidget {
  const _ProjectionHistoryCard({
    required this.data,
    required this.isLatest,
  });

  final CombinedProjectionApiResponse data;
  final bool isLatest;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.to(
          () => _ProjectionHistoryDetailsScreen(
            data: data,
            isLatest: isLatest,
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFD6DEE8)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatProjectionCreatedAt(data.createdAt),
                        style: appSemiBoldStyle(
                          fontSize: 14,
                          lineHeight: 18,
                          color: const Color(0xFF1E2A3A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap to view the full saved projection details.',
                        style: appRegularStyle(
                          fontSize: 11.5,
                          lineHeight: 16,
                          color: const Color(0xFF617184),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (isLatest)
                  const _HistoryBadge(
                    label: 'Latest',
                    backgroundColor: Color(0xFFE7F7F6),
                    textColor: Color(0xFF119D9A),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _ProjectionHistorySourcePreview(
              imagePath: data.sourceImage,
              timeframe: data.timeframe,
              resolution: data.resolution,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectionHistorySourcePreview extends StatelessWidget {
  const _ProjectionHistorySourcePreview({
    required this.imagePath,
    required this.timeframe,
    required this.resolution,
  });

  final String imagePath;
  final String timeframe;
  final String resolution;

  @override
  Widget build(BuildContext context) {
    final String resolvedImageUrl = _buildProjectionGalleryImageUrl(imagePath);
    final ImageProvider<Object>? imageProvider =
        _buildProjectionGalleryImageProvider(context, resolvedImageUrl);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          SizedBox(
            // height: 148,
            width: double.infinity,
            child: imageProvider == null
                ? const _ProjectionHistoryImageFallback(
                    label: 'Baseline image unavailable',
                  )
                : Image(
                    height: 250,
                    image: imageProvider,
                    fit: BoxFit.fitHeight,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) {
                        return child;
                      }
                      return const _ProjectionHistoryImageFallback(
                        label: 'Loading baseline image...',
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      debugPrint(
                        'PROJECTION_GALLERY_IMAGE_LOAD_FAILED: '
                        'raw=$imagePath, '
                        'resolved=$resolvedImageUrl, '
                        'error=$error',
                      );
                      return const _ProjectionHistoryImageFallback(
                        label: 'Baseline image unavailable',
                      );
                    },
                  ),
          ),
          Positioned(
            left: 10,
            top: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Baseline Photo',
                style: appSemiBoldStyle(
                  fontSize: 10.5,
                  lineHeight: 12,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          Positioned(
            right: 10,
            top: 10,
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _HistoryBadge(
                  label: timeframe,
                  backgroundColor: const Color(0xFFEAF1FF),
                  textColor: const Color(0xFF2F71FF),
                ),
                _HistoryBadge(
                  label: resolution,
                  backgroundColor: const Color(0xFFE7F7F6),
                  textColor: const Color(0xFF10A6A6),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 20, 12, 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.0),
                    Colors.black.withValues(alpha: 0.72),
                  ],
                ),
              ),
              child: Text(
                'This uploaded image was used as the starting point for both saved scenarios.',
                style: appRegularStyle(
                  fontSize: 11,
                  lineHeight: 15,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectionHistoryDetailsScreen extends StatelessWidget {
  const _ProjectionHistoryDetailsScreen({
    required this.data,
    required this.isLatest,
  });

  final CombinedProjectionApiResponse data;
  final bool isLatest;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F6F9),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: Get.back,
          icon: const Icon(Icons.arrow_back_rounded),
          color: const Color(0xFF1E2A3A),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Saved Projection Detail',
              style: appBoldStyle(
                fontSize: 18,
                lineHeight: 22,
                color: const Color(0xFF1E2A3A),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _formatProjectionCreatedAt(data.createdAt),
              style: appRegularStyle(
                fontSize: 12,
                lineHeight: 16,
                color: const Color(0xFF617184),
              ),
            ),
          ],
        ),
        actions: [
          if (isLatest)
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Center(
                child: _HistoryBadge(
                  label: 'Latest',
                  backgroundColor: Color(0xFFE7F7F6),
                  textColor: Color(0xFF119D9A),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProjectionHistoryScenarioDetailCard(
                label: 'Current Lifestyle',
                accentColor: const Color(0xFF2F71FF),
                accentBackgroundColor: const Color(0xFFE7EFFF),
                data: data.currentLifestyleProjection,
              ),
              const SizedBox(height: 14),
              DottedLine(
                dashLength: 6,
                dashGapLength: 4,
                lineThickness: 2,
                dashColor: Colors.grey,
              ),
              const SizedBox(height: 14),
              _ProjectionHistoryScenarioDetailCard(
                label: 'BioVue Guided',
                accentColor: const Color(0xFF10A6A6),
                accentBackgroundColor: const Color(0xFFE5F8F5),
                data: data.futureGoalProjection,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectionHistoryScenarioDetailCard extends StatelessWidget {
  const _ProjectionHistoryScenarioDetailCard({
    required this.label,
    required this.accentColor,
    required this.accentBackgroundColor,
    required this.data,
  });

  final String label;
  final Color accentColor;
  final Color accentBackgroundColor;
  final ProjectionApiResponse? data;

  @override
  Widget build(BuildContext context) {
    final String resolvedImageUrl = data == null
        ? ''
        : _buildProjectionGalleryImageUrl(data!.projectionUrl);
    final ImageProvider<Object>? imageProvider = data == null
        ? null
        : _buildProjectionGalleryImageProvider(context, resolvedImageUrl);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD6DEE8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(14),
              topRight: Radius.circular(14),
            ),
            child: SizedBox(
              // height: 220,
              width: double.infinity,
              child: imageProvider == null
                  ? _ProjectionHistoryImageFallback(
                      label: '$label projection image unavailable',
                    )
                  : Image(
                      image: imageProvider,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) {
                          return child;
                        }
                        return _ProjectionHistoryImageFallback(
                          label: 'Loading $label image...',
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        debugPrint(
                          'PROJECTION_DETAIL_IMAGE_LOAD_FAILED: '
                          'raw=${data?.projectionUrl ?? ''}, '
                          'resolved=$resolvedImageUrl, '
                          'error=$error',
                        );
                        return _ProjectionHistoryImageFallback(
                          label: '$label projection image unavailable',
                        );
                      },
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: accentBackgroundColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    label,
                    style: appSemiBoldStyle(
                      fontSize: 11.5,
                      lineHeight: 14,
                      color: accentColor,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (data == null)
                  Text(
                    'This saved scenario is not available for preview.',
                    style: appRegularStyle(
                      fontSize: 12,
                      lineHeight: 18,
                      color: const Color(0xFF617184),
                    ),
                  )
                else ...[
                  _ProjectionHistoryMetricRow(
                    title: 'Estimated BMI',
                    value: data!.estimatedBmi,
                  ),
                  _ProjectionHistoryMetricRow(
                    title: 'Estimated Weight',
                    value: data!.estimatedWeight,
                    isLast: data!.expectedChanges.isEmpty,
                  ),
                  if (data!.expectedChanges.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Expected Changes',
                      style: appSemiBoldStyle(
                        fontSize: 13,
                        lineHeight: 17,
                        color: const Color(0xFF1E2A3A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...data!.expectedChanges.asMap().entries.map(
                          (entry) => _ProjectionHistoryMetricRow(
                            title: 'Change ${entry.key + 1}',
                            value: entry.value,
                            isLast:
                                entry.key == data!.expectedChanges.length - 1,
                          ),
                        ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectionHistoryMetricRow extends StatelessWidget {
  const _ProjectionHistoryMetricRow({
    required this.title,
    required this.value,
    this.isLast = false,
  });

  final String title;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              title,
              style: appRegularStyle(
                fontSize: 12.5,
                lineHeight: 16,
                color: const Color(0xFF617184),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              softWrap: true,
              overflow: TextOverflow.visible,
              style: appSemiBoldStyle(
                fontSize: 12.5,
                lineHeight: 16,
                color: const Color(0xFF1E2A3A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectionHistoryMessageCard extends StatelessWidget {
  const _ProjectionHistoryMessageCard({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final Color borderColor;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: appRegularStyle(
                    fontSize: 12,
                    lineHeight: 17,
                    color: const Color(0xFF4A596D),
                  ),
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: onAction,
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF15A7A5),
                      padding: EdgeInsets.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      minimumSize: Size.zero,
                    ),
                    child: Text(
                      actionLabel!,
                      style: appSemiBoldStyle(
                        fontSize: 12,
                        lineHeight: 16,
                        color: const Color(0xFF15A7A5),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectionHistoryImageFallback extends StatelessWidget {
  const _ProjectionHistoryImageFallback({
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE7EDF5),
      alignment: Alignment.center,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: appMediumStyle(
          fontSize: 12,
          lineHeight: 16,
          color: const Color(0xFF6C7C90),
        ),
      ),
    );
  }
}

class _HistoryBadge extends StatelessWidget {
  const _HistoryBadge({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: appSemiBoldStyle(
          fontSize: 10.5,
          lineHeight: 12,
          color: textColor,
        ),
      ),
    );
  }
}
