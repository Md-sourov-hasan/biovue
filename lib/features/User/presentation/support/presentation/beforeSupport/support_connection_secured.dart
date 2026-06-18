import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/presentation/support/models/support_professional.dart';
import 'package:biovue/features/User/widgets/user_appbar.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SupportConnectionSecuredScreen extends StatelessWidget {
  const SupportConnectionSecuredScreen({
    super.key,
    required this.coach,
  });

  final SupportProfessional coach;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5ECEF),
      appBar: UserSectionAppBar(
        backLabel: 'Back to Dashboard',
        onBack: Get.back,
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 22, 14, 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFBED2FF)),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: 0,
                    top: 0,
                    child: InkWell(
                      onTap: Get.back,
                      child: Container(
                        height: 30,
                        width: 30,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF0F3F5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 19,
                          color: Color(0xFF7A8797),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: 86,
                          width: 86,
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCE8FF),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.check_circle_outline,
                            size: 34,
                            color: AppColors.subscriptionTitle,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Connection Secured',
                          style: appBoldStyle(
                            fontSize: 40 / 2,
                            lineHeight: 24,
                            color: AppColors.uiTitle,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'You are now synced with ${coach.name}. Your projection data is being shared securely.',
                          textAlign: TextAlign.center,
                          style: appRegularStyle(
                            fontSize: 15 / 1.2,
                            lineHeight: 22,
                            color: const Color(0xFF4F5D70),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: CustomAppButton(
                            text: 'Back to Dashboard',
                            onPressed: () {
                              Get.offAllNamed(AppRoute.getUserDashboard());
                            },
                            fillColor: const Color(0xFF18A8AA),
                            textColor: Colors.white,
                            suffixIcon: null,
                            fontSize: 18 / 1.2,
                            radious: 12,
                            showShadow: false,
                          ),
                        ),
                      ],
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
