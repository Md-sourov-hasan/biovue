import 'dart:io';

import 'package:biovue/core/common/widgets/app_cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../data/profile_setting_variables.dart';

class ProfileSettingAvatarUpload extends StatelessWidget {
  const ProfileSettingAvatarUpload({
    super.key,
    required this.initials,
    required this.onTap,
    this.imageUrl,
    this.imagePath,
  });

  final String initials;
  final VoidCallback onTap;
  final String? imageUrl;
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            SizedBox(
              width: 68.w,
              height: 68.w,
              child: ClipOval(
                child: _buildAvatarContent(),
              ),
            ),
            Positioned(
              right: -2.w,
              bottom: -2.h,
              child: GestureDetector(
                onTap: onTap,
                child: Container(
                  width: 24.w,
                  height: 24.w,
                  decoration: const BoxDecoration(
                    color: ProfileSettingVariables.uploadCircleColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                ProfileSettingVariables.uploadTitle,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: ProfileSettingVariables.titleColor,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                ProfileSettingVariables.uploadSubtitle,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: ProfileSettingVariables.subtitleColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarContent() {
    final String localImagePath = (imagePath ?? '').trim();
    if (localImagePath.isNotEmpty) {
      return Image.file(
        File(localImagePath),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildFallbackAvatar(),
      );
    }

    final String remoteImageUrl = (imageUrl ?? '').trim();
    if (remoteImageUrl.isNotEmpty) {
      return AppCachedNetworkImage(
        imageUrl: remoteImageUrl,
        fit: BoxFit.cover,
        errorWidget: (_, __, ___) => _buildFallbackAvatar(),
      );
    }

    return _buildFallbackAvatar();
  }

  Widget _buildFallbackAvatar() {
    return Container(
      color: ProfileSettingVariables.uploadCircleColor,
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          fontSize: 20.sp,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}
