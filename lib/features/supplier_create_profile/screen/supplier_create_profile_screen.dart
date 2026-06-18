import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/common/widgets/profile_placeholder_widgets.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/supplier_create_profile/controller/supplier_create_profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SupplierCreateProfileScreen extends StatelessWidget {
  const SupplierCreateProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SupplierCreateProfileController controller =
        Get.isRegistered<SupplierCreateProfileController>()
            ? Get.find<SupplierCreateProfileController>()
            : Get.put(SupplierCreateProfileController());

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => Get.back(),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 0,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.arrow_back,
                            size: 18,
                            color: AppColors.primaryBlue,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'BACK TO ACCOUNT TYPE',
                            style: getTextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              lineHeight: 16,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBackground,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.cardBorderActive),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Personal Information',
                          style: getTextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            lineHeight: 24,
                            color: AppColors.uiTitle,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Divider(height: 1, color: AppColors.dividerColor),
                        const SizedBox(height: 16),
                        _label('Profile Image'),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Obx(
                                  () => AppProfileAvatar(
                                    radius: 41,
                                    file: controller.selectedProfileImage.value,
                                    imageUrl: controller.profileImageUrl.value,
                                  ),
                                ),
                                Positioned(
                                  right: -2,
                                  bottom: -2,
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
                                        color: AppColors.textWhite,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Upload a new profile image',
                                    style: getTextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      lineHeight: 20,
                                      color: AppColors.uiTitle,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'JPG, PNG (Max 2MB)',
                                    style: getTextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      lineHeight: 16,
                                      color: AppColors.fieldHint,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _label('Full Name'),
                        const SizedBox(height: 6),
                        TextField(
                          controller: controller.fullNameController,
                          decoration: _fieldDecoration(hintText: 'John Smith'),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Business Information',
                          style: getTextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            lineHeight: 24,
                            color: AppColors.uiTitle,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Divider(height: 1, color: AppColors.dividerColor),
                        const SizedBox(height: 16),
                        _label('Location'),
                        const SizedBox(height: 6),
                        TextField(
                          controller: controller.businessLocationController,
                          decoration: _fieldDecoration(
                            hintText: 'Toronto, Canada',
                          ),
                        ),
                        const SizedBox(height: 18),
                        _twoCol(
                          _fieldGroup(
                            label: 'Zipcode',
                            child: TextField(
                              controller: controller.zipcodeController,
                              decoration: _fieldDecoration(
                                hintText: '10001',
                              ),
                            ),
                          ),
                          _fieldGroup(
                            label: 'Prof Service Type',
                            child: Obx(
                              () => DropdownButtonFormField<String>(
                                initialValue:
                                    controller.selectedProfServiceType.value,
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
                                            fontSize: 13,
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
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: CustomAppButton(
                            text: 'Save & Continue',
                            onPressed: controller.saveAndContinue,
                            fillColor: AppColors.primarybutton,
                            textColor: AppColors.textWhite,
                            suffixIcon: null,
                            fontSize: 15,
                            radious: 14,
                            showShadow: false,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: RichText(
                      text: TextSpan(
                        text: 'Already have an account? ',
                        style: getTextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          lineHeight: 18,
                          color: AppColors.uiTitle,
                        ),
                        children: [
                          TextSpan(
                            text: 'Sign in',
                            style: getTextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              lineHeight: 18,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fieldGroup({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Widget _twoCol(Widget left, Widget right) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 580) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              left,
              const SizedBox(height: 18),
              right,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: left),
            const SizedBox(width: 12),
            Expanded(child: right),
          ],
        );
      },
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: getTextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        lineHeight: 18,
        color: AppColors.uiTitle,
      ),
    );
  }

  InputDecoration _fieldDecoration({String? hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: getTextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        lineHeight: 18,
        color: AppColors.fieldHint,
      ),
      filled: true,
      fillColor: AppColors.cardGroupBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.fieldBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.cardBorderActive),
      ),
    );
  }
}
