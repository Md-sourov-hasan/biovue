import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/common/widgets/profile_placeholder_widgets.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/create_profile/controllers/trainer_create_profile_controller.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TrainerCreateProfileScreen extends StatelessWidget {
  const TrainerCreateProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TrainerCreateProfileController controller =
        Get.put(TrainerCreateProfileController());

    final Widget content = SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(
                  () {
                    if (!controller.isUpdateMode) {
                      return const SizedBox(height: 8);
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: InkWell(
                          onTap: () {
                            if (controller.openedFromSettings ||
                                Get.previousRoute == AppRoute.getsettings()) {
                              Get.back();
                            } else {
                              Get.offAllNamed(AppRoute.getsettings());
                            }
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.textWhite,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.fieldBorder),
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 18,
                              color: AppColors.heading,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                Center(
                  child: Image.asset(
                    'assets/icons/logo.png',
                    height: 64,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 18),
                Align(
                  alignment: Alignment.center,
                  child: Obx(
                    () => Text(
                      controller.isUpdateMode
                          ? 'Edit Trainer Profile'
                          : 'Trainer Profile',
                      style: getTextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        lineHeight: 26,
                        color: AppColors.heading,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    'Update your public profile information',
                    style: getTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      lineHeight: 20,
                      color: AppColors.uiMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _CardShell(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle('Basic Information'),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(
                            () => Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 92,
                                  height: 92,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.fieldBorder,
                                    ),
                                  ),
                                  child: AppProfileImageFrame(
                                    key: ValueKey<String>(
                                      '${controller.selectedProfileImage.value?.path ?? ''}_${controller.profileImageUrl.value}',
                                    ),
                                    width: 92,
                                    height: 92,
                                    imageUrl: controller.profileImageUrl.value,
                                    file: controller.selectedProfileImage.value,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                Positioned(
                                  right: -4,
                                  bottom: -4,
                                  child: InkWell(
                                    onTap: controller.pickProfileImage,
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryBlue,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.textWhite,
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt_outlined,
                                        size: 16,
                                        color: AppColors.textWhite,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _labeledField(
                              'FULL NAME',
                              controller.fullNameController,
                              hintText: 'John Smith',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _twoCol(
                        _labeledField(
                          'AGE',
                          controller.ageController,
                          hintText: '28',
                        ),
                        _sexDropdown(controller),
                      ),
                      const SizedBox(height: 10),
                      Obx(
                        () => _unitSystemSelector(controller),
                      ),
                      const SizedBox(height: 10),
                      Obx(
                        () => _twoCol(
                          _labeledField(
                            controller.heightFieldLabel,
                            controller.heightController,
                            hintText:
                                controller.selectedMeasurementSystem.value ==
                                        'Imperial'
                                    ? '69'
                                    : '175',
                          ),
                          _labeledField(
                            controller.weightFieldLabel,
                            controller.weightController,
                            hintText:
                                controller.selectedMeasurementSystem.value ==
                                        'Imperial'
                                    ? '165'
                                    : '75',
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _twoCol(
                        _labeledField(
                          'LOCATION',
                          controller.locationController,
                          hintText: 'Toronto, Canada',
                        ),
                        _labeledField(
                          'EXPERIENCE YEARS',
                          controller.experienceController,
                          hintText: '5',
                        ),
                      ),
                      const SizedBox(height: 10),
                      _twoCol(
                        _labeledField(
                          'ZIPCODE',
                          controller.zipcodeController,
                          hintText: '10001',
                        ),
                        _profServiceTypeDropdown(controller),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _CardShell(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _sectionTitle('Short Bio'),
                          const Spacer(),
                          Obx(
                            () => Text(
                              '${controller.bioLength.value}/180',
                              style: getTextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                lineHeight: 16,
                                color: AppColors.subtitleGrey,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          TextField(
                            controller: controller.bioController,
                            maxLines: 4,
                            minLines: 4,
                            decoration: _fieldDecoration(
                              hintText:
                                  'Introduce yourself and your coaching philosophy...',
                            ),
                          ),
                          Container(
                            margin:
                                const EdgeInsets.only(right: 10, bottom: 10),
                            height: 22,
                            width: 22,
                            decoration: const BoxDecoration(
                              color: AppColors.checkActive,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.edit,
                              size: 14,
                              color: AppColors.textWhite,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _CardShell(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle('Specialties'),
                      const SizedBox(height: 12),
                      Obx(
                        () => DropdownButtonFormField<String>(
                          initialValue:
                              controller.selectedSpecialtyOption.value,
                          onChanged: controller.addSpecialtyFromOption,
                          decoration: _fieldDecoration(
                            hintText: 'Choose specialty from list...',
                          ),
                          items: controller.specialtyOptions
                              .map(
                                (value) => DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(
                                    value,
                                    style: getTextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      lineHeight: 18,
                                      color: AppColors.uiTitle,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: controller.specialties
                              .map(
                                (item) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.iconBg,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppColors.cardBorderActive,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        item,
                                        style: getTextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          lineHeight: 14,
                                          color: AppColors.primaryBlue,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      GestureDetector(
                                        onTap: () =>
                                            controller.removeSpecialty(item),
                                        child: const Icon(
                                          Icons.close,
                                          size: 15,
                                          color: AppColors.primaryBlue,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: controller.specialtyInputController,
                              onSubmitted: (_) => controller.addSpecialty(),
                              decoration: _fieldDecoration(
                                hintText: 'Type specialty and press Enter...',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          _roundIconButton(
                            icon: Icons.add,
                            onTap: controller.addSpecialty,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _CardShell(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle('What This Coach Will Do'),
                      const SizedBox(height: 2),
                      Text(
                        'List the specific values or services you provide to your clients.',
                        style: getTextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          lineHeight: 18,
                          color: AppColors.uiMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => DropdownButtonFormField<String>(
                          initialValue: controller.selectedServiceOption.value,
                          onChanged: controller.addServiceFromOption,
                          decoration: _fieldDecoration(
                            hintText: 'Choose service from list...',
                          ),
                          items: controller.serviceOptions
                              .map(
                                (value) => DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(
                                    value,
                                    style: getTextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      lineHeight: 18,
                                      color: AppColors.uiTitle,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => Column(
                          children: List<Widget>.generate(
                            controller.services.length,
                            (index) {
                              final String value = controller.services[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  children: [
                                    Container(
                                      height: 24,
                                      width: 24,
                                      decoration: const BoxDecoration(
                                        color: AppColors.iconBg,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.check,
                                        size: 16,
                                        color: AppColors.primaryBlue,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.cardGroupBg,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: AppColors.fieldBorder,
                                          ),
                                        ),
                                        child: Text(
                                          value,
                                          style: getTextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            lineHeight: 18,
                                            color: AppColors.uiTitle,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    GestureDetector(
                                      onTap: () =>
                                          controller.removeServiceAt(index),
                                      child: Container(
                                        height: 24,
                                        width: 24,
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryBackground,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.fieldBorder,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          size: 14,
                                          color: AppColors.subtitleGrey,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: controller.serviceInputController,
                              onSubmitted: (_) => controller.addService(),
                              decoration: _fieldDecoration(
                                hintText: 'Add new service...',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          _roundIconButton(
                            icon: Icons.add,
                            onTap: controller.addService,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Obx(
                    () => SizedBox(
                      width: 260,
                      child: CustomAppButton(
                        text: controller.isUpdateMode
                            ? 'Save Changes'
                            : 'Save & Continue',
                        onPressed: controller.saveAndContinue,
                        fillColor: AppColors.primarybutton,
                        textColor: AppColors.textWhite,
                        suffixIcon: Icons.save_outlined,
                        fontSize: 16,
                        radious: 14,
                        showShadow: false,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: Obx(
        () => controller.isLoadingProfile.value
            ? const _CreateProfileShimmer()
            : content,
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: getTextStyle(
        fontSize: 15.5,
        fontWeight: FontWeight.w700,
        lineHeight: 20,
        color: AppColors.uiTitle,
      ),
    );
  }

  Widget _labeledField(
    String label,
    TextEditingController controller, {
    bool readOnly = false,
    String? hintText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: getTextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            lineHeight: 16,
            color: AppColors.subtitleGrey,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          readOnly: readOnly,
          decoration: _fieldDecoration(hintText: hintText),
        ),
      ],
    );
  }

  Widget _sexDropdown(TrainerCreateProfileController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SEX',
          style: getTextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            lineHeight: 16,
            color: AppColors.subtitleGrey,
          ),
        ),
        const SizedBox(height: 4),
        Obx(
          () => DropdownButtonFormField<String>(
            initialValue: controller.selectedSexOption.value,
            onChanged: controller.setSex,
            decoration: _fieldDecoration(
              hintText: 'Select sex',
            ),
            items: controller.sexOptions
                .map(
                  (value) => DropdownMenuItem<String>(
                    value: value,
                    child: Text(
                      value,
                      style: getTextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        lineHeight: 18,
                        color: AppColors.uiTitle,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _unitSystemSelector(TrainerCreateProfileController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'UNIT',
          style: getTextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            lineHeight: 16,
            color: AppColors.subtitleGrey,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: controller.measurementSystemOptions
              .map(
                (String option) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: option == controller.measurementSystemOptions.last
                          ? 0
                          : 12,
                    ),
                    child: InkWell(
                      onTap: () => controller.setMeasurementSystem(option),
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: controller.selectedMeasurementSystem.value ==
                                  option
                              ? AppColors.cardBorderActive
                              : AppColors.cardGroupBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: controller.selectedMeasurementSystem.value ==
                                    option
                                ? AppColors.cardBorderActive
                                : AppColors.fieldBorder,
                          ),
                        ),
                        child: Text(
                          option,
                          textAlign: TextAlign.center,
                          style: getTextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            lineHeight: 18,
                            color: controller.selectedMeasurementSystem.value ==
                                    option
                                ? AppColors.textWhite
                                : AppColors.uiTitle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _profServiceTypeDropdown(TrainerCreateProfileController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PROF SERVICE TYPE',
          style: getTextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            lineHeight: 16,
            color: AppColors.subtitleGrey,
          ),
        ),
        const SizedBox(height: 4),
        Obx(
          () => DropdownButtonFormField<String>(
            initialValue: controller.selectedProfServiceType.value,
            onChanged: controller.setProfServiceType,
            decoration: _fieldDecoration(
              hintText: 'Select service type',
            ),
            items: controller.profServiceTypeOptions
                .map(
                  (value) => DropdownMenuItem<String>(
                    value: value,
                    child: Text(
                      value,
                      style: getTextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        lineHeight: 18,
                        color: AppColors.uiTitle,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _twoCol(Widget left, Widget right) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 580) {
          return Column(
            children: [
              left,
              const SizedBox(height: 10),
              right,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: left),
            const SizedBox(width: 12),
            Expanded(child: right),
          ],
        );
      },
    );
  }

  InputDecoration _fieldDecoration({String? hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: getTextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        lineHeight: 18,
        color: AppColors.fieldHint,
      ),
      filled: true,
      fillColor: AppColors.cardGroupBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.fieldBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.cardBorderActive),
      ),
    );
  }

  Widget _roundIconButton(
      {required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 36,
        width: 36,
        decoration: BoxDecoration(
          color: AppColors.primaryBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.fieldBorder),
        ),
        child: Icon(icon, color: AppColors.primaryBlue, size: 22),
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CreateProfileShimmer extends StatelessWidget {
  const _CreateProfileShimmer();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Center(
                  child: _shimmerBox(height: 20, width: 160, radius: 10),
                ),
                const SizedBox(height: 8),
                Center(
                  child: _shimmerBox(height: 12, width: 220, radius: 10),
                ),
                const SizedBox(height: 18),
                _shimmerCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _shimmerBox(height: 14, width: 140, radius: 8),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _shimmerBox(height: 92, width: 92, radius: 16),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              children: const [
                                _ShimmerLine(height: 14),
                                SizedBox(height: 8),
                                _ShimmerLine(height: 40),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: const [
                          Expanded(child: _ShimmerLine(height: 44)),
                          SizedBox(width: 12),
                          Expanded(child: _ShimmerLine(height: 44)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: const [
                          Expanded(child: _ShimmerLine(height: 44)),
                          SizedBox(width: 12),
                          Expanded(child: _ShimmerLine(height: 44)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: const [
                          Expanded(child: _ShimmerLine(height: 44)),
                          SizedBox(width: 12),
                          Expanded(child: _ShimmerLine(height: 44)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _shimmerCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _ShimmerLine(height: 14),
                      SizedBox(height: 10),
                      _ShimmerLine(height: 72),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _shimmerCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _ShimmerLine(height: 14),
                      SizedBox(height: 12),
                      _ShimmerLine(height: 44),
                      SizedBox(height: 12),
                      _ShimmerLine(height: 28),
                      SizedBox(height: 10),
                      _ShimmerLine(height: 44),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _shimmerCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _ShimmerLine(height: 14),
                      SizedBox(height: 8),
                      _ShimmerLine(height: 12),
                      SizedBox(height: 12),
                      _ShimmerLine(height: 44),
                      SizedBox(height: 12),
                      _ShimmerLine(height: 44),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: _shimmerBox(height: 48, width: 220, radius: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _shimmerCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: AppShimmer(child: child),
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
}

class _ShimmerLine extends StatelessWidget {
  const _ShimmerLine({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
