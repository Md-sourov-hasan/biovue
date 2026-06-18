import 'package:biovue/features/Landingpage/home/models/calender_activity.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/controllers/calender_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/data/models/schedule_checkin_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/data/services/schedule_checkin_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/presentation/screens/calender_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ResheduleEventController extends GetxController {
  ResheduleEventController({
    required this.activity,
    ScheduleCheckinService? scheduleCheckinService,
  }) : _scheduleCheckinService =
            scheduleCheckinService ?? ScheduleCheckinService();

  final CalendarActivity activity;
  final ScheduleCheckinService _scheduleCheckinService;

  final RxString rescheduleDate = ''.obs;
  final RxString rescheduleTime = ''.obs;
  final RxBool isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    rescheduleDate.value = DateFormat('MM/dd/yy').format(activity.startAt);
    rescheduleTime.value = DateFormat('h:mm a').format(activity.startAt);
  }

  void updateRescheduleDate(String value) => rescheduleDate.value = value;
  void updateRescheduleTime(String value) => rescheduleTime.value = value;

  Future<void> submitReschedule() async {
    if (isSubmitting.value) {
      return;
    }

    final int clientId = activity.clientId ?? 0;
    if (clientId <= 0) {
      _showError('Client id not found for this event.');
      return;
    }

    final String date = rescheduleDate.value.trim();
    if (date.isEmpty) {
      _showError('Please select a date.');
      return;
    }

    final String time = rescheduleTime.value.trim();
    if (time.isEmpty) {
      _showError('Please select a time.');
      return;
    }

    final String? apiDate = _toApiDate(date);
    if (apiDate == null) {
      _showError('Invalid date format. Please reselect the date.');
      return;
    }

    final String? apiTime = _toApiTime(time);
    if (apiTime == null) {
      _showError('Invalid time format. Please reselect the time.');
      return;
    }

    final request = ScheduleCheckinRequestModel(
      clientId: clientId,
      checkInType: activity.title,
      date: apiDate,
      time: apiTime,
      privateNote: '',
    );

    isSubmitting.value = true;

    try {
      final response = await _scheduleCheckinService.createScheduleCheckin(
        request,
      );

      final CalenderController calenderController =
          Get.isRegistered<CalenderController>()
              ? Get.find<CalenderController>()
              : Get.put(CalenderController());
      await calenderController.fetchActivities(
        focusDate: _resolveFocusDate(date),
      );

      Get.snackbar(
        'Success',
        response.message.isNotEmpty
            ? response.message
            : 'Event rescheduled successfully.',
        snackPosition: SnackPosition.BOTTOM,
      );

      Get.off(() => const CalenderDashboard());
    } catch (e) {
      final String message = _normalizeErrorMessage(e);

      Get.snackbar(
        'Request Failed',
        message,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  String _normalizeErrorMessage(Object error) {
    final String raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw;
  }

  String? _toApiDate(String value) {
    try {
      final DateTime parsed = DateFormat('MM/dd/yy').parseStrict(value);
      return DateFormat('yyyy-MM-dd').format(parsed);
    } catch (_) {
      return null;
    }
  }

  String? _toApiTime(String value) {
    final String normalized =
        value.trim().replaceAll(RegExp(r'\s+'), ' ').replaceAll('\u202f', ' ');

    final List<DateFormat> candidates = <DateFormat>[
      DateFormat.jm(),
      DateFormat('h:mm a'),
      DateFormat('hh:mm a'),
      DateFormat('H:mm'),
      DateFormat('HH:mm'),
    ];

    for (final DateFormat formatter in candidates) {
      try {
        final DateTime parsed = formatter.parseLoose(normalized);
        return DateFormat('HH:mm:ss').format(parsed);
      } catch (_) {
        continue;
      }
    }

    return null;
  }

  DateTime _resolveFocusDate(String value) {
    try {
      final DateTime parsed = DateFormat('MM/dd/yy').parseStrict(value);
      return DateTime(parsed.year, parsed.month, parsed.day);
    } catch (_) {
      final DateTime now = DateTime.now();
      return DateTime(now.year, now.month, now.day);
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Validation Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
