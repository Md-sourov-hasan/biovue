import 'package:flutter/foundation.dart';
import 'package:biovue/features/User/presentation/schedule_reminders/models/user_checkin_model.dart';
import 'package:biovue/features/User/presentation/schedule_reminders/models/user_reminder_model.dart';
import 'package:biovue/features/User/presentation/schedule_reminders/services/user_schedule_reminders_service.dart';
import 'package:get/get.dart';

class UserScheduleRemindersController extends GetxController {
  final UserScheduleRemindersService _service = UserScheduleRemindersService();

  final RxList<UserCheckinItemModel> checkins = <UserCheckinItemModel>[].obs;
  final RxList<UserReminderItemModel> reminders = <UserReminderItemModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final RxBool showAllCheckins = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  Future<void> fetchData() async {
    isLoading.value = true;
    errorMessage.value = '';
    debugPrint('UserScheduleRemindersController: Fetching check-ins and reminders...');
    try {
      final results = await Future.wait([
        _service.fetchCheckins(),
        _service.fetchReminders(),
      ]);

      final fetchedCheckins = results[0] as List<UserCheckinItemModel>;
      final fetchedReminders = results[1] as List<UserReminderItemModel>;

      // Sort upcoming checkins descending by startAt (newest first)
      fetchedCheckins.sort((a, b) => b.startAt.compareTo(a.startAt));
      checkins.assignAll(fetchedCheckins);
      debugPrint('UserScheduleRemindersController: Successfully loaded check-ins:');
      for (var checkin in checkins) {
        debugPrint('  - Check-in ID: ${checkin.id}, Type: ${checkin.checkInType}, Status: ${checkin.status}, StartAt: ${checkin.startAt}, ScheduledBy: ${checkin.scheduledBy}');
      }

      // Sort descending by date to show the latest first
      fetchedReminders.sort((a, b) => b.startAt.compareTo(a.startAt));
      final latest5 = fetchedReminders.take(5).toList();
      reminders.assignAll(latest5);

      debugPrint('UserScheduleRemindersController: Successfully loaded reminders (capped to latest 5):');
      for (var reminder in reminders) {
        debugPrint('  - Reminder ID: ${reminder.id}, Category: ${reminder.category}, Message: ${reminder.message}, StartAt: ${reminder.startAt}');
      }

    } catch (e) {
      debugPrint('UserScheduleRemindersController Error fetching data: $e.');
      errorMessage.value = e.toString().replaceFirst('Exception: ', '').trim();
      checkins.clear();
      reminders.clear();
    } finally {
      isLoading.value = false;
      debugPrint('UserScheduleRemindersController: Loaded ${checkins.length} check-ins and ${reminders.length} reminders.');
    }
  }
}
