import 'dart:io';

import 'package:biovue/core/common/widgets/app_cached_network_image.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/core.dart';
import 'package:biovue/features/User/controllers/projection/projection_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BaselinePhotoPicker extends StatelessWidget {
  const BaselinePhotoPicker({
    super.key,
    required this.controller,
    this.verifiedImagePath,
  });

  static const String _demoProjectionPhoto = 'assets/images/projection.webp';

  final ProjectionController controller;
  final String? verifiedImagePath;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final bool hasSelected = controller.hasSelectedBaselineImage;
      final bool showPlaceholder = !hasSelected;
      final String? displayPath = controller.baselineImagePath;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: BoxDecoration(
          color: AppColors.cardGroupBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          children: [
            if (showPlaceholder)
              _buildPlaceholder()
            else
              _buildSelectedImage(
                imagePath: displayPath!,
                showRemove: hasSelected,
              ),
            // const SizedBox(height: 10),
            // Text(
            //   'VERIFIED BASELINE PHOTO',
            //   style: appSemiBoldStyle(
            //     fontSize: 11,
            //     lineHeight: 13,
            //     color: AppColors.cardTitle,
            //   ),
            // ),
            const SizedBox(height: 5),
            // GestureDetector(
            //   onTap: controller.pickImages,
            //   child: Row(
            //     mainAxisAlignment: MainAxisAlignment.center,
            //     children: [
            //       const Icon(
            //         LucideIcons.refreshCcw,
            //         size: 12,
            //         color: AppColors.cardSubtitle,
            //       ),
            //       const SizedBox(width: 5),
            //       Text(
            //         'Replace',
            //         style: appMediumStyle(
            //           fontSize: 10.5,
            //           lineHeight: 14,
            //           color: AppColors.cardSubtitle,
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
            // const SizedBox(height: 5),
            // Text(
            //   'Note. For more accurate projections, please upload a clear full-body photo in a swimsuit or fitted clothing.',
            //   textAlign: TextAlign.center,
            //   style: appRegularStyle(
            //     fontSize: 10,
            //     lineHeight: 12,
            //     color: AppColors.uiSubtitle,
            //   ),
            // ),
          ],
        ),
      );
    });
  }

  Widget _buildPlaceholder() {
    return GestureDetector(
      onTap: controller.pickImages,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.primaryBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.cardBorder, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Upload a similar baseline photo',
              style: appSemiBoldStyle(
                color: AppColors.cardTitle,
                fontSize: 13,
                lineHeight: 18,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                children: [
                  Image.asset(
                    _demoProjectionPhoto,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.fitHeight,
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Example only',
                        style: appSemiBoldStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          lineHeight: 12,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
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
                        'Use a clear front-facing full-body photo like this as your guide.',
                        style: appMediumStyle(
                          color: Colors.white,
                          fontSize: 11,
                          lineHeight: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: AppColors.cardSubtitle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This sample image is only for guidance and is never sent for projection. Once you upload your own photo, this example will disappear.',
                      style: appRegularStyle(
                        color: AppColors.uiSubtitle,
                        fontSize: 10.5,
                        lineHeight: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: CustomAppButton(
                onPressed: controller.pickImages,
                prefixIcon: Icons.upload,
                text: 'Upload Your Photo',
                fontSize: 14,
                suffixIcon: null,
                prefixIconSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedImage({
    required String imagePath,
    required bool showRemove,
  }) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: _buildImage(imagePath),
        ),
        if (showRemove)
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: controller.removeImage,
              child: const CircleAvatar(
                radius: 14,
                backgroundColor: Colors.black54,
                child: Icon(Icons.close, color: Colors.white, size: 16),
              ),
            ),
          ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: GestureDetector(
            onTap: controller.pickImages,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: const BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.edit, color: Colors.white, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    'Change Photo',
                    style: appMediumStyle(
                      color: Colors.white,
                      fontSize: 12,
                      lineHeight: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImage(String imagePath) {
    if (imagePath.startsWith('http')) {
      return AppCachedNetworkImage(
        imageUrl: imagePath,
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
        errorWidget: (context, url, error) => _imageFallback(),
      );
    }

    if (imagePath.startsWith('assets/')) {
      return Image.asset(
        imagePath,
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    }

    return Image.file(
      File(imagePath),
      height: 250,
      width: double.infinity,
      fit: BoxFit.fitHeight,
      errorBuilder: (context, error, stackTrace) => _imageFallback(),
    );
  }

  Widget _imageFallback() {
    return Container(
      height: 180,
      width: double.infinity,
      color: Colors.grey[200],
      child: const Center(child: Icon(Icons.broken_image)),
    );
  }
}
