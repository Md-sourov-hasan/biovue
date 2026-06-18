import 'package:flutter/material.dart';

class ProfileSettingVariables {
  ProfileSettingVariables._();

  static const String pageTitle = 'Profile Settings';
  static const String personalSectionTitle = 'Personal Information';
  static const String businessSectionTitle = 'Business Information';
  static const String passwordSectionTitle = 'Change Password';

  static const String uploadTitle = 'Upload a new profile image';
  static const String uploadSubtitle = 'JPG, PNG (Max 2MB)';
  static const String saveButtonLabel = 'Save Changes';

  static const String supplierNameKey = 'supplier_name';
  static const String emailKey = 'email';
  static const String businessNameKey = 'business_name';
  static const String businessAddressKey = 'business_address';
  static const String zipcodeKey = 'zipcode';
  static const String profServiceTypeKey = 'prof_service_type';
  static const String currentPasswordKey = 'current_password';
  static const String newPasswordKey = 'new_password';
  static const String confirmPasswordKey = 'confirm_password';

  static const Color pageBackground = Color(0xFFF4F5F7);
  static const Color cardBackground = Colors.white;
  static const Color titleColor = Color(0xFF1B2434);
  static const Color bodyColor = Color(0xFF2B3445);
  static const Color subtitleColor = Color(0xFF798294);
  static const Color inputHintColor = Color(0xFF96A0B1);
  static const Color borderColor = Color(0xFFCCD2DD);
  static const Color cameraIconColor = Color(0xFF0C8B93);
  static const Color uploadCircleColor = Color(0xFF20A7A8);

  static const LinearGradient saveButtonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF27AEB0), Color(0xFF0D94B7)],
  );

  static const double maxContentWidth = 560;
  static const double pageHorizontalPadding = 14;
  static const double pageVerticalPadding = 14;
  static const double cardRadius = 16;
  static const double inputRadius = 16;
  static const double buttonRadius = 14;
}
