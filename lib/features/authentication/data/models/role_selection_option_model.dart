import 'package:flutter/material.dart';

class RoleSelectionOptionModel {
  const RoleSelectionOptionModel({
    required this.title,
    required this.subtitle,
    required this.role,
    required this.userType,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String role;
  final String userType;
  final IconData icon;

  bool get isProfessional => role == 'professional';
}
