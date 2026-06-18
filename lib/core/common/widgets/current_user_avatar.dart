import 'package:biovue/core/common/controllers/current_user_avatar_controller.dart';
import 'package:biovue/core/common/widgets/profile_placeholder_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CurrentUserAvatar extends StatelessWidget {
  const CurrentUserAvatar({
    super.key,
    required this.radius,
    this.fallbackAssetPath,
    this.backgroundColor,
    this.iconColor,
    this.fallbackIcon = Icons.person,
  });

  final double radius;
  final String? fallbackAssetPath;
  final Color? backgroundColor;
  final Color? iconColor;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<CurrentUserAvatarController>()
        ? Get.find<CurrentUserAvatarController>()
        : Get.put(CurrentUserAvatarController(), permanent: true);

    return Obx(() {
      final String? networkImageUrl = _normalize(controller.imageUrl.value);
      return AppProfileAvatar(
        radius: radius,
        imageUrl: networkImageUrl,
        assetPath: _normalize(fallbackAssetPath),
        backgroundColor: backgroundColor ?? Colors.grey[200],
        iconColor: iconColor ?? Colors.grey,
        icon: fallbackIcon,
      );
    });
  }

  String? _normalize(String? value) {
    final String normalized = (value ?? '').trim();
    if (normalized.isEmpty ||
        normalized.toLowerCase() == 'null' ||
        normalized == 'assets/images/Profile.jpg') {
      return null;
    }
    return normalized;
  }
}
