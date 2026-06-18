import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

typedef AppCachedImagePlaceholderBuilder = Widget Function(
  BuildContext context,
  String imageUrl,
);

typedef AppCachedImageErrorBuilder = Widget Function(
  BuildContext context,
  String imageUrl,
  Object error,
);

class AppImageCacheManager {
  AppImageCacheManager._();

  static const String _cacheKey = 'biovueNetworkImages';

  static final CacheManager instance = CacheManager(
    Config(
      _cacheKey,
      stalePeriod: const Duration(days: 30),
      maxNrOfCacheObjects: 400,
    ),
  );
}

String? normalizeNetworkImageUrl(String? value) {
  final String normalized = (value ?? '').trim();
  if (normalized.isEmpty || normalized.toLowerCase() == 'null') {
    return null;
  }
  if (normalized.startsWith('http://')) {
    return 'https://${normalized.substring(7)}';
  }
  return normalized;
}

ImageProvider<Object>? buildAppCachedNetworkImageProvider(
  String? imageUrl, {
  int? cacheWidth,
  int? cacheHeight,
  double scale = 1.0,
}) {
  final String? normalizedUrl = normalizeNetworkImageUrl(imageUrl);
  if (normalizedUrl == null) {
    return null;
  }

  return ResizeImage.resizeIfNeeded(
    cacheWidth,
    cacheHeight,
    CachedNetworkImageProvider(
      normalizedUrl,
      cacheManager: AppImageCacheManager.instance,
      scale: scale,
    ),
  );
}

class AppCachedNetworkImage extends StatelessWidget {
  const AppCachedNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.repeat = ImageRepeat.noRepeat,
    this.filterQuality = FilterQuality.low,
    this.fadeInDuration = const Duration(milliseconds: 150),
    this.fadeOutDuration = const Duration(milliseconds: 150),
    this.memCacheWidth,
    this.memCacheHeight,
    this.maxWidthDiskCache,
    this.maxHeightDiskCache,
    this.placeholder,
    this.errorWidget,
    this.httpHeaders,
    this.color,
    this.colorBlendMode,
    this.useOldImageOnUrlChange = true,
  });

  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;
  final ImageRepeat repeat;
  final FilterQuality filterQuality;
  final Duration fadeInDuration;
  final Duration fadeOutDuration;
  final int? memCacheWidth;
  final int? memCacheHeight;
  final int? maxWidthDiskCache;
  final int? maxHeightDiskCache;
  final AppCachedImagePlaceholderBuilder? placeholder;
  final AppCachedImageErrorBuilder? errorWidget;
  final Map<String, String>? httpHeaders;
  final Color? color;
  final BlendMode? colorBlendMode;
  final bool useOldImageOnUrlChange;

  @override
  Widget build(BuildContext context) {
    final String? normalizedUrl = normalizeNetworkImageUrl(imageUrl);
    if (normalizedUrl == null) {
      return placeholder?.call(context, '') ?? const SizedBox.shrink();
    }

    return CachedNetworkImage(
      imageUrl: normalizedUrl,
      cacheKey: normalizedUrl,
      cacheManager: AppImageCacheManager.instance,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      repeat: repeat,
      filterQuality: filterQuality,
      fadeInDuration: fadeInDuration,
      fadeOutDuration: fadeOutDuration,
      memCacheWidth: memCacheWidth,
      memCacheHeight: memCacheHeight,
      maxWidthDiskCache: maxWidthDiskCache,
      maxHeightDiskCache: maxHeightDiskCache,
      placeholder: placeholder == null
          ? null
          : (BuildContext context, String url) => placeholder!(context, url),
      errorWidget: (BuildContext context, String url, Object error) =>
          errorWidget?.call(context, url, error) ?? const SizedBox.shrink(),
      httpHeaders: httpHeaders,
      color: color,
      colorBlendMode: colorBlendMode,
      useOldImageOnUrlChange: useOldImageOnUrlChange,
    );
  }
}
