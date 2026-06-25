import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/controllers/programs_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_sets_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/presentation/program_details.dart';

/// Generic stat card — shows icon, numeric value, title, subtitle.
class ProgramStatCard extends StatelessWidget {
  final ProgramStat item;

  const ProgramStatCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return _StatCardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _IconBox(icon: item.icon),
          SizedBox(height: 14.sp),
          Text(
            item.value.toString(),
            style: getTextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              lineHeight: 32,
              color: AppColors.uiTitle,
            ),
          ),
          SizedBox(height: 3.sp),
          Text(
            item.title,
            style: getTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              lineHeight: 18,
              color: AppColors.uiTitle,
            ),
          ),
          SizedBox(height: 3.sp),
          Text(
            item.subtitle,
            style: getTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              lineHeight: 16,
              color: AppColors.uiSubtitle,
            ),
          ),
        ],
      ),
    );
  }
}

/// Latest program card — tapping navigates to the actual program details screen.
class LatestProgramStatCard extends StatelessWidget {
  final ProgramModel? latestProgram;
  final IconData icon;

  const LatestProgramStatCard({
    super.key,
    required this.latestProgram,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasProgram = latestProgram != null;

    return GestureDetector(
      onTap: hasProgram
          ? () => Get.to(() => ProgramDetails(program: latestProgram!))
          : null,
      behavior: HitTestBehavior.opaque,
      child: _StatCardShell(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _IconBox(icon: icon),
            SizedBox(height: 14.sp),
            Text(
              'Latest Program',
              style: getTextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                lineHeight: 18,
                color: AppColors.uiTitle,
              ),
            ),
            SizedBox(height: 3.sp),
            Text(
              hasProgram ? latestProgram!.name : '—',
              style: getTextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                lineHeight: 18,
                color: AppColors.uiTitle,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 3.sp),
            Text(
              hasProgram ? 'Click to view details' : 'No programs yet',
              style: getTextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                lineHeight: 16,
                color: hasProgram
                    ? AppColors.primarybutton
                    : AppColors.uiSubtitle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Shared internals ──────────────────────────────────────────────────────────

class _StatCardShell extends StatelessWidget {
  final Widget child;
  const _StatCardShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 18.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sp),
        border: Border.all(color: AppColors.uiBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _IconBox extends StatelessWidget {
  final IconData icon;
  const _IconBox({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40.sp,
      height: 40.sp,
      decoration: BoxDecoration(
        color: const Color(0xFF0D9D9D).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10.sp),
      ),
      child: Icon(
        icon,
        color: AppColors.primarybutton,
        size: 20.sp,
      ),
    );
  }
}
