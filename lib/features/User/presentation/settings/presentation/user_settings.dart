import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/controllers/settings/user_settings_controller.dart';
import 'package:biovue/features/User/presentation/menubar/user_menubar.dart';
import 'package:biovue/features/User/presentation/settings/widgets/settings_account_tile.dart';
import 'package:biovue/features/User/presentation/settings/widgets/settings_card_shell.dart';
import 'package:biovue/features/User/presentation/settings/widgets/settings_section_title.dart';
import 'package:biovue/features/User/presentation/settings/widgets/settings_security_tile.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class UserSettingsScreen extends StatelessWidget {
  const UserSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<UserSettingsController>()
        ? Get.find<UserSettingsController>()
        : Get.put(UserSettingsController());

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: const GlobalAppBar(
        showMenuIcon: true,
        showUserActions: true,
        hasNotification: false,
      ),
      drawer: const UserMenuBar(selectedIndex: 7),
      body: SafeArea(
        child: Obx(
          () => !controller.hasLoadedNotificationSettings.value
              ? const _UserSettingsShimmer()
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Settings',
                            style: appBoldStyle(
                              fontSize: 22,
                              lineHeight: 26,
                              color: AppColors.uiTitle,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Manage your account, data, and preferences',
                            style: appRegularStyle(
                              fontSize: 13,
                              lineHeight: 18,
                              color: AppColors.uiMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      const SettingsSectionTitle(title: 'Account'),
                      const SizedBox(height: 12),
                      ...controller.accountItems.asMap().entries.map(
                        (entry) {
                          final index = entry.key;
                          final item = entry.value;
                          return Padding(
                            padding: EdgeInsets.only(
                                bottom:
                                    index == controller.accountItems.length - 1
                                        ? 0
                                        : 10),
                            child: SettingsCardShell(
                              child: SettingsAccountTile(
                                title: item.title,
                                subtitle: item.subtitle,
                                icon: item.icon,
                                onTap: () {
                                  if (index == 0) {
                                    Get.toNamed(
                                        AppRoute.getuserProfileInformation());
                                  } else {
                                    Get.toNamed(
                                        AppRoute.getuserSubscriptionBilling());
                                  }
                                },
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      const SettingsSectionTitle(title: 'Notifications'),
                      const SizedBox(height: 12),
                      _NotificationSettingsCard(
                        controller: controller,
                      ),
                      const SizedBox(height: 20),
                      const SettingsSectionTitle(title: 'Privacy & Security'),
                      const SizedBox(height: 12),
                      ...controller.securityActions
                          .asMap()
                          .entries
                          .map((entry) {
                        final index = entry.key;
                        final action = entry.value;
                        return Padding(
                          padding: EdgeInsets.only(
                              bottom:
                                  index == controller.securityActions.length - 1
                                      ? 0
                                      : 10),
                          child: SettingsCardShell(
                            child: SettingsSecurityTile(
                              title: action.title,
                              subtitle: action.subtitle,
                              trailingLabel: action.trailingLabel,
                              icon: action.icon,
                              isDanger: action.isDanger,
                            ),
                          ),
                        );
                      }),
                      // const SizedBox(height: 16),
                      // Container(
                      //   width: double.infinity,
                      //   padding: const EdgeInsets.symmetric(
                      //       horizontal: 12, vertical: 12),
                      //   decoration: BoxDecoration(
                      //     color: const Color(0xFFF0F2F6),
                      //     borderRadius: BorderRadius.circular(12),
                      //     border: Border.all(color: const Color(0xFFE1E7F0)),
                      //   ),
                      //   child: Text(
                      //     UserSettingsController.storageSecurityLabel,
                      //     textAlign: TextAlign.center,
                      //     style: appMediumStyle(
                      //       fontSize: 12,
                      //       lineHeight: 16,
                      //       color: const Color(0xFF8A94A5),
                      //     ),
                      //   ),
                      // ),
                      const SizedBox(height: 12),
                      const _UserSettingsSignOutButton(),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _NotificationSettingsCard extends StatelessWidget {
  const _NotificationSettingsCard({required this.controller});

  final UserSettingsController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () {
        final bool isBusy = controller.isSavingNotificationSettings.value;

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFBED2FF)),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x0A0F172A),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
            child: Column(
              children: [
                ...controller.notifications.asMap().entries.map((entry) {
                  final int index = entry.key;
                  final item = entry.value;
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom:
                          index == controller.notifications.length - 1 ? 0 : 18,
                    ),
                    child: _NotificationPreferenceTile(
                      key: ValueKey('${item.title}-${item.enabled}'),
                      title: item.title,
                      subtitle: item.subtitle,
                      value: item.enabled,
                      enabled: !isBusy,
                      onChanged: (value) async {
                        controller.toggleNotification(index, value);
                        await controller.saveNotificationSettings();
                      },
                    ),
                  );
                }),
                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFE8EEF5)),
                const SizedBox(height: 14),
                Text(
                  UserSettingsController.notificationsHint,
                  style: appRegularStyle(
                    fontSize: 12,
                    lineHeight: 16,
                    color: const Color(0xFF8A97A8),
                  ).copyWith(fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NotificationPreferenceTile extends StatelessWidget {
  const _NotificationPreferenceTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: appSemiBoldStyle(
                    fontSize: 15,
                    lineHeight: 20,
                    color: const Color(0xFF253041),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: appRegularStyle(
                    fontSize: 12,
                    lineHeight: 16,
                    color: const Color(0xFF657487),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Switch(
          value: value,
          onChanged: enabled ? onChanged : null,
          inactiveThumbColor: Colors.white,
          activeTrackColor: const Color(0xFF12ADD0),
          inactiveTrackColor: const Color(0xFFD4D9E1),
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          splashRadius: 0,
          overlayColor: WidgetStateProperty.all(Colors.transparent),
          trackOutlineColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const Color(0xFF12ADD0);
            }
            return const Color(0xFFD4D9E1);
          }),
        ),
      ],
    );
  }
}

class _UserSettingsSignOutButton extends StatelessWidget {
  const _UserSettingsSignOutButton();

  Future<void> _handleSignOut() async {
    await StorageService.logoutUser();
    Get.offAllNamed(AppRoute.getLoginscreen());
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: CustomAppButton(
        prefixIcon: LucideIcons.logOut,
        text: 'Sign Out',
        onPressed: _handleSignOut,
        fillColor: AppColors.primarybutton,
        textColor: Colors.white,
        suffixIcon: null,
        fontSize: 15,
        radious: 12,
        showShadow: false,
      ),
    );
  }
}

class _UserSettingsShimmer extends StatelessWidget {
  const _UserSettingsShimmer();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _shimmerLine(height: 22, widthFactor: 0.28),
          const SizedBox(height: 8),
          _shimmerLine(height: 12, widthFactor: 0.56),
          const SizedBox(height: 24),
          _shimmerLine(height: 14, widthFactor: 0.22),
          const SizedBox(height: 12),
          const _ShimmerAccountCard(),
          const SizedBox(height: 10),
          const _ShimmerAccountCard(),
          const SizedBox(height: 20),
          _shimmerLine(height: 14, widthFactor: 0.28),
          const SizedBox(height: 12),
          _shimmerNotificationCard(),
          const SizedBox(height: 20),
          _shimmerLine(height: 14, widthFactor: 0.32),
          const SizedBox(height: 12),
          const _ShimmerSecurityCard(),
          const SizedBox(height: 10),
          const _ShimmerSecurityCard(),
          const SizedBox(height: 10),
          const _ShimmerSecurityCard(),
          const SizedBox(height: 16),
          _shimmerBox(height: 54, radius: 12),
          const SizedBox(height: 12),
          _shimmerBox(height: 46, radius: 12),
        ],
      ),
    );
  }

  Widget _shimmerNotificationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1E7F0)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          const _ShimmerNotificationTile(),
          const SizedBox(height: 18),
          const _ShimmerNotificationTile(),
          const SizedBox(height: 18),
          const _ShimmerNotificationTile(),
          const SizedBox(height: 18),
          const _ShimmerNotificationTile(),
          const SizedBox(height: 18),
          const _ShimmerNotificationTile(),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFE8EEF5)),
          const SizedBox(height: 14),
          _shimmerLine(height: 12, widthFactor: 0.72),
        ],
      ),
    );
  }

  Widget _shimmerBox({
    required double height,
    double? width,
    double radius = 12,
  }) {
    return AppShimmer(
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }

  Widget _shimmerLine({
    required double height,
    required double widthFactor,
  }) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: Alignment.centerLeft,
      child: _shimmerBox(height: height, radius: 10),
    );
  }
}

class _ShimmerAccountCard extends StatelessWidget {
  const _ShimmerAccountCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE1E7F0)),
      ),
      child: Row(
        children: [
          AppShimmer(
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.shimmerBase,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppShimmer(
                  child: Container(
                    height: 14,
                    width: 138,
                    decoration: BoxDecoration(
                      color: AppColors.shimmerBase,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                AppShimmer(
                  child: Container(
                    height: 11,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.shimmerBase,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AppShimmer(
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.shimmerBase,
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShimmerSecurityCard extends StatelessWidget {
  const _ShimmerSecurityCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE1E7F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppShimmer(
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.shimmerBase,
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppShimmer(
                  child: Container(
                    height: 14,
                    width: 132,
                    decoration: BoxDecoration(
                      color: AppColors.shimmerBase,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                AppShimmer(
                  child: Container(
                    height: 11,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.shimmerBase,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                AppShimmer(
                  child: Container(
                    height: 11,
                    width: 180,
                    decoration: BoxDecoration(
                      color: AppColors.shimmerBase,
                      borderRadius: BorderRadius.circular(10),
                    ),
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

class _ShimmerNotificationTile extends StatelessWidget {
  const _ShimmerNotificationTile();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppShimmer(
                child: Container(
                  height: 15,
                  width: 160,
                  decoration: BoxDecoration(
                    color: AppColors.shimmerBase,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              AppShimmer(
                child: Container(
                  height: 12,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.shimmerBase,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        AppShimmer(
          child: Container(
            width: 46,
            height: 24,
            decoration: BoxDecoration(
              color: AppColors.shimmerBase,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ],
    );
  }
}
