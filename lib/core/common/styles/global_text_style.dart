import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';


const double bold = 24.0;
const double regular = 14.0;
const double semibold = 16.0;
const double medium = 12.0;








TextStyle getTextStyle({
  double fontSize = 14.0,
  FontWeight fontWeight = FontWeight.w400,
  double lineHeight = 21.0,
  TextAlign textAlign = TextAlign.center,
  Color color = Colors.black,
}) {
  return GoogleFonts.poppins(
    fontSize: fontSize.sp,
    fontWeight: fontWeight,
    height: lineHeight / fontSize,
    color: color,
  );
}

TextStyle appTextStyle({
  required double fontSize,
  FontWeight fontWeight = FontWeight.w400,
  double? lineHeight =600,
  Color color = Colors.black,
}) {
  return getTextStyle(
    fontSize: fontSize,
    fontWeight: fontWeight,
    lineHeight: lineHeight ?? fontSize,
    color: color,
  );
}

TextStyle appRegularStyle({
   double fontSize = regular,
  double? lineHeight,
  Color color = Colors.black,
}) {
  return appTextStyle(
    fontSize: fontSize,
    fontWeight: FontWeight.w400,
    lineHeight: lineHeight,
    color: color,
  );
}

TextStyle appMediumStyle({
   double fontSize = medium,
  double? lineHeight,
  Color color = Colors.black,
}) {
  return appTextStyle(
    fontSize: fontSize,
    fontWeight: FontWeight.w500,
    lineHeight: lineHeight,
    color: color,
  );
}

TextStyle appSemiBoldStyle({
   double fontSize = semibold,
  double? lineHeight,
  Color color = Colors.black,
}) {
  return appTextStyle(
    fontSize: fontSize,
    fontWeight: FontWeight.w600,
    lineHeight: lineHeight,
    color: color,
  );
}

TextStyle appBoldStyle({
   double fontSize = bold,
  double? lineHeight,
  Color color = Colors.black,
}) {
  return appTextStyle(
    fontSize: fontSize,
    fontWeight: FontWeight.w700,
    lineHeight: lineHeight,
    color: color,
  );
}
