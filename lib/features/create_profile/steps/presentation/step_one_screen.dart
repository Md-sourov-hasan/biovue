import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/create_profile/steps/controller/create_profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';


class StepOneScreen extends StatelessWidget {
  const StepOneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.isRegistered<CreateProfileController>()
        ? Get.find<CreateProfileController>()
        : Get.put(CreateProfileController(), permanent: true);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: 20.w).copyWith(top: 16.h),
              child: _StepHeader(controller: c),
            ),
            SizedBox(height: 16.h),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _PageHeading(text: c.stepOnePageHeading),
                    SizedBox(height: 18.h),
                    _TermsCard(controller: c),
                    SizedBox(height: 14.h),
                    _AgreementCheckbox(controller: c),
                    SizedBox(height: 28.h),
                  ],
                ),
              ),
            ),


            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w)
                  .copyWith(bottom: 24.h, top: 8.h),
              child: _ContinueButton(controller: c),
            ),
          ],
        ),
      ),
    );
  }
}



class _StepHeader extends StatelessWidget {
  final CreateProfileController controller;
  const _StepHeader({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              controller.stepLabel(1),
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.stepLabel,
                letterSpacing: 0.6,
              ),
            ),
            Text(
              controller.progressLabel(1),
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.stepLabel,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(6.r),
          child: LinearProgressIndicator(
            value: controller.progressPercentForStep(1) / 100,
            minHeight: 5.h,
            backgroundColor: AppColors.progressTrack,
            valueColor:
                const AlwaysStoppedAnimation<Color>(AppColors.progressBlue),
          ),
        ),
      ],
    );
  }
}


class _PageHeading extends StatelessWidget {
  final String text;
  const _PageHeading({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.heading,
        height: 1.4,
      ),
    );
  }
}



class _TermsCard extends StatelessWidget {
  final CreateProfileController controller;
  const _TermsCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 22.h),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(text: controller.stepOneSection1Title),
          SizedBox(height: 8.h),
          _BodyText(text: controller.stepOneSection1Body),
          SizedBox(height: 20.h),

          _SectionTitle(text: controller.stepOneSection2Title),
          SizedBox(height: 12.h),
          ...controller.stepOnePrivacyBullets
              .map((b) => _BulletRow(text: b))
              .toList(),
          SizedBox(height: 20.h),

          _SectionTitle(text: controller.stepOneSection3Title),
          SizedBox(height: 8.h),
          _BodyText(text: controller.stepOneSection3Body),
        ],
      ),
    );
  }
}


class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 15.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.sectionTitle,
        height: 1.3,
      ),
    );
  }
}



class _BodyText extends StatelessWidget {
  final String text;
  const _BodyText({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13.sp,
        color: AppColors.bodyText,
        height: 1.6,
      ),
    );
  }
}



class _BulletRow extends StatelessWidget {
  final String text;
  const _BulletRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24.w,
            height: 24.w,
            decoration: BoxDecoration(
              color: AppColors.bulletIconBg,
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Icon(
              Icons.check_rounded,
              size: 15.sp,
              color: AppColors.bulletIcon,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.bodyText,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class _AgreementCheckbox extends StatelessWidget {
  final CreateProfileController controller;
  const _AgreementCheckbox({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => GestureDetector(
        onTap: controller.toggleAgreement,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: controller.isAgreed.value
                  ? AppColors.checkActive
                  : AppColors.checkBorder,
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CustomCheckbox(isChecked: controller.isAgreed.value),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.stepOneAgreementTitle,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.agreementTitle,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      controller.stepOneAgreementSubtitle,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.agreementSub,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _CustomCheckbox extends StatelessWidget {
  final bool isChecked;
  const _CustomCheckbox({required this.isChecked});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 22.w,
      height: 22.w,
      margin: EdgeInsets.only(top: 2.h),
      decoration: BoxDecoration(
        color: isChecked ? AppColors.checkActive : Colors.transparent,
        borderRadius: BorderRadius.circular(5.r),
        border: Border.all(
          color: isChecked ? AppColors.checkActive : AppColors.checkBorder,
          width: 1.8,
        ),
      ),
      child: isChecked
          ? Icon(Icons.check_rounded, size: 14.sp, color: Colors.white)
          : const SizedBox.shrink(),
    );
  }
}


class _ContinueButton extends StatelessWidget {
  final CreateProfileController controller;
  const _ContinueButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () {
        final bool active = controller.isAgreed.value;
        final bool loading = controller.isSubmitting.value;

        return GestureDetector(
          onTap: loading ? null : controller.onContinueStepOne,
          child: SizedBox(
            width: double.infinity,
            height: 56.h,
            child: Container(
              decoration: BoxDecoration(
                color: loading
                    ? AppColors.teal.withOpacity(0.7)
                    : active
                        ? AppColors.teal
                        : AppColors.teal.withOpacity(0.55),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    loading ? 'Saving...' : 'Continue',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                      color: Colors.white,
                    ),
                  ),
                  if (!loading) ...[
                    SizedBox(width: 10.w),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 20.sp,
                      color: Colors.white,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
