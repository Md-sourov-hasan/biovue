import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/controllers/programs_controller.dart';

class ProgramFilterRow extends StatelessWidget {
  final ProgramsController controller;

  const ProgramFilterRow({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final statusLabel = controller.statusFilter.value == 'All Programs'
          ? 'Status'
          : controller.statusFilter.value;
      final sortLabel = controller.sortOption.value == 'Most Recent'
          ? 'Sort'
          : controller.sortOption.value;

      return Row(
        children: [
          Expanded(
            child: _ProgramSearchField(
              text: controller.searchQuery.value,
              onChanged: controller.updateSearch,
            ),
          ),
          SizedBox(width: 8.sp),
          _ProgramFilterMenuButton(
            label: statusLabel,
            icon: LucideIcons.filter,
            options: ProgramsController.statusOptions,
            onSelected: controller.updateStatus,
          ),
          SizedBox(width: 8.sp),
          _ProgramFilterMenuButton(
            label: sortLabel,
            icon: LucideIcons.arrowUpDown,
            options: ProgramsController.sortOptions,
            onSelected: controller.updateSort,
          ),
        ],
      );
    });
  }
}

class _ProgramSearchField extends StatefulWidget {
  final String text;
  final ValueChanged<String> onChanged;

  const _ProgramSearchField({
    required this.text,
    required this.onChanged,
  });

  @override
  State<_ProgramSearchField> createState() => _ProgramSearchFieldState();
}

class _ProgramSearchFieldState extends State<_ProgramSearchField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.text);
  }

  @override
  void didUpdateWidget(covariant _ProgramSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.text,
        selection: TextSelection.collapsed(offset: widget.text.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40.sp,
      padding: EdgeInsets.symmetric(horizontal: 12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Row(
        children: [
          Icon(
            LucideIcons.search,
            size: 18.sp,
            color: AppColors.uiMuted,
          ),
          SizedBox(width: 8.sp),
          Expanded(
            child: TextField(
              controller: _controller,
              onChanged: widget.onChanged,
              decoration: InputDecoration(
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                isDense: true,
                hintText: 'Search Clients...',
                hintStyle: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  lineHeight: 16,
                  color: AppColors.uiMuted,
                ),
                border: InputBorder.none,
              ),
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                lineHeight: 16,
                color: AppColors.uiBody,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgramFilterMenuButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final List<String> options;
  final ValueChanged<String> onSelected;

  const _ProgramFilterMenuButton({
    required this.label,
    required this.icon,
    required this.options,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      color: Colors.white,
      onSelected: onSelected,
      itemBuilder: (context) => options
          .map(
            (option) => PopupMenuItem<String>(

              value: option,
              child: Text(
                option,
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  lineHeight: 16,
                  color: AppColors.uiBody,
                ),
              ),
            ),
          )
          .toList(),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.sp),
        side: BorderSide(color: AppColors.uiBorder),
      ),
      child: Container(
        height: 40.sp,
        padding: EdgeInsets.symmetric(horizontal: 10.sp),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.sp),
          border: Border.all(color: AppColors.uiBorder),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16.sp, color: AppColors.uiMuted),
            SizedBox(width: 6.sp),
            Text(
              label,
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                lineHeight: 16,
                color: AppColors.uiBody,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
