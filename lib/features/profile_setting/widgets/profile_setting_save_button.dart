import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../data/profile_setting_variables.dart';

class ProfileSettingSaveButton extends StatelessWidget {
  const ProfileSettingSaveButton({
    super.key,
    required this.onPressed,
    this.isSubmitting = false,
  });

  final VoidCallback onPressed;
  final bool isSubmitting;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: ProfileSettingVariables.saveButtonGradient,
          borderRadius:
              BorderRadius.circular(ProfileSettingVariables.buttonRadius),
        ),
        child: ElevatedButton(
          onPressed: isSubmitting ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                ProfileSettingVariables.buttonRadius,
              ),
            ),
            padding: EdgeInsets.symmetric(vertical: 12.h),
          ),
          child: isSubmitting
              ? SizedBox(
                  width: 22.w,
                  height: 22.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  ProfileSettingVariables.saveButtonLabel,
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }
}
