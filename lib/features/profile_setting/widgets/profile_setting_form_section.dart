import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controller/profile_setting_controller.dart';
import '../data/profile_setting_models.dart';
import 'profile_setting_input_field.dart';
import 'profile_setting_section_card.dart';

class ProfileSettingFormSection extends StatelessWidget {
  const ProfileSettingFormSection({
    super.key,
    required this.section,
    required this.controller,
    this.topChild,
  });

  final ProfileSettingSectionConfig section;
  final ProfileSettingController controller;
  final Widget? topChild;

  @override
  Widget build(BuildContext context) {
    return ProfileSettingSectionCard(
      title: section.title,
      child: Column(
        children: <Widget>[
          if (topChild != null) ...<Widget>[
            topChild!,
            SizedBox(height: 14.h),
          ],
          ...List<Widget>.generate(section.fields.length, (int index) {
            final config = section.fields[index];
            final textController = controller.controllerOf(config.key);
            final Widget field = ProfileSettingInputField(
              label: config.label,
              hint: config.hint,
              controller: textController,
              keyboardType: config.keyboardType,
              maxLines: config.maxLines,
              readOnly: config.readOnly,
            );

            return Padding(
              padding: EdgeInsets.only(
                  bottom: index == section.fields.length - 1 ? 0 : 12.h),
              child: field,
            );
          }),
        ],
      ),
    );
  }
}
