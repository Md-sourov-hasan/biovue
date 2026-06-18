
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppText {
  AppText._();

  static const String appName = '';
}

class AppTextSizes {
  AppTextSizes._();

  static const double xs = 10;
  static const double sm = 12;
  static const double md = 14;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double display = 32;
}

class AppTextStyles {
  AppTextStyles._();



//Roboto textstyle
  static TextStyle roboto({
    double size = AppTextSizes.md,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double height = 1.2,
    double? letterSpacing,
  }) {
    return GoogleFonts.roboto(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }


//Poppins textstyle
  static TextStyle poppins({
    double size = AppTextSizes.md,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double height = 1.2,
    double? letterSpacing,
  }) {
    return GoogleFonts.poppins(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }
//title style
  static TextStyle title = poppins(
    size: AppTextSizes.xl,
    weight: FontWeight.w600,
    height: 1.3,
  );

//title Bold style
  static TextStyle titleBold = poppins(
    size: AppTextSizes.xl,
    weight: FontWeight.w700,
    height: 1.3,
  );
//body style
  static TextStyle body = roboto(
    size: AppTextSizes.md,
    weight: FontWeight.w400,
    height: 1.4,
  );
//body style medieum
  static TextStyle bodyMedium = roboto(
    size: AppTextSizes.md,
    weight: FontWeight.w500,
    height: 1.4,
  );

  //body semibold

  static TextStyle bodySemiBold = roboto(
    size: AppTextSizes.md,
    weight: FontWeight.w600,
    height: 1.4,
  );

  static TextStyle bodyBold = roboto(
    size: AppTextSizes.md,
    weight: FontWeight.w700,
    height: 1.4,
  );

  static TextStyle caption = roboto(
    size: AppTextSizes.sm,
    weight: FontWeight.w400,
    height: 1.3,
  );

  static TextStyle captionSemiBold = roboto(
    size: AppTextSizes.sm,
    weight: FontWeight.w600,
    height: 1.3,
  );

  static TextStyle captionBold = roboto(
    size: AppTextSizes.sm,
    weight: FontWeight.w700,
    height: 1.3,
  );
}
