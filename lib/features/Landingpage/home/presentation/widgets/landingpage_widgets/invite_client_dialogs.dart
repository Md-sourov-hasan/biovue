import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class InviteClientDialogs {
  const InviteClientDialogs._();

  static void show(BuildContext context) {
    _showInviteStep1(context);
  }
}

void _showInviteStep1(BuildContext context, {String? initialEmail}) {
  final emailController = TextEditingController(text: initialEmail ?? "");
  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          final isEnabled = emailController.text.trim().isNotEmpty;
          return _InviteDialogShell(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Invite Client",
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    lineHeight: 22,
                    color: AppColors.uiTitle,
                  ),
                ),
                SizedBox(height: 12.sp),
                Text(
                  "EMAIL ADDRESS",
                  style: getTextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    lineHeight: 14,
                    color: AppColors.uiMuted,
                  ).copyWith(letterSpacing: 0.4),
                ),
                SizedBox(height: 8.sp),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.email_outlined,
                      color: AppColors.uiBulletMuted,
                      size: 18.sp,
                    ),
                    hintText: "client@email.com",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.sp),
                      borderSide: const BorderSide(color: AppColors.uiBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.sp),
                      borderSide: const BorderSide(color: AppColors.uiBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.sp),
                      borderSide:
                          const BorderSide(color: AppColors.primarybutton),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                SizedBox(height: 14.sp),
                _DialogButton(
                  label: "Send Invitation",
                  isPrimary: true,
                  isDisabled: !isEnabled,
                  onPressed: () {
                    if (!isEnabled) return;
                    Get.back();
                    _showInviteStep2(
                      context,
                      email: emailController.text.trim(),
                    );
                  },
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

void _showInviteStep2(BuildContext context, {required String email}) {
  final displayName = _displayNameFromEmail(email);
  bool isChecked = false;
  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return _InviteDialogShell(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Review & Permissions",
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    lineHeight: 22,
                    color: AppColors.uiTitle,
                  ),
                ),
                SizedBox(height: 6.sp),
                Text(
                  "Confirm invitation details for your new client.",
                  style: getTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    lineHeight: 16,
                    color: AppColors.uiSubtitle,
                  ),
                ),
                SizedBox(height: 12.sp),
                Container(
                  padding: EdgeInsets.all(12.sp),
                  decoration: BoxDecoration(
                    color: AppColors.uiSurface,
                    borderRadius: BorderRadius.circular(10.sp),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.person_outline,
                        color: AppColors.primarybutton,
                        size: 20.sp,
                      ),
                      SizedBox(width: 10.sp),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              style: getTextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                lineHeight: 18,
                                color: AppColors.uiTitle,
                              ),
                            ),
                            SizedBox(height: 2.sp),
                            Text(
                              email,
                              style: getTextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                lineHeight: 16,
                                color: AppColors.uiMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12.sp),
                Container(
                  padding: EdgeInsets.all(10.sp),
                  decoration: BoxDecoration(
                    color: AppColors.uiModalSurface,
                    borderRadius: BorderRadius.circular(10.sp),
                    border: Border.all(color: AppColors.uiBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: isChecked,
                        onChanged: (value) {
                          setState(() {
                            isChecked = value ?? false;
                          });
                        },
                        activeColor: AppColors.primarybutton,
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: 4.sp),
                          child: Text(
                            "I confirm this client has agreed to share wellness data with me for coaching purposes.",
                            style: getTextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              lineHeight: 14,
                              color: AppColors.uiBody,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 14.sp),
                Row(
                  children: [
                    Expanded(
                      child: _DialogButton(
                        label: "Back",
                        isPrimary: false,
                        onPressed: () {
                          Navigator.of(context).pop();
                          _showInviteStep1(
                            context,
                            initialEmail: email,
                          );
                        },
                      ),
                    ),
                    SizedBox(width: 10.sp),
                    Expanded(
                      child: _DialogButton(
                        label: "Confirm & Send",
                        isPrimary: true,
                        isDisabled: !isChecked,
                        onPressed: () {
                          if (!isChecked) return;
                          Navigator.of(context).pop();
                          _showInviteStep3(context);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

void _showInviteStep3(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) {
      return _InviteDialogShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(12.sp),
                child: Container(
                  height: 26.sp,
                  width: 26.sp,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.uiBorder),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close,
                    size: 16.sp,
                    color: AppColors.uiMuted,
                  ),
                ),
              ),
            ),
            SizedBox(height: 4.sp),
            Container(
              height: 100.sp,
              width: 100.sp,
              child: Lottie.asset("assets/images/Success.json"),
            ),
            SizedBox(height: 12.sp),
            Text(
              "Invitation sent successfully",
              style: getTextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                lineHeight: 20,
                color: AppColors.uiTitle,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 6.sp),
            Text(
              "The client will appear in your list once they accept the invite.",
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                lineHeight: 16,
                color: AppColors.uiSubtitle,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 14.sp),
            _DialogButton(
              label: "View Clients",
              isPrimary: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
            SizedBox(height: 10.sp),
            _DialogButton(
              label: "Invite Another Client",
              isPrimary: false,
              onPressed: () {
                Navigator.of(context).pop();
                _showInviteStep1(context);
              },
            ),
          ],
        ),
      );
    },
  );
}

class _InviteDialogShell extends StatelessWidget {
  final Widget child;

  const _InviteDialogShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.all(20.sp),
      backgroundColor: AppColors.uiModalSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.sp),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.sp),
        child: child,
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;
  final bool isDisabled;

  const _DialogButton({
    required this.label,
    required this.onPressed,
    required this.isPrimary,
    this.isDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isPrimary ? AppColors.primarybutton : Colors.white;
    final borderColor = isPrimary ? Colors.transparent : AppColors.uiBorder;
    final textColor = isPrimary ? Colors.white : AppColors.uiBody;
    final effectiveBg =
        isDisabled ? backgroundColor.withOpacity(0.35) : backgroundColor;
    final effectiveText = isDisabled ? textColor.withOpacity(0.6) : textColor;

    return InkWell(
      onTap: isDisabled ? null : onPressed,
      borderRadius: BorderRadius.circular(10.sp),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 12.sp),
        decoration: BoxDecoration(
          color: effectiveBg,
          borderRadius: BorderRadius.circular(10.sp),
          border: Border.all(color: borderColor),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: getTextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            lineHeight: 16,
            color: effectiveText,
          ),
        ),
      ),
    );
  }
}

String _displayNameFromEmail(String email) {
  final local = email.split("@").first.trim();
  if (local.isEmpty) return "New Client";
  final sanitized = local.replaceAll(RegExp(r"[^a-zA-Z0-9._-]"), " ");
  final parts = sanitized.split(RegExp(r"[._-]+")).where((p) => p.isNotEmpty);
  final words =
      parts.map((part) => part[0].toUpperCase() + part.substring(1)).toList();
  if (words.isEmpty) return "New Client";
  return words.join(" ");
}
