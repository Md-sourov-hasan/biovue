import 'dart:io';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/app_cached_network_image.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/controllers/settings/user_profile_information_controller.dart';
import 'package:biovue/features/User/controllers/settings/user_settings_controller.dart';
import 'package:biovue/features/User/presentation/settings/widgets/settings_info_strip.dart';
import 'package:biovue/features/User/presentation/settings/widgets/settings_secondary_action_button.dart';
import 'package:biovue/features/User/presentation/settings/widgets/settings_section_title.dart';
import 'package:biovue/features/User/presentation/settings/widgets/user_profile_information_form_widgets.dart';
import 'package:biovue/features/User/widgets/user_appbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UserProfileInformationScreen extends StatelessWidget {
  const UserProfileInformationScreen({super.key});

  UserProfileInformationController get _controller {
    if (Get.isRegistered<UserProfileInformationController>()) {
      return Get.find<UserProfileInformationController>();
    }
    return Get.put(UserProfileInformationController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: UserSectionAppBar(
        backLabel: 'Back',
        onBack: Get.back,
      ),
      body: SafeArea(
        child: Obx(() {
          if (_controller.isLoadingProfile.value ||
              !_controller.hasResolvedProfile.value) {
            return const _UserProfileInformationShimmer();
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _ProfilePhotoCard(controller: _controller),
                const SizedBox(height: 18),
                SettingsInfoStrip(
                  text: UserSettingsController.profileInfoMessage,
                  bg: const Color(0xFFDFF2F6),
                  border: const Color(0xFFC4E6F1),
                  icon: Icons.info_outline,
                  iconColor: const Color(0xFF53ACC8),
                  textColor: const Color(0xFF206D89),
                ),
                const SizedBox(height: 18),
                const SettingsSectionTitle(title: 'Personal Details'),
                const SizedBox(height: 12),
                UserProfileSectionShell(
                  child: Column(
                    children: <Widget>[
                      UserProfileLabeledField(
                        label: 'Full Name',
                        controller: _controller.fullNameController,
                        focusNode: _controller.fullNameFocus,
                        hintText: 'Enter your full name',
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => UserProfileResponsiveRow(
                          left: UserProfileLabeledField(
                            label: 'Age',
                            controller: _controller.ageController,
                            focusNode: _controller.ageFocus,
                            hintText: 'Enter your age',
                            keyboardType: TextInputType.number,
                          ),
                          right: UserProfileDropdownField(
                            label: 'Gender',
                            value: _controller.selectedGender.value,
                            options: _controller.genderOptions,
                            hintText: 'Select gender',
                            onChanged: (String? value) {
                              if (value != null) {
                                _controller.setGender(value);
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => UserProfileInlineChipSelector(
                          label: 'Preferred Units',
                          options: _controller.unitSystems,
                          selectedValue: _controller.selectedUnitSystem.value,
                          onSelected: _controller.setUnitSystem,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => UserProfileResponsiveRow(
                          left: UserProfileLabeledField(
                            label: _controller.heightFieldLabel,
                            controller: _controller.heightController,
                            focusNode: _controller.heightFocus,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                          ),
                          right: UserProfileLabeledField(
                            label: _controller.weightFieldLabel,
                            controller: _controller.weightController,
                            focusNode: _controller.weightFocus,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      UserProfileLabeledField(
                        label: 'Body Fat (%)',
                        controller: _controller.bodyFatController,
                        focusNode: _controller.bodyFatFocus,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        hintText: 'Optional',
                      ),
                      const SizedBox(height: 12),
                      UserProfileLabeledField(
                        label: 'Location',
                        controller: _controller.locationController,
                        focusNode: _controller.locationFocus,
                        hintText: 'City, Country',
                      ),
                      const SizedBox(height: 12),
                      UserProfileLabeledField(
                        label: 'Zip Code',
                        controller: _controller.zipcodeController,
                        focusNode: _controller.zipcodeFocus,
                        hintText: '12345',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const SettingsSectionTitle(title: 'Lifestyle Habits'),
                const SizedBox(height: 12),
                UserProfileSectionShell(
                  child: Column(
                    children: <Widget>[
                      Obx(
                        () => UserProfileResponsiveRow(
                          left: UserProfileDropdownField(
                            label: 'Smoking Status',
                            value: _controller.selectedSmokingStatus.value,
                            options:
                                UserProfileInformationController.yesNoOptions,
                            hintText: 'Select status',
                            onChanged: _controller.setSmokingStatus,
                          ),
                          right: UserProfileDropdownField(
                            label: 'Alcohol Consumption',
                            value: _controller.selectedAlcoholConsumption.value,
                            options:
                                UserProfileInformationController.yesNoOptions,
                            hintText: 'Select status',
                            onChanged: _controller.setAlcoholConsumption,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => UserProfileResponsiveRow(
                          left: UserProfileDropdownField(
                            label: 'Stress Level',
                            value: _controller.selectedStressLevel.value,
                            options: _controller.optionsWithCurrent(
                              UserProfileInformationController
                                  .stressLevelOptions,
                              _controller.selectedStressLevel.value,
                            ),
                            hintText: 'Select level',
                            onChanged: _controller.setStressLevel,
                          ),
                          right: UserProfileLabeledField(
                            label: 'Daily Steps',
                            controller: _controller.dailyStepsController,
                            focusNode: _controller.dailyStepsFocus,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => UserProfileResponsiveRow(
                          left: UserProfileDropdownField(
                            label: 'Strength Training',
                            value: _controller.selectedStrengthTraining.value,
                            options: _controller.optionsWithCurrent(
                              UserProfileInformationController
                                  .strengthTrainingOptions,
                              _controller.selectedStrengthTraining.value,
                            ),
                            hintText: 'Select frequency',
                            onChanged: _controller.setStrengthTraining,
                          ),
                          right: UserProfileLabeledField(
                            label: 'Workout Per Week',
                            controller: _controller.workoutPerWeekController,
                            focusNode: _controller.workoutPerWeekFocus,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      UserProfileResponsiveRow(
                        left: UserProfileLabeledField(
                          label: 'Sleep Hours / Night',
                          controller: _controller.sleepHoursController,
                          focusNode: _controller.sleepHoursFocus,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                        right: UserProfileLabeledField(
                          label: 'Water Consumption / Day',
                          controller: _controller.waterConsumptionController,
                          focusNode: _controller.waterConsumptionFocus,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => UserProfileResponsiveRow(
                          left: UserProfileDropdownField(
                            label: 'Overall Diet Quality',
                            value: _controller.selectedDietQuality.value,
                            options: _controller.optionsWithCurrent(
                              UserProfileInformationController
                                  .dietQualityOptions,
                              _controller.selectedDietQuality.value,
                            ),
                            hintText: 'Select quality',
                            onChanged: _controller.setDietQuality,
                          ),
                          right: UserProfileDropdownField(
                            label: 'Fast Food Frequency',
                            value: _controller.selectedFastFoodFrequency.value,
                            options: _controller.optionsWithCurrent(
                              UserProfileInformationController.fastFoodOptions,
                              _controller.selectedFastFoodFrequency.value,
                            ),
                            hintText: 'Select frequency',
                            onChanged: _controller.setFastFoodFrequency,
                          ),
                        ),
                      ),
                      // Activity level is intentionally hidden here because the
                      // current user profile API does not provide or persist it.
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const SettingsSectionTitle(title: 'Health Goals'),
                const SizedBox(height: 12),
                UserProfileSectionShell(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Choose one goal to shape your healthy trajectory.',
                        style: appRegularStyle(
                          fontSize: 12.5,
                          lineHeight: 18,
                          color: AppColors.uiMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => UserProfileChoiceGrid(
                          children: UserProfileInformationController.goalChoices
                              .map(
                                (UserProfileGoalChoice choice) =>
                                    UserProfileSelectableCard(
                                  title: choice.title,
                                  subtitle: choice.subtitle,
                                  active: _controller.selectedGoalTitles
                                      .contains(choice.title),
                                  onTap: () =>
                                      _controller.toggleGoal(choice.title),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      UserProfileLabeledField(
                        label: 'Primary Wellness Note',
                        controller: _controller.primaryGoalController,
                        focusNode: _controller.primaryGoalFocus,
                        hintText: 'Add your personal goal or note',
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const SettingsSectionTitle(title: 'Medical History'),
                const SizedBox(height: 12),
                UserProfileSectionShell(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Select any condition that applies to you.',
                        style: appRegularStyle(
                          fontSize: 12.5,
                          lineHeight: 18,
                          color: AppColors.uiMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => UserProfileChoiceGrid(
                          children: UserProfileInformationController
                              .medicalChoices
                              .map(
                                (UserProfileMedicalChoice choice) =>
                                    UserProfileSelectableCard(
                                  title: choice.title,
                                  subtitle: choice.subtitle,
                                  active: _controller.selectedMedicalConditions
                                      .contains(choice.title),
                                  onTap: () => _controller
                                      .toggleMedicalCondition(choice.title),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      UserProfileLabeledField(
                        label: 'Current Medication',
                        controller: _controller.currentMedicationController,
                        focusNode: _controller.currentMedicationFocus,
                        hintText: 'Add current medication if any',
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Obx(
                  () => SizedBox(
                    width: double.infinity,
                    child: CustomAppButton(
                      text: 'Save Changes',
                      isLoading: _controller.isSavingProfile.value,
                      onPressed: _controller.saveProfile,
                      fillColor: const Color(0xFF18A8AA),
                      textColor: Colors.white,
                      suffixIcon: null,
                      fontSize: 15,
                      radious: 10,
                      showShadow: false,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SettingsSecondaryActionButton(
                  text: 'Cancel',
                  onTap: Get.back,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _UserProfileInformationShimmer extends StatelessWidget {
  const _UserProfileInformationShimmer();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _shimmerCard(
            child: const _ShimmerPhotoHeader(),
          ),
          const SizedBox(height: 18),
          _shimmerBox(height: 64, radius: 14),
          const SizedBox(height: 18),
          _shimmerLine(width: 150, height: 18),
          const SizedBox(height: 12),
          _shimmerCard(
            child: Column(
              children: <Widget>[
                _shimmerField(),
                const SizedBox(height: 12),
                const _ShimmerTwoColumnRow(),
                const SizedBox(height: 12),
                _shimmerChipGroup(),
                const SizedBox(height: 12),
                _shimmerField(),
                const SizedBox(height: 12),
                const _ShimmerTwoColumnRow(),
                const SizedBox(height: 12),
                _shimmerField(),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _shimmerLine(width: 132, height: 18),
          const SizedBox(height: 12),
          _shimmerCard(
            child: Column(
              children: <Widget>[
                const _ShimmerTwoColumnRow(),
                const SizedBox(height: 12),
                const _ShimmerTwoColumnRow(),
                const SizedBox(height: 12),
                const _ShimmerTwoColumnRow(),
                const SizedBox(height: 12),
                const _ShimmerTwoColumnRow(),
                const SizedBox(height: 12),
                _shimmerField(),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _shimmerLine(width: 118, height: 18),
          const SizedBox(height: 12),
          _shimmerCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _shimmerLine(width: 260, height: 12),
                const SizedBox(height: 12),
                _shimmerSelectableGrid(itemCount: 5),
                const SizedBox(height: 12),
                _shimmerField(height: 86),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _shimmerLine(width: 140, height: 18),
          const SizedBox(height: 12),
          _shimmerCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _shimmerLine(width: 210, height: 12),
                const SizedBox(height: 12),
                _shimmerSelectableGrid(itemCount: 6),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _shimmerBox(height: 48, radius: 10),
          const SizedBox(height: 12),
          _shimmerBox(height: 48, radius: 10),
        ],
      ),
    );
  }

  Widget _shimmerCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE6F0)),
      ),
      child: child,
    );
  }

  Widget _shimmerField({double height = 48}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _shimmerLine(width: 92, height: 12),
        const SizedBox(height: 8),
        _shimmerBox(height: height, radius: 12),
      ],
    );
  }

  Widget _shimmerChipGroup() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _shimmerLine(width: 112, height: 12),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List<Widget>.generate(
            2,
            (_) => _shimmerBox(width: 96, height: 36, radius: 10),
          ),
        ),
      ],
    );
  }

  Widget _shimmerSelectableGrid({required int itemCount}) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double spacing = 10;
        final bool singleColumn = constraints.maxWidth < 680;
        final double itemWidth = singleColumn
            ? constraints.maxWidth
            : (constraints.maxWidth - spacing) / 2;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: List<Widget>.generate(
            itemCount,
            (_) => SizedBox(
              width: itemWidth,
              child: _shimmerBox(height: 78, radius: 14),
            ),
          ),
        );
      },
    );
  }

  Widget _shimmerLine({
    required double width,
    required double height,
  }) {
    return _shimmerBox(width: width, height: height, radius: 8);
  }

  Widget _shimmerBox({
    double? width,
    required double height,
    double radius = 10,
  }) {
    return AppShimmer(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

class _ShimmerPhotoHeader extends StatelessWidget {
  const _ShimmerPhotoHeader();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool stacked = constraints.maxWidth < 680;
        final Widget photo = AppShimmer(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: AppColors.shimmerBase,
              shape: BoxShape.circle,
            ),
          ),
        );

        final Widget content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _shimmerBoxLocal(width: 108, height: 16),
            const SizedBox(height: 8),
            _shimmerBoxLocal(width: double.infinity, height: 12),
            const SizedBox(height: 6),
            _shimmerBoxLocal(width: 220, height: 12),
            const SizedBox(height: 12),
            _shimmerBoxLocal(width: 112, height: 36, radius: 10),
          ],
        );

        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              photo,
              const SizedBox(height: 14),
              content,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            photo,
            const SizedBox(width: 16),
            Expanded(child: content),
          ],
        );
      },
    );
  }

  Widget _shimmerBoxLocal({
    double? width,
    required double height,
    double radius = 8,
  }) {
    return AppShimmer(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

class _ShimmerTwoColumnRow extends StatelessWidget {
  const _ShimmerTwoColumnRow();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth < 680) {
          return Column(
            children: <Widget>[
              _field(),
              const SizedBox(height: 12),
              _field(),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: _field()),
            const SizedBox(width: 12),
            Expanded(child: _field()),
          ],
        );
      },
    );
  }

  Widget _field() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppShimmer(
          child: Container(
            width: 96,
            height: 12,
            decoration: BoxDecoration(
              color: AppColors.shimmerBase,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 8),
        AppShimmer(
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.shimmerBase,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfilePhotoCard extends StatelessWidget {
  const _ProfilePhotoCard({required this.controller});

  final UserProfileInformationController controller;

  @override
  Widget build(BuildContext context) {
    return UserProfileSectionShell(
      child: UserProfileResponsiveRow(
        left: Align(
          alignment: Alignment.centerLeft,
          child: Stack(
            children: <Widget>[
              Obx(() {
                final String? localImagePath =
                    controller.selectedImagePath.value;
                final String? profileImageUrl = controller.profile.profileImage;

                ImageProvider<Object>? imageProvider;
                if (localImagePath != null && localImagePath.isNotEmpty) {
                  imageProvider = FileImage(File(localImagePath));
                } else if (profileImageUrl != null &&
                    profileImageUrl.isNotEmpty) {
                  imageProvider =
                      buildAppCachedNetworkImageProvider(profileImageUrl);
                }

                return Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFF9FBFD),
                    border: Border.all(
                      color: const Color(0xFFD6E2EE),
                      width: 2,
                    ),
                    image: imageProvider == null
                        ? null
                        : DecorationImage(
                            image: imageProvider,
                            fit: BoxFit.cover,
                          ),
                  ),
                  child: imageProvider == null
                      ? const Icon(
                          Icons.person_outline,
                          size: 42,
                          color: Color(0xFF8EA1B5),
                        )
                      : null,
                );
              }),
              Positioned(
                right: 2,
                bottom: 2,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFF18A8AA),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        right: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Profile Photo',
              style: appMediumStyle(
                fontSize: 16,
                lineHeight: 20,
                color: const Color(0xFF233648),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Use a clear profile image and keep your personal details updated so your wellness data stays accurate.',
              style: appRegularStyle(
                fontSize: 12.5,
                lineHeight: 18,
                color: AppColors.uiMuted,
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: controller.pickImage,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAFBFF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFBDE7EE)),
                ),
                child: Text(
                  'Change Photo',
                  style: appMediumStyle(
                    fontSize: 13,
                    lineHeight: 16,
                    color: const Color(0xFF148E95),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
