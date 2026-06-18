import 'package:biovue/core/common/widgets/app_cached_network_image.dart';
import 'package:flutter/material.dart';

class ViewProductHeroImage extends StatelessWidget {
  const ViewProductHeroImage({
    super.key,
    required this.imageUrl,
  });

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: 1.45,
        child: AppCachedNetworkImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          errorWidget: (_, __, ___) => Container(
            color: const Color(0xFFE7EBEF),
            alignment: Alignment.center,
            child: const Icon(
              Icons.image_not_supported_outlined,
              size: 36,
              color: Color(0xFF8993A3),
            ),
          ),
        ),
      ),
    );
  }
}
