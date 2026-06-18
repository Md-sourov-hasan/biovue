import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/coming_soon_dialog.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

class NutritionistDashboard extends StatefulWidget {
  const NutritionistDashboard({super.key});

  @override
  State<NutritionistDashboard> createState() => _NutritionistDashboardState();
}

class _NutritionistDashboardState extends State<NutritionistDashboard> {
  bool _dialogShown = false;
  bool _isLoggingOut = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dialogShown) {
      return;
    }
    _dialogShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      showComingSoonDialog(
        title: 'Nutritionist Upgrade Coming Soon',
        message:
            'The nutritionist module is still being upgraded. This experience will be available soon in the current Biovue theme.',
      );
    });
  }

  Future<void> _handleBackToHome() async {
    if (_isLoggingOut) {
      return;
    }

    setState(() {
      _isLoggingOut = true;
    });

    try {
      await StorageService.logoutUser();
      if (!mounted) {
        return;
      }
      Get.offAllNamed(AppRoute.getHomepage());
    } finally {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoggingOut = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(18.sp),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(18.sp),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18.sp),
                border: Border.all(color: AppColors.uiBorder),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.uiCardShadow,
                    blurRadius: 14.sp,
                    offset: Offset(0, 8.sp),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 30.sp,
                    height: 30.sp,
                    decoration: BoxDecoration(
                      color: AppColors.uiHighlightBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.restaurant_menu_outlined,
                      size: 16.sp,
                      color: AppColors.primarybutton,
                    ),
                  ),
                  SizedBox(height: 14.sp),
                  Text(
                    'Nutritionist Dashboard',
                    textAlign: TextAlign.center,
                    style: getTextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      lineHeight: 26,
                      color: AppColors.uiTitle,
                    ),
                  ),
                  SizedBox(height: 8.sp),
                  Text(
                    'We are still upgrading this module. More features are coming soon.',
                    textAlign: TextAlign.center,
                    style: getTextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      lineHeight: 18,
                      color: AppColors.uiSubtitle,
                    ),
                  ),
                  SizedBox(height: 18.sp),
                  SizedBox(
                    width: double.infinity,
                    child: CustomAppButton(
                      text: 'Back to Home',
                      onPressed: _handleBackToHome,
                      isLoading: _isLoggingOut,
                      fillColor: AppColors.primarybutton,
                      textColor: Colors.white,
                      prefixIcon: Icons.home_outlined,
                      prefixIconSize: 20,
                      suffixIcon: null,
                      fontSize: 15,
                      radious: 14,
                      showShadow: false,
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
}
