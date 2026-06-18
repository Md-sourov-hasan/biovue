import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/presentation/settings/widgets/settings_text_chip.dart';
import 'package:flutter/material.dart';

class UserProfileSectionShell extends StatelessWidget {
  const UserProfileSectionShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE6F0)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0D0F172A),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class UserProfileResponsiveRow extends StatelessWidget {
  const UserProfileResponsiveRow({
    super.key,
    required this.left,
    required this.right,
    this.spacing = 12,
  });

  final Widget left;
  final Widget right;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth < 680) {
          return Column(
            children: <Widget>[
              left,
              SizedBox(height: spacing),
              right,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: left),
            SizedBox(width: spacing),
            Expanded(child: right),
          ],
        );
      },
    );
  }
}

class UserProfileLabeledField extends StatelessWidget {
  const UserProfileLabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.focusNode,
    this.hintText,
    this.keyboardType,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String? hintText;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: appRegularStyle(
            fontSize: 13.5,
            lineHeight: 16,
            color: AppColors.uiTitle,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF9FBFD),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFD6E2EE)),
          ),
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: appRegularStyle(
              fontSize: 13.5,
              lineHeight: 18,
              color: const Color(0xFF425466),
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: appRegularStyle(
                fontSize: 13.5,
                lineHeight: 18,
                color: const Color(0xFF97A6B5),
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class UserProfileDropdownField extends StatelessWidget {
  const UserProfileDropdownField({
    super.key,
    required this.label,
    required this.options,
    required this.onChanged,
    this.value,
    this.hintText,
  });

  final String label;
  final List<String> options;
  final String? value;
  final String? hintText;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final String? resolvedValue =
        (value == null || value!.trim().isEmpty) ? null : value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: appRegularStyle(
            fontSize: 13.5,
            lineHeight: 16,
            color: AppColors.uiTitle,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF9FBFD),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFD6E2EE)),
          ),
          child: DropdownButtonFormField<String>(
            key: ValueKey<String?>(resolvedValue),
            initialValue: resolvedValue,
            isExpanded: true,
            onChanged: onChanged,
            decoration: const InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
            ),
            hint: Text(
              hintText ?? 'Select',
              style: appRegularStyle(
                fontSize: 13.5,
                lineHeight: 18,
                color: const Color(0xFF97A6B5),
              ),
            ),
            items: options
                .map(
                  (String option) => DropdownMenuItem<String>(
                    value: option,
                    child: Text(
                      option,
                      style: appRegularStyle(
                        fontSize: 13.5,
                        lineHeight: 18,
                        color: const Color(0xFF425466),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

class UserProfileChipSelector extends StatelessWidget {
  const UserProfileChipSelector({
    super.key,
    required this.label,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
  });

  final String label;
  final List<String> options;
  final String selectedValue;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: appRegularStyle(
            fontSize: 13.5,
            lineHeight: 16,
            color: AppColors.uiTitle,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options
              .map(
                (String option) => SettingsTextChip(
                  label: option,
                  active: selectedValue == option,
                  onTap: () => onSelected(option),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class UserProfileInlineChipSelector extends StatelessWidget {
  const UserProfileInlineChipSelector({
    super.key,
    required this.label,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
  });

  final String label;
  final List<String> options;
  final String selectedValue;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Text(
          label,
          style: appRegularStyle(
            fontSize: 13.5,
            lineHeight: 16,
            color: AppColors.uiTitle,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: options
                    .map(
                      (String option) => Padding(
                        padding: EdgeInsets.only(
                          left: option == options.first ? 0 : 8,
                        ),
                        child: SettingsTextChip(
                          label: option,
                          active: selectedValue == option,
                          onTap: () => onSelected(option),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class UserProfileChoiceGrid extends StatelessWidget {
  const UserProfileChoiceGrid({
    super.key,
    required this.children,
  });

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool isSingleColumn = constraints.maxWidth < 680;
        final double spacing = 10;
        final double itemWidth = isSingleColumn
            ? constraints.maxWidth
            : (constraints.maxWidth - spacing) / 2;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: children
              .map((Widget child) => SizedBox(width: itemWidth, child: child))
              .toList(),
        );
      },
    );
  }
}

class UserProfileSelectableCard extends StatelessWidget {
  const UserProfileSelectableCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.active,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFEAFBFF) : const Color(0xFFF9FBFD),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? const Color(0xFF18A8AA) : const Color(0xFFD6E2EE),
            width: active ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: appMediumStyle(
                      fontSize: 14,
                      lineHeight: 18,
                      color: const Color(0xFF233648),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: appRegularStyle(
                      fontSize: 12,
                      lineHeight: 16,
                      color: const Color(0xFF647789),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: active ? const Color(0xFF18A8AA) : Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: active
                      ? const Color(0xFF18A8AA)
                      : const Color(0xFFBFD0E1),
                ),
              ),
              child: active
                  ? const Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
