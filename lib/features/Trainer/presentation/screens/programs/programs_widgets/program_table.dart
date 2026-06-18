import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/controllers/programs_controller.dart';

class ProgramTable extends StatelessWidget {
  final List<ProgramModel> programs;
  final ValueChanged<ProgramModel> onViewTap;
  final ValueChanged<ProgramModel> onEditTap;
  final ValueChanged<ProgramModel> onDeleteTap;

  const ProgramTable({
    super.key,
    required this.programs,
    required this.onViewTap,
    required this.onEditTap,
    required this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
        children: [
          const _ProgramHeaderRow(),
          Divider(height: 12.sp),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: programs.length,
            separatorBuilder: (_, __) => Divider(height: 12.sp),
            itemBuilder: (context, index) {
              final program = programs[index];
              return _ProgramRow(
                program: program,
                onViewTap: () => onViewTap(program),
                onEditTap: () => onEditTap(program),
                onDeleteTap: () => onDeleteTap(program),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProgramHeaderRow extends StatelessWidget {
  const _ProgramHeaderRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'PROGRAM NAME',
            style: getTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              lineHeight: 14,
              color: AppColors.uiMuted,
            ).copyWith(letterSpacing: 0.4),
          ),
        ),
        Text(
          'ACTIONS',
          style: getTextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            lineHeight: 14,
            color: AppColors.uiMuted,
          ).copyWith(letterSpacing: 0.4),
        ),
      ],
    );
  }
}

class _ProgramRow extends StatelessWidget {
  final ProgramModel program;
  final VoidCallback onViewTap;
  final VoidCallback onEditTap;
  final VoidCallback onDeleteTap;

  const _ProgramRow({
    required this.program,
    required this.onViewTap,
    required this.onEditTap,
    required this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onViewTap,
      child: Row(
        children: [
          Expanded(
            child: Text(
              program.name,
              style: getTextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                lineHeight: 18,
                color: AppColors.uiRowText,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ProgramActionButton(
                onPressed: onViewTap,
                icon: LucideIcons.eye,
                size: 18.sp,
              ),
              _ProgramActionButton(
                onPressed: onEditTap,
                icon: LucideIcons.pencil,
                size: 18.sp,
              ),
              _ProgramActionButton(
                onPressed: onDeleteTap,
                materialIcon: Icons.delete_outline_rounded,
                size: 20.sp,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgramActionButton extends StatelessWidget {
  const _ProgramActionButton({
    required this.onPressed,
    required this.size,
    this.icon,
    this.materialIcon,
  });

  final VoidCallback onPressed;
  final IconData? icon;
  final IconData? materialIcon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon ?? materialIcon, size: size),
      color: AppColors.uiActionIcon,
      padding: EdgeInsets.symmetric(horizontal: 2.sp, vertical: 2.sp),
      constraints: const BoxConstraints(),
      splashRadius: 16,
      visualDensity: VisualDensity.compact,
    );
  }
}
