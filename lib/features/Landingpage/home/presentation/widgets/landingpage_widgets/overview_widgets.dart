import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class OverviewActionItem {
  final String title;
  final String subtitle;
  final String cta;
  final IconData icon;
  final VoidCallback onTap;

  const OverviewActionItem({
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.icon,
    required this.onTap,
  });
}

class OverviewStatItem {
  final String value;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const OverviewStatItem({
    required this.value,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });
}

class OverviewClientItem {
  final String name;
  final int? userId;
  final VoidCallback? onMessage;
  final VoidCallback? onView;

  const OverviewClientItem({
    required this.name,
    this.userId,
    this.onMessage,
    this.onView,
  });
}

class OverviewActivityItem {
  final String text;
  final String time;
  final bool isHighlight;

  const OverviewActivityItem({
    required this.text,
    required this.time,
    this.isHighlight = false,
  });
}

class OverviewSectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const OverviewSectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: getTextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            lineHeight: 26,
            color: AppColors.uiTitle,
          ),
        ),
        SizedBox(height: 4.sp),
        Text(
          subtitle,
          style: getTextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            lineHeight: 18,
            color: AppColors.uiSubtitle,
          ),
        ),
      ],
    );
  }
}

class OverviewActionCard extends StatelessWidget {
  final OverviewActionItem item;

  const OverviewActionCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 14.sp),
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10.sp,
            offset: Offset(0, 4.sp),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44.sp,
            height: 44.sp,
            decoration: BoxDecoration(
              color: AppColors.uiSurface,
              borderRadius: BorderRadius.circular(12.sp),
            ),
            child: Icon(item.icon, color: AppColors.primarybutton),
          ),
          SizedBox(width: 12.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: getTextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    lineHeight: 20,
                    color: AppColors.uiTitle,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4.sp),
                Text(
                  item.subtitle,
                  style: getTextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    lineHeight: 18,
                    color: AppColors.uiSubtitle,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 8.sp),
                GestureDetector(
                  onTap: item.onTap,
                  child: Row(
                    children: [
                      Text(
                        item.cta,
                        style: getTextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          lineHeight: 16,
                          color: AppColors.primarybutton,
                        ).copyWith(letterSpacing: 0.4),
                      ),
                      SizedBox(width: 6.sp),
                      Icon(
                        Icons.arrow_forward,
                        size: 14.sp,
                        color: AppColors.primarybutton,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OverviewStatCard extends StatelessWidget {
  final OverviewStatItem item;

  const OverviewStatCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        padding: EdgeInsets.all(14.sp),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.sp),
          border: Border.all(color: AppColors.uiBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34.sp,
              height: 34.sp,
              decoration: BoxDecoration(
                color: AppColors.uiSurface,
                borderRadius: BorderRadius.circular(10.sp),
              ),
              child: Icon(
                item.icon,
                color: AppColors.primarybutton,
                size: 18.sp,
              ),
            ),
            SizedBox(height: 8.sp),
            Text(
              item.value,
              style: getTextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                lineHeight: 22,
                color: AppColors.uiTitle,
              ),
            ),
            SizedBox(height: 2.sp),
            Text(
              item.title,
              style: getTextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                lineHeight: 18,
                color: AppColors.uiTitle,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 2.sp),
            Text(
              item.subtitle,
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                lineHeight: 16,
                color: AppColors.uiSubtitle,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class OverviewSectionTitleRow extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback onTap;

  const OverviewSectionTitleRow({
    super.key,
    required this.title,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: getTextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              lineHeight: 22,
              color: AppColors.uiTitle,
            ),
          ),
        ),
        OverviewViewAllButton(
          label: action,
          onTap: onTap,
        ),
      ],
    );
  }
}

class OverviewViewAllButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const OverviewViewAllButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      child: Row(
        children: [
          Text(
            label,
            style: getTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              lineHeight: 16,
              color: AppColors.primarybutton,
            ),
          ),
          SizedBox(width: 4.sp),
          Icon(
            Icons.arrow_forward,
            size: 14.sp,
            color: AppColors.primarybutton,
          ),
        ],
      ),
    );
  }
}

class OverviewClientsTable extends StatelessWidget {
  final List<OverviewClientItem> items;

  const OverviewClientsTable({
    super.key,
    required this.items,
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
          const OverviewClientsHeaderRow(),
          Divider(height: 12.sp),
          ...items.map((item) => OverviewClientRow(item: item)),
        ],
      ),
    );
  }
}

class OverviewClientsHeaderRow extends StatelessWidget {
  const OverviewClientsHeaderRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            "USER NAME",
            style: getTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              lineHeight: 14,
              color: AppColors.uiMuted,
            ).copyWith(letterSpacing: 0.4),
          ),
        ),
        Text(
          "ACTIONS",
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

class OverviewClientRow extends StatelessWidget {
  final OverviewClientItem item;

  const OverviewClientRow({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                item.name,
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
            IconButton(
              onPressed: item.onMessage,
              icon: Icon(Icons.chat_bubble_outline, size: 18.sp),
              color: AppColors.uiActionIcon,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            SizedBox(width: 8.sp),
            IconButton(
              onPressed: item.onView,
              icon: Icon(Icons.remove_red_eye_outlined, size: 18.sp),
              color: AppColors.uiActionIcon,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        Divider(height: 12.sp),
      ],
    );
  }
}

class OverviewRecentActivityCard extends StatelessWidget {
  final List<OverviewActivityItem> items;

  const OverviewRecentActivityCard({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final List<OverviewActivityItem> visibleItems = items.take(3).toList();
    return Container(
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Recent Activity",
            style: getTextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              lineHeight: 20,
              color: AppColors.uiTitle,
            ),
          ),
          SizedBox(height: 10.sp),
          ...visibleItems.map((item) => OverviewActivityRow(item: item)),
        ],
      ),
    );
  }
}

class OverviewActivityRow extends StatelessWidget {
  final OverviewActivityItem item;

  const OverviewActivityRow({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.sp),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10.sp,
            height: 10.sp,
            margin: EdgeInsets.only(top: 6.sp),
            decoration: BoxDecoration(
              color: item.isHighlight
                  ? AppColors.primarybutton
                  : AppColors.uiBulletMuted,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 10.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.text,
                  style: getTextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    lineHeight: 18,
                    color: AppColors.uiBody,
                  ),
                ),
                SizedBox(height: 2.sp),
                Text(
                  item.time,
                  style: getTextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    lineHeight: 14,
                    color: AppColors.uiSubtitle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OverviewGrowBusinessCard extends StatelessWidget {
  const OverviewGrowBusinessCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.sp),
      decoration: BoxDecoration(
        color: AppColors.primarybutton,
        borderRadius: BorderRadius.circular(16.sp),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Grow your business",
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              lineHeight: 22,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8.sp),
          Text(
            "Explore new wellness programs to your clients\nand scale your",
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              lineHeight: 18,
              color: Colors.white70,
            ),
          ),
          SizedBox(height: 16.sp),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primarybutton,
                padding: EdgeInsets.symmetric(vertical: 12.sp),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.sp),
                ),
              ),
              child: Text(
                "Explore Programs",
                style: getTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  lineHeight: 18,
                  color: AppColors.primarybutton,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
