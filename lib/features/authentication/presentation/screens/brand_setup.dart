import 'dart:io';

import 'package:biovue/core/utils/constants/app_texts.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sizer/sizer.dart';

class BrandSetupScreen extends StatefulWidget {
  const BrandSetupScreen({super.key});

  @override
  State<BrandSetupScreen> createState() => _BrandSetupScreenState();
}

class _BrandSetupScreenState extends State<BrandSetupScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  File? _selectedProfileImage;

  Future<void> _onCameraIconTap() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text("Gallery"),
                onTap: () =>
                    Navigator.of(sheetContext).pop(ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text("Camera"),
                onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
              ),
            ],
          ),
        );
      },
    );

    if (source == null) return;
    final XFile? pickedFile = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (pickedFile == null || !mounted) return;

    setState(() => _selectedProfileImage = File(pickedFile.path));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            children: [
              const SizedBox(height: 24),
              SizedBox(
                width: 108.49148559570312,
                height: 59.2530403137207,
                child: Image.asset(
                  "assets/icons/logo.png",
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: 1.6.h),
              Center(
                child: _Card(
                  child: _BrandSetupCardContent(
                    profileImage: _selectedProfileImage,
                    onCameraTap: _onCameraIconTap,
                  ),
                ),
              ),
              SizedBox(height: 1.4.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: SizedBox(
        width: double.infinity,
        height: 615,
        child: Container(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 6),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(16),
            border: const Border(
              top: BorderSide(
                color: Color(0xFFF3F4F6),
                width: 1,
              ),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A000000),
                offset: Offset(0, 1),
                blurRadius: 2,
                spreadRadius: -1,
              ),
              BoxShadow(
                color: Color(0x1A000000),
                offset: Offset(0, 1),
                blurRadius: 3,
                spreadRadius: 0,
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _BrandSetupCardContent extends StatelessWidget {
  final File? profileImage;
  final VoidCallback onCameraTap;

  const _BrandSetupCardContent({
    required this.profileImage,
    required this.onCameraTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 193,
          height: 30,
          child: Transform.translate(
            offset: const Offset(0, -1),
            child: Text(
              "Personal Information",
              style: GoogleFonts.inter(
                color: const Color(0xFF101828),
                fontSize: 19,
                fontWeight: FontWeight.w500,
                height: 30 / 19,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
        SizedBox(height: 1.35.h),
        const Divider(height: 1, thickness: 1, color: Color(0xFFE4E7EC)),
        SizedBox(height: 1.55.h),
        _SectionLabel(
          "Profile Image",
          width: 305,
          height: 22,
          style: GoogleFonts.inter(
            color: const Color(0xFF364153),
            fontSize: 15,
            fontWeight: FontWeight.w500,
            height: 22 / 15,
            letterSpacing: 0,
          ),
        ),
        SizedBox(height: 1.25.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _ProfileImagePreview(
              initials: "SP",
              imageFile: profileImage,
              onCameraTap: onCameraTap,
            ),
            SizedBox(width: 3.2.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 194,
                    height: 22,
                    child: Text(
                      "Upload a new profile image",
                      style: GoogleFonts.inter(
                        color: const Color(0xFF101828),
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        height: 22 / 15,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                  SizedBox(height: 0.35.h),
                  SizedBox(
                    width: 184,
                    height: 18,
                    child: Text(
                      "JPG, PNG (Max 2MB)",
                      style: GoogleFonts.inter(
                        color: const Color(0xFF6A7282),
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        height: 18 / 13,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 2.25.h),
        _SectionLabel(
          "Supplier Name",
          width: 305,
          height: 22,
          style: GoogleFonts.inter(
            color: const Color(0xFF364153),
            fontSize: 15,
            fontWeight: FontWeight.w500,
            height: 22 / 15,
            letterSpacing: 0,
          ),
        ),
        SizedBox(height: 0.95.h),
        const _OutlinedTextField(hint: "John Smith"),
        SizedBox(height: 2.35.h),
        SizedBox(
          width: 195,
          height: 30,
          child: Transform.translate(
            offset: const Offset(0, -1),
            child: Text(
              "Business Information",
              style: GoogleFonts.inter(
                color: const Color(0xFF101828),
                fontSize: 19,
                fontWeight: FontWeight.w500,
                height: 30 / 19,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
        SizedBox(height: 1.35.h),
        const Divider(height: 1, thickness: 1, color: Color(0xFFE4E7EC)),
        SizedBox(height: 1.55.h),
        _SectionLabel(
          "Business Name",
          width: 305,
          height: 22,
          style: GoogleFonts.inter(
            color: const Color(0xFF364153),
            fontSize: 15,
            fontWeight: FontWeight.w500,
            height: 22 / 15,
            letterSpacing: 0,
          ),
        ),
        SizedBox(height: 0.95.h),
        _OutlinedTextField(
          hint: "Premium Supplements Co.",
          hintWidth: 215,
          hintHeight: 21,
          hintStyle: GoogleFonts.inter(
            fontSize: 17,
            fontWeight: FontWeight.w400,
            height: 1,
            letterSpacing: 0,
            color: const Color(0x800A0A0A),
          ),
        ),
        SizedBox(height: 2.25.h),
        const Divider(height: 1, thickness: 1, color: Color(0xFFE4E7EC)),
        SizedBox(height: 1.85.h),
        Align(
          alignment: Alignment.center,
          child: SizedBox(
            width: 305,
            height: 52,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: const Color(0xFF0FA4A9),
                foregroundColor: Colors.white,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: Text(
                "Save & Continue",
                style: AppTextStyles.bodySemiBold.copyWith(
                  fontSize: 15.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final double? width;
  final double? height;

  const _SectionLabel(
    this.text, {
    this.style,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final label = Text(
      text,
      style: style ??
          AppTextStyles.bodySemiBold.copyWith(
            fontSize: 13.sp,
            color: const Color(0xFF374151),
          ),
    );

    return Align(
      alignment: Alignment.centerLeft,
      child: width != null || height != null
          ? SizedBox(
              width: width,
              height: height,
              child: label,
            )
          : label,
    );
  }
}

class _OutlinedTextField extends StatelessWidget {
  final String hint;
  final TextStyle? hintStyle;
  final double? hintWidth;
  final double? hintHeight;

  const _OutlinedTextField({
    required this.hint,
    this.hintStyle,
    this.hintWidth,
    this.hintHeight,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 305,
      height: 50,
      child: TextField(
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color(0xFFFAFAFB),
          hint: (hintWidth != null || hintHeight != null)
              ? SizedBox(
                  width: hintWidth,
                  height: hintHeight,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      hint,
                      style: hintStyle ??
                          AppTextStyles.body.copyWith(
                            fontSize: 15.sp,
                            color: const Color(0xFF8B8B8B),
                          ),
                    ),
                  ),
                )
              : Text(
                  hint,
                  style: hintStyle ??
                      AppTextStyles.body.copyWith(
                        fontSize: 12.sp,
                        color: const Color(0xFF8B8B8B),
                      ),
                ),
          contentPadding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: Color(0xFFE5E7EB),
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: AppColors.primarybutton,
              width: 1,
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: Color(0xFFE5E7EB),
              width: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileImagePreview extends StatelessWidget {
  final String initials;
  final File? imageFile;
  final VoidCallback onCameraTap;

  const _ProfileImagePreview({
    required this.initials,
    required this.imageFile,
    required this.onCameraTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 11.h,
      width: 11.h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 11.h,
            width: 11.h,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF5B9FED),
                  Color(0xFF51A2FF),
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 9,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: imageFile != null
                ? ClipOval(
                    child: Image.file(
                      imageFile!,
                      fit: BoxFit.cover,
                      width: 11.h,
                      height: 11.h,
                    ),
                  )
                : Text(
                    initials,
                    style: AppTextStyles.titleBold.copyWith(
                      fontSize: 18.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              height: 4.h,
              width: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFF5A9AE8),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onCameraTap,
                  customBorder: const CircleBorder(),
                  child: const Center(
                    child: Icon(
                      Icons.camera_alt_outlined,
                      color: Colors.white,
                      size: 15,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
