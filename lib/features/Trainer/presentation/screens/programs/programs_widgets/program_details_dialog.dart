import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/controllers/programs_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/presentation/program_details.dart';

Future<void> showProgramDetailsDialog(
  BuildContext context,
  ProgramModel program,
) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black.withOpacity(0.35),
    builder: (_) => ProgramDetailsDialog(program: program),
  );
}

class ProgramDetailsDialog extends StatelessWidget {
  final ProgramModel program;

  const ProgramDetailsDialog({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    final updatedDays = DateTime.now().difference(program.updatedAt).inDays;
    final updatedLabel = updatedDays <= 0
        ? 'Today'
        : '${updatedDays.toString()} Days Ago';

    return Dialog(
      insetPadding: EdgeInsets.all(16.sp),
      backgroundColor: Colors.transparent,
      child: Container(
        padding: EdgeInsets.all(16.sp),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.sp),
          boxShadow: [
            BoxShadow(
              color: AppColors.uiModalShadow,
              blurRadius: 16.sp,
              offset: Offset(0, 10.sp),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                  color: AppColors.uiMuted,
                ),
              ],
            ),
            _ProgramDetailRow(
              label: 'PROGRAM NAME',
              value: program.name,
            ),
            _ProgramDetailRow(
              label: 'GOAL',
              value: program.goal,
            ),
            _ProgramDetailRow(
              label: 'INTENSITY',
              value: program.intensity.toUpperCase(),
              valueColor: program.intensity.toLowerCase() == 'aggressive'
                  ? AppColors.error
                  : AppColors.uiBody,
            ),
            _ProgramDetailRow(
              label: 'CLIENTS',
              value: '${program.clientsCount} Clients',
            ),
            _ProgramDetailRow(
              label: 'STATUS',
              value: program.status.toUpperCase(),
              valueColor: program.status.toLowerCase() == 'active'
                  ? AppColors.uiSuccessText
                  : AppColors.uiMuted,
            ),
            _ProgramDetailRow(
              label: 'UPDATE',
              value: updatedLabel.toUpperCase(),
            ),
            SizedBox(height: 14.sp),
            SizedBox(
              width: double.infinity,
              child: CustomAppButton(
                text: 'View Program Details',
                onPressed: () {
                  Navigator.of(context).pop();
                  Get.to(() => ProgramDetails(program: program));
                },
                prefixIcon: LucideIcons.eye,
                suffixIcon: null,
                fillColor: AppColors.primarybutton,
                textColor: Colors.white,
                fontSize: 14,
                radious: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgramDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _ProgramDetailRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.sp),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: getTextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                lineHeight: 14,
                color: AppColors.uiMuted,
              ).copyWith(letterSpacing: 0.4),
            ),
          ),
          SizedBox(
            width: 38.w,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                lineHeight: 16,
                color: valueColor ?? AppColors.uiBody,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
