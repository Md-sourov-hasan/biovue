import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Landingpage/home/models/calender_activity.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/controllers/calender_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

class TodaysCheckinsScreen extends StatelessWidget {
  const TodaysCheckinsScreen({super.key});

  CalenderController get _controller => Get.isRegistered<CalenderController>()
      ? Get.find<CalenderController>()
      : Get.put(CalenderController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundMint,
        elevation: 0,
        title: Text(
          "Back to Overview",
          style: getTextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            lineHeight: 24,
            color: AppColors.uiTitle,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.sp, 12.sp, 16.sp, 24.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Today’s Check-ins",
                style: getTextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  lineHeight: 26,
                  color: AppColors.uiTitle,
                ),
              ),
              SizedBox(height: 4.sp),
              Text(
                "Scheduled Today",
                style: getTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  lineHeight: 18,
                  color: AppColors.uiSubtitle,
                ),
              ),
              SizedBox(height: 12.sp),
              Obx(
                () => _controller.isLoadingActivities.value
                    ? const LinearProgressIndicator(minHeight: 2)
                    : const SizedBox.shrink(),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      _controller.fetchActivities(focusDate: DateTime.now()),
                  child: Obx(() {
                    final items = _todaysCheckins(_controller.activities);
                    if (_controller.isLoadingActivities.value &&
                        _controller.activities.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (_controller.activitiesError.value.isNotEmpty &&
                        items.isEmpty) {
                      return ListView(
                        children: [
                          SizedBox(height: 20.h),
                          Center(
                            child: Text(
                              _controller.activitiesError.value,
                              style: getTextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                lineHeight: 16,
                                color: AppColors.error,
                              ),
                            ),
                          ),
                          SizedBox(height: 8.sp),
                          TextButton(
                            onPressed: () => _controller.fetchActivities(
                              focusDate: DateTime.now(),
                            ),
                            child: const Text('Retry'),
                          ),
                        ],
                      );
                    }
                    if (items.isEmpty) {
                      return ListView(
                        children: [
                          SizedBox(height: 20.h),
                          const Center(child: Text("No check-ins scheduled")),
                        ],
                      );
                    }
                    return ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, __) => SizedBox(height: 10.sp),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return _CheckinCard(item: item);
                      },
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<CalendarActivity> _todaysCheckins(List<CalendarActivity> source) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    return source.where((activity) {
      final DateTime start = DateTime(
          activity.startAt.year, activity.startAt.month, activity.startAt.day);
      return start == today;
    }).toList()
      ..sort((a, b) => a.startAt.compareTo(b.startAt));
  }
}

class _CheckinCard extends StatelessWidget {
  const _CheckinCard({required this.item});

  final CalendarActivity item;

  Color _statusColor() {
    final String status = item.status.trim().toLowerCase();
    if (status == 'missed') {
      return AppColors.error;
    }
    if (status == 'upcoming' || status == 'scheduled') {
      return AppColors.success;
    }
    return AppColors.uiMuted;
  }

  @override
  Widget build(BuildContext context) {
    final Color statusColor = _statusColor();
    return Container(
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.uiCardShadow,
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 40.sp,
            width: 40.sp,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10.sp),
            ),
            child: const Icon(
              Icons.calendar_today_outlined,
              size: 18,
              color: Color(0xFF2563EB),
            ),
          ),
          SizedBox(width: 10.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                SizedBox(height: 4.sp),
                Text(
                  item.clientName,
                  style: getTextStyle(
                    fontSize: 11,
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
          SizedBox(width: 8.sp),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                item.timeLabel,
                style: getTextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  lineHeight: 16,
                  color: AppColors.uiTitle,
                ),
              ),
              SizedBox(height: 2.sp),
              Text(
                item.status,
                style: getTextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  lineHeight: 14,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
