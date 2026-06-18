import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:biovue/core/common/widgets/profile_placeholder_widgets.dart';
import 'package:biovue/core/models/user_model.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/presentation/screens/massage_details.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

class PreHiredInquiriesScreen extends StatelessWidget {
  const PreHiredInquiriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inquiries = List.generate(
      3,
      (index) => const _InquiryItem(
        name: "Esther Howard",
        time: "10 Min Ago",
        role: "David Chen",
        goal: "Muscle Gain",
        message:
            "Do I Need A Full Gym Membership For This Or Can I Work From Home?",
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFE9EEEF),
      drawer: const GlobalAppDrawer(),
      appBar: GlobalAppBar(
        showMenuIcon: true,
        hasNotification: true,
        showUserActions: true,
        notificationDestination: AppBarNotificationDestination.trainer,
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 12.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Messages",
                style: getTextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  lineHeight: 24,
                  color: AppColors.uiBody,
                ),
              ),
              SizedBox(height: 3.sp),
              Text(
                "Communicate with your clients and support their progress.",
                style: getTextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  lineHeight: 14,
                  color: AppColors.uiMuted,
                ),
              ),
              SizedBox(height: 12.sp),
              Expanded(
                child: ListView.separated(
                  itemCount: inquiries.length,
                  separatorBuilder: (_, __) => Divider(
                    color: AppColors.uiBorder,
                    height: 14.sp,
                  ),
                  itemBuilder: (context, index) => InkWell(
                    onTap: () => Get.to(
                      () => MassageDetailsScreen(
                        user: UserModel(
                          id: 1,
                          name: inquiries[index].name,
                          email: "user@example.com",
                          status: true,
                          termsAccepted: 1,
                          userType: "individual",
                          createdAt: "",
                          updatedAt: "",
                        ),
                      ),
                    ),
                    child: _InquiryCard(item: inquiries[index]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InquiryCard extends StatelessWidget {
  final _InquiryItem item;

  const _InquiryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppProfileAvatar(
          radius: 18.sp,
        ),
        SizedBox(width: 8.sp),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      style: getTextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        lineHeight: 18,
                        color: AppColors.uiTitle,
                      ),
                    ),
                  ),
                  Text(
                    item.time,
                    style: getTextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w400,
                      lineHeight: 14,
                      color: AppColors.uiMuted,
                    ).copyWith(fontStyle: FontStyle.italic),
                  ),
                ],
              ),
              SizedBox(height: 6.sp),
              Row(
                children: [
                  _TagPill(
                    text: item.role,
                    background: const Color(0xFFEEEAFF),
                    border: const Color(0xFFB5A4FF),
                    textColor: const Color(0xFF8467FF),
                  ),
                  SizedBox(width: 6.sp),
                  _TagPill(
                    text: item.goal,
                    background: const Color(0xFFFFF2E2),
                    border: const Color(0xFFF0B56A),
                    textColor: const Color(0xFFE28A19),
                  ),
                ],
              ),
              SizedBox(height: 6.sp),
              Text(
                "\"${item.message}\"",
                style: getTextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w400,
                  lineHeight: 14,
                  color: AppColors.uiMuted,
                ).copyWith(fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TagPill extends StatelessWidget {
  final String text;
  final Color background;
  final Color border;
  final Color textColor;

  const _TagPill({
    required this.text,
    required this.background,
    required this.border,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 5.sp),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(100.sp),
        border: Border.all(color: border, width: 0.8),
      ),
      child: Text(
        text,
        style: getTextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          lineHeight: 12,
          color: textColor,
        ),
      ),
    );
  }
}

class _InquiryItem {
  final String name;
  final String time;
  final String role;
  final String goal;
  final String message;

  const _InquiryItem({
    required this.name,
    required this.time,
    required this.role,
    required this.goal,
    required this.message,
  });
}
