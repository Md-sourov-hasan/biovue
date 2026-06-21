import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/current_user_avatar.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UserSectionAppBar extends StatelessWidget implements PreferredSizeWidget {
  const UserSectionAppBar({
    super.key,
    required this.backLabel,
    required this.onBack,
    this.actionText,
    this.actionPrefixIcon,
    this.actionIsLoading = false,
    this.onActionPressed,
    this.showBackButton = true,
    this.showAvatar = true,
  });

  final String backLabel;
  final VoidCallback onBack;
  final String? actionText;
  final IconData? actionPrefixIcon;
  final bool actionIsLoading;
  final VoidCallback? onActionPressed;
  final bool showBackButton;
  final bool showAvatar;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    void openUserProfile() {
      final String route = AppRoute.getUserProfileInformation();
      if (Get.currentRoute != route) {
        Get.toNamed(route);
      }
    }

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      automaticallyImplyLeading: false,
      title: showBackButton
          ? InkWell(
              onTap: onBack,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F6F9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 14,
                      color: Color(0xFF4A5565),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      backLabel,
                      style: appMediumStyle(
                        fontSize: 13,
                        lineHeight: 16,
                        color: const Color(0xFF4A5565),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      actions: [
        if (actionText != null && onActionPressed != null)
          Padding(
            padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
            child: SizedBox(
              child: CustomAppButton(
                text: actionText!,
                onPressed: onActionPressed!,
                fillColor: const Color(0xFF13A4A7),
                textColor: Colors.white,
                prefixIcon: actionPrefixIcon,
                prefixIconSize: 14,
                suffixIcon: null,
                isLoading: actionIsLoading,
                fontSize: 11.5,
                radious: 8,
                showShadow: false,
              ),
            ),
          ),
        if (showAvatar)
          Padding(
            padding: const EdgeInsets.only(right: 10, top: 8, bottom: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: openUserProfile,
              child: Container(
                padding: const EdgeInsets.all(1.2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF14949C).withValues(alpha: 0.28),
                  ),
                ),
                child: const CurrentUserAvatar(
                  radius: 16,
                  iconColor: Colors.grey,
                ),
              ),
            ),
          ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(
          height: 1,
          color: const Color(0xFF7B8794).withValues(alpha: 0.22),
        ),
      ),
    );
  }
}
