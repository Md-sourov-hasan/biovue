import 'package:flutter/material.dart';

class MyProductScreenVariables {
  MyProductScreenVariables._();

  static const String title = 'My Products';
  static const String searchHint = 'Search products...';
  static const String addButtonLabel = 'Add';
  static const String statusAll = 'All Status';
  static const String statusActive = 'Active';
  static const String statusDraft = 'Draft';

  static const Color backgroundColor = Color(0xFFF4F5F7);
  static const Color cardColor = Color(0xFFFFFFFF);
  static const Color primaryTextColor = Color(0xFF141B2D);
  static const Color secondaryTextColor = Color(0xFF6F7888);
  static const Color borderColor = Color(0xFFD3D8E0);
  static const Color addButtonColor = Color(0xFF26A6A2);
  static const Color statusActiveBg = Color(0xFFD6F3E5);
  static const Color statusActiveText = Color(0xFF0B844B);
  static const Color statusDraftBg = Color(0xFFE9EBEF);
  static const Color statusDraftText = Color(0xFF616A7C);

  static const double maxContentWidth = 760;
}

const List<String> myProductStatusOptions = <String>[
  MyProductScreenVariables.statusAll,
  MyProductScreenVariables.statusActive,
  MyProductScreenVariables.statusDraft,
];
