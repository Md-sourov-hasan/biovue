import 'package:biovue/features/Landingpage/home/models/calender_activity.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/data/services/calendar_schedules_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/data/services/my_reminders_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class CalenderController extends GetxController {
  CalenderController({
    CalendarSchedulesService? calendarSchedulesService,
    MyRemindersService? myRemindersService,
  })  : _calendarSchedulesService =
            calendarSchedulesService ?? CalendarSchedulesService(),
        _myRemindersService = myRemindersService ?? MyRemindersService();

  final CalendarSchedulesService _calendarSchedulesService;
  final MyRemindersService _myRemindersService;

  final RxList<CalendarActivity> activities = <CalendarActivity>[].obs;
  final RxBool isLoadingActivities = false.obs;
  final RxString activitiesError = ''.obs;
  final Rx<DateTime> focusedDate = DateTime.now().obs;
  final RxString viewMode = 'Week'.obs;
  final RxString statusFilter = 'All'.obs;
  final RxString sortOption = 'Most Recent'.obs;
  final RxString dateRangeLabel = ''.obs;

  final RxString selectedClient = 'Alex Johnson'.obs;
  final RxString selectedCheckinType = 'Progress Review'.obs;
  final RxString scheduleDate = ''.obs;
  final RxString scheduleTime = ''.obs;
  final RxString rescheduleDate = '01/19/2026'.obs;
  final RxString rescheduleTime = '10:00 AM'.obs;

  final RxString selectedReminderType = 'Motivation'.obs;
  final RxSet<String> deliveryMethods = <String>{'In-app Message'}.obs;

  final TextEditingController scheduleNoteController = TextEditingController();
  final TextEditingController reminderMessageController =
      TextEditingController();
  final TextEditingController trainerNotesController = TextEditingController();

  static const List<String> viewOptions = ['Day', 'Week', 'Month'];
  static const List<String> statusOptions = ['All', 'Missed', 'Upcoming'];
  static const List<String> sortOptions = [
    'Most Recent',
    'Oldest',
    'Client (A-Z)',
    'Client (Z-A)',
  ];
  static const List<String> clients = [
    'Alex Johnson',
    'Elena Rodriguez',
    'Savannah Nguyen',
    'Brooklyn Simmons',
  ];
  static const List<String> checkinTypes = [
    'Progress Review',
    'Workout Review',
    'Nutrition Check',
    'Habit Coaching',
  ];
  static const List<String> reminderTypes = [
    'Motivation',
    'Habit',
    'Missed',
  ];
  static const List<String> deliveryOptions = [
    'In-app Message',
    'Push Notification',
  ];

  @override
  void onInit() {
    super.onInit();
    _updateDateRangeLabel();
    fetchActivities(focusDate: DateTime.now());
  }

  Future<void> fetchActivities({DateTime? focusDate}) async {
    if (isLoadingActivities.value) {
      return;
    }
    isLoadingActivities.value = true;
    activitiesError.value = '';
    final DateTime previousFocus = focusedDate.value;

    final List<CalendarActivity> merged = <CalendarActivity>[];
    final List<String> errors = <String>[];

    try {
      final schedulesResponse =
          await _calendarSchedulesService.fetchCalendarSchedules();
      merged.addAll(schedulesResponse.toCalendarActivities());
      debugPrint(
        '✓ Calendar schedules fetched: ${schedulesResponse.items.length} items',
      );
    } catch (e) {
      final String message = _normalizeErrorMessage(e);
      errors.add(message);
      debugPrint('✗ Calendar schedules fetch failed');
      debugPrint('error: $message');
      debugPrint('raw error: $e');
    }

    try {
      final remindersResponse = await _myRemindersService.fetchMyReminders();
      merged.addAll(remindersResponse.toCalendarActivities());
      debugPrint(
          '✓ My reminders fetched: ${remindersResponse.items.length} items');
    } catch (e) {
      final String message = _normalizeErrorMessage(e);
      errors.add(message);
      debugPrint('raw error: $e');
    }

    activities.assignAll(_applyDerivedStatus(_deduplicateActivities(merged)));
    focusedDate.value = _asDateOnly(focusDate ?? previousFocus);
    _updateDateRangeLabel();

    if (activities.isEmpty && errors.isNotEmpty) {
      activitiesError.value = errors.first;
    }

    isLoadingActivities.value = false;
  }

  List<CalendarActivity> get filteredActivities {
    final status = statusFilter.value;
    final DateTime anchor = focusedDate.value;
    final DateTime dayAnchor = DateTime(anchor.year, anchor.month, anchor.day);
    final DateTime weekStart = _startOfWeek(dayAnchor);
    final DateTime weekEndExclusive = weekStart.add(const Duration(days: 7));
    final list = activities.where((activity) {
      if (status != 'All' &&
          activity.status.toLowerCase() != status.toLowerCase()) {
        return false;
      }

      final DateTime itemDate = DateTime(
        activity.startAt.year,
        activity.startAt.month,
        activity.startAt.day,
      );

      switch (viewMode.value) {
        case 'Day':
          return itemDate == dayAnchor;
        case 'Week':
          return !itemDate.isBefore(weekStart) &&
              itemDate.isBefore(weekEndExclusive);
        case 'Month':
          return itemDate.year == dayAnchor.year &&
              itemDate.month == dayAnchor.month;
        default:
          return true;
      }
    }).toList();

    list.sort((a, b) {
      switch (sortOption.value) {
        case 'Oldest':
          return a.startAt.compareTo(b.startAt);
        case 'Client (A-Z)':
          return a.clientName.compareTo(b.clientName);
        case 'Client (Z-A)':
          return b.clientName.compareTo(a.clientName);
        case 'Most Recent':
        default:
          return b.startAt.compareTo(a.startAt);
      }
    });

    return list;
  }

  void updateViewMode(String mode) {
    viewMode.value = mode;
    _updateDateRangeLabel();
  }

  void updateStatusFilter(String value) => statusFilter.value = value;
  void updateSortOption(String value) => sortOption.value = value;

  void goToPreviousRange() {
    final DateTime date = focusedDate.value;
    switch (viewMode.value) {
      case 'Day':
        focusedDate.value = date.subtract(const Duration(days: 1));
        break;
      case 'Week':
        focusedDate.value = date.subtract(const Duration(days: 7));
        break;
      case 'Month':
        focusedDate.value = DateTime(date.year, date.month - 1, 1);
        break;
      default:
        focusedDate.value = date.subtract(const Duration(days: 1));
    }
    _updateDateRangeLabel();
  }

  void goToNextRange() {
    final DateTime date = focusedDate.value;
    switch (viewMode.value) {
      case 'Day':
        focusedDate.value = date.add(const Duration(days: 1));
        break;
      case 'Week':
        focusedDate.value = date.add(const Duration(days: 7));
        break;
      case 'Month':
        focusedDate.value = DateTime(date.year, date.month + 1, 1);
        break;
      default:
        focusedDate.value = date.add(const Duration(days: 1));
    }
    _updateDateRangeLabel();
  }

  void updateClient(String value) => selectedClient.value = value;
  void updateCheckinType(String value) => selectedCheckinType.value = value;
  void updateScheduleDate(String value) => scheduleDate.value = value;
  void updateScheduleTime(String value) => scheduleTime.value = value;
  void updateRescheduleDate(String value) => rescheduleDate.value = value;
  void updateRescheduleTime(String value) => rescheduleTime.value = value;

  void updateReminderType(String value) => selectedReminderType.value = value;

  void toggleDeliveryMethod(String value) {
    if (deliveryMethods.contains(value)) {
      deliveryMethods.remove(value);
    } else {
      deliveryMethods.add(value);
    }
  }

  List<CalendarActivity> _deduplicateActivities(List<CalendarActivity> source) {
    final Map<String, CalendarActivity> unique = <String, CalendarActivity>{};
    for (final CalendarActivity item in source) {
      final String key =
          '${item.type}|${item.title}|${item.clientName}|${item.startAt.toIso8601String()}';
      unique[key] = item;
    }
    return unique.values.toList();
  }

  List<CalendarActivity> _applyDerivedStatus(
    List<CalendarActivity> source,
  ) {
    final DateTime now = DateTime.now();
    return source.map((CalendarActivity activity) {
      final String normalized = activity.status.toLowerCase();
      if (normalized == 'missed' || normalized == 'completed') {
        return activity;
      }
      final bool isPast = activity.startAt.isBefore(now);
      if (!isPast) {
        return activity;
      }
      return CalendarActivity(
        title: activity.title,
        clientName: activity.clientName,
        clientId: activity.clientId,
        type: activity.type,
        status: 'Missed',
        dateLabel: activity.dateLabel,
        timeLabel: activity.timeLabel,
        startAt: activity.startAt,
        avatarAsset: activity.avatarAsset,
      );
    }).toList();
  }

  String _normalizeErrorMessage(Object error) {
    final String raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw;
  }

  void _updateDateRangeLabel() {
    final DateTime anchor = focusedDate.value;
    final DateTime dayAnchor = DateTime(anchor.year, anchor.month, anchor.day);

    switch (viewMode.value) {
      case 'Day':
        dateRangeLabel.value = DateFormat('MMM d, yyyy').format(dayAnchor);
        break;
      case 'Week':
        final DateTime start = _startOfWeek(dayAnchor);
        final DateTime end = start.add(const Duration(days: 6));
        final String startLabel = DateFormat('MMM d').format(start);
        final String endLabel = DateFormat('MMM d, yyyy').format(end);
        dateRangeLabel.value = '$startLabel - $endLabel';
        break;
      case 'Month':
        dateRangeLabel.value = DateFormat('MMMM yyyy').format(dayAnchor);
        break;
      default:
        dateRangeLabel.value = DateFormat('MMM d, yyyy').format(dayAnchor);
    }
  }

  DateTime _startOfWeek(DateTime date) {
    final int offset = date.weekday % DateTime.daysPerWeek;
    return date.subtract(Duration(days: offset));
  }

  DateTime _asDateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  @override
  void onClose() {
    scheduleNoteController.dispose();
    reminderMessageController.dispose();
    trainerNotesController.dispose();
    super.onClose();
  }
}
