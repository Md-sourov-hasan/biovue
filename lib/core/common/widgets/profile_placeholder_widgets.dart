import 'dart:io';

import 'package:biovue/core/common/widgets/app_cached_network_image.dart';
import 'package:flutter/material.dart';

class AppProfileAvatar extends StatelessWidget {
  const AppProfileAvatar({
    super.key,
    required this.radius,
    this.imageUrl,
    this.assetPath,
    this.file,
    this.backgroundColor,
    this.iconColor,
    this.icon = Icons.person,
  });

  final double radius;
  final String? imageUrl;
  final String? assetPath;
  final File? file;
  final Color? backgroundColor;
  final Color? iconColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final String? normalizedUrl = _normalize(imageUrl);
    final String? normalizedAsset = _normalize(assetPath);

    if (file != null) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: FileImage(file!),
      );
    }

    if (normalizedUrl != null) {
      return ClipOval(
        child: SizedBox(
          width: radius * 2,
          height: radius * 2,
          child: AppCachedNetworkImage(
            imageUrl: normalizedUrl,
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => _buildPlaceholder(),
          ),
        ),
      );
    }

    if (normalizedAsset != null) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: AssetImage(normalizedAsset),
      );
    }

    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor ?? const Color(0xFFE9EDF3),
      child: Icon(
        icon,
        color: iconColor ?? const Color(0xFF7A8699),
        size: radius,
      ),
    );
  }

  String? _normalize(String? value) {
    final String normalized = (value ?? '').trim();
    if (normalized.isEmpty || normalized.toLowerCase() == 'null') {
      return null;
    }
    if (normalized.startsWith('http://')) {
      return 'https://${normalized.substring(7)}';
    }
    return normalized;
  }
}

class AppProfileImageFrame extends StatelessWidget {
  const AppProfileImageFrame({
    super.key,
    required this.width,
    required this.height,
    this.imageUrl,
    this.assetPath,
    this.file,
    this.borderRadius,
    this.backgroundColor,
    this.iconColor,
    this.icon = Icons.person,
    this.fit = BoxFit.cover,
  });

  final double width;
  final double height;
  final String? imageUrl;
  final String? assetPath;
  final File? file;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Color? iconColor;
  final IconData icon;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final BorderRadius resolvedBorderRadius =
        borderRadius ?? BorderRadius.circular(12);
    final String? normalizedUrl = _normalize(imageUrl);
    final String? normalizedAsset = _normalize(assetPath);

    if (file != null) {
      return ClipRRect(
        borderRadius: resolvedBorderRadius,
        child: Image.file(
          file!,
          width: width,
          height: height,
          fit: fit,
        ),
      );
    }

    if (normalizedUrl != null) {
      return ClipRRect(
        borderRadius: resolvedBorderRadius,
        child: AppCachedNetworkImage(
          imageUrl: normalizedUrl,
          width: width,
          height: height,
          fit: fit,
          errorWidget: (_, __, ___) => _buildPlaceholder(resolvedBorderRadius),
        ),
      );
    }

    if (normalizedAsset != null) {
      return ClipRRect(
        borderRadius: resolvedBorderRadius,
        child: Image.asset(
          normalizedAsset,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => _buildPlaceholder(resolvedBorderRadius),
        ),
      );
    }

    return _buildPlaceholder(resolvedBorderRadius);
  }

  Widget _buildPlaceholder(BorderRadius borderRadius) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor ?? const Color(0xFFE9EDF3),
        borderRadius: borderRadius,
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        color: iconColor ?? const Color(0xFF7A8699),
        size: width < height ? width * 0.42 : height * 0.42,
      ),
    );
  }

  String? _normalize(String? value) {
    final String normalized = (value ?? '').trim();
    if (normalized.isEmpty || normalized.toLowerCase() == 'null') {
      return null;
    }
    if (normalized.startsWith('http://')) {
      return 'https://${normalized.substring(7)}';
    }
    return normalized;
  }
}
