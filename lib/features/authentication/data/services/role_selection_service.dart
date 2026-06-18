import 'package:biovue/features/authentication/data/models/role_selection_option_model.dart';
import 'package:flutter/material.dart';

class RoleSelectionService {
  const RoleSelectionService();

  List<RoleSelectionOptionModel> getRoleOptions() {
    return const <RoleSelectionOptionModel>[
      RoleSelectionOptionModel(
        title: 'Individual',
        subtitle: 'I want to track my wellness and improve my health',
        role: 'individual',
        userType: 'individual',
        icon: Icons.person_outline,
      ),
      RoleSelectionOptionModel(
        title: 'Business',
        subtitle: "I'm a coach, trainer, or wellness professional",
        role: 'professional',
        userType: 'professional',
        icon: Icons.business_outlined,
      ),
    ];
  }
}
