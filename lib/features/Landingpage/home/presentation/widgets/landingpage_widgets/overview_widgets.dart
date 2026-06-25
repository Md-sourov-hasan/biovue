import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/utils/trainer_client_actions.dart';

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
  final int? userId;
  final String name;
  final String goal;
  final String projectionUsed;
  final String status;
  final String activity;
  final String connectedAt;
  final VoidCallback? onViewDetails;
  final VoidCallback? onGiftProjection;
  final VoidCallback? onDisconnect;

  const OverviewClientItem({
    this.userId,
    required this.name,
    required this.goal,
    required this.projectionUsed,
    required this.status,
    required this.activity,
    required this.connectedAt,
    this.onViewDetails,
    this.onGiftProjection,
    this.onDisconnect,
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items
            .map(
              (item) => SizedBox(
                width: 92.w,
                child: Padding(
                  padding: EdgeInsets.only(right: 12.sp),
                  child: OverviewClientRow(item: item),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class OverviewClientRow extends StatelessWidget {
  final OverviewClientItem item;

  const OverviewClientRow({
    super.key,
    required this.item,
  });

  Color _getStatusColor(String status) {
    final String clean = status.toLowerCase();
    if (clean.contains('attention') || clean.contains('need')) {
      return const Color(0xFFD32F2F);
    }
    if (clean.contains('inactive')) {
      return const Color(0xFF757575);
    }
    return const Color(0xFF2E7D32);
  }

  Color _getStatusBgColor(String status) {
    final String clean = status.toLowerCase();
    if (clean.contains('attention') || clean.contains('need')) {
      return const Color(0xFFFFEBEE);
    }
    if (clean.contains('inactive')) {
      return const Color(0xFFEEEEEE);
    }
    return const Color(0xFFE8F5E9);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.sp),
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8.sp,
            offset: Offset(0, 4.sp),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Status Circle, Name, Connected Date and Actions Menu
          Row(
            children: [
              Icon(
                Icons.circle_outlined,
                color: const Color(0xFF18A0A8),
                size: 16.sp,
              ),
              SizedBox(width: 8.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: getTextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        lineHeight: 18,
                        color: AppColors.uiTitle,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.connectedAt.isNotEmpty) ...[
                      SizedBox(height: 2.sp),
                      Text(
                        item.connectedAt,
                        style: getTextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w400,
                          lineHeight: 14,
                          color: AppColors.uiMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Theme(
                data: Theme.of(context).copyWith(
                  cardColor: Colors.white,
                ),
                child: PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: AppColors.uiMuted,
                    size: 18.sp,
                  ),
                  padding: EdgeInsets.zero,
                  color: Colors.white,
                  surfaceTintColor: Colors.transparent,
                  offset: Offset(0, 30.sp),
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.sp),
                    side: const BorderSide(color: Color(0xFFE0E0E0), width: 1),
                  ),
                  onSelected: (value) {
                    if (value == 'view_details' && item.onViewDetails != null) {
                      item.onViewDetails!();
                    } else if (value == 'gift_projection' &&
                        item.onGiftProjection != null) {
                      item.onGiftProjection!();
                    } else if (value == 'disconnect' &&
                        item.onDisconnect != null) {
                      item.onDisconnect!();
                    }
                  },
                  itemBuilder: (BuildContext context) => [
                    PopupMenuItem<String>(
                      value: 'view_details',
                      child: Row(
                        children: [
                          Icon(
                            Icons.visibility_outlined,
                            color: const Color(0xFF18A0A8),
                            size: 16.sp,
                          ),
                          SizedBox(width: 8.sp),
                          Text(
                            "View Details",
                            style: getTextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.uiTitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'gift_projection',
                      child: Row(
                        children: [
                          Icon(
                            Icons.card_giftcard_outlined,
                            color: const Color(0xFF18A0A8),
                            size: 16.sp,
                          ),
                          SizedBox(width: 8.sp),
                          Text(
                            "Gift Projection",
                            style: getTextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.uiTitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'disconnect',
                      child: Row(
                        children: [
                          Icon(
                            Icons.person_remove_outlined,
                            color: const Color(0xFFE00018),
                            size: 16.sp,
                          ),
                          SizedBox(width: 8.sp),
                          Text(
                            "Disconnect",
                            style: getTextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFE00018),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Divider(height: 16.sp, color: AppColors.uiBorder),
          // Row 2: Goal, Projection, Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Goal Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "GOAL",
                      style: getTextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.uiMuted,
                      ).copyWith(letterSpacing: 0.5),
                    ),
                    SizedBox(height: 4.sp),
                    Text(
                      item.goal,
                      style: getTextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.uiBody,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Projection Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "PROJECTION",
                      style: getTextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.uiMuted,
                      ).copyWith(letterSpacing: 0.5),
                    ),
                    SizedBox(height: 4.sp),
                    Text(
                      item.projectionUsed,
                      style: getTextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.uiBody,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Status Info
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "STATUS",
                    style: getTextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppColors.uiMuted,
                    ).copyWith(letterSpacing: 0.5),
                  ),
                  SizedBox(height: 4.sp),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 6.sp, vertical: 2.sp),
                    decoration: BoxDecoration(
                      color: _getStatusBgColor(item.status),
                      borderRadius: BorderRadius.circular(8.sp),
                    ),
                    child: Text(
                      item.status,
                      style: getTextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: _getStatusColor(item.status),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12.sp),
          // Row 3: Last Activity Log Info & Message Icon on Bottom Right
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.history_toggle_off_rounded,
                      size: 12.sp,
                      color: AppColors.uiMuted,
                    ),
                    SizedBox(width: 4.sp),
                    Expanded(
                      child: Text(
                        item.activity,
                        style: getTextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.uiMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              if (item.userId != null)
                IconButton(
                  onPressed: () {
                    TrainerClientActions.openMessage(
                      userId: item.userId!,
                      name: item.name,
                    );
                  },
                  icon: Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: const Color(0xFF18A0A8),
                    size: 18.sp,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
        ],
      ),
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
