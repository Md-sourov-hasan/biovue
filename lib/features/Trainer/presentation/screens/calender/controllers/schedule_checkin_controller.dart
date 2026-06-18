import 'package:biovue/features/Trainer/presentation/screens/calender/controllers/calender_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/data/models/schedule_checkin_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/data/services/schedule_checkin_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/presentation/screens/calender_dashboard.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/view_all_clients_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/services/view_all_clients_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ScheduleCheckinController extends GetxController {
  ScheduleCheckinController({
    ScheduleCheckinService? scheduleCheckinService,
    ViewAllClientsService? viewAllClientsService,
  })  : _scheduleCheckinService =
            scheduleCheckinService ?? ScheduleCheckinService(),
        _viewAllClientsService =
            viewAllClientsService ?? ViewAllClientsService();

  final ScheduleCheckinService _scheduleCheckinService;
  final ViewAllClientsService _viewAllClientsService;

  final RxList<ClientModel> clients = <ClientModel>[].obs;
  final RxBool isLoadingClients = false.obs;
  final RxString clientsError = ''.obs;

  final RxString selectedClient = ''.obs;
  final RxString selectedCheckinType = checkinTypes.first.obs;
  final RxString scheduleDate = ''.obs;
  final RxString scheduleTime = ''.obs;
  final RxBool isSubmitting = false.obs;

  final TextEditingController scheduleNoteController = TextEditingController();

  static const List<String> checkinTypes = [
    'Progress Review',
    'Workout Review',
    'Nutrition Check',
    'Habit Coaching',
  ];

  @override
  void onInit() {
    super.onInit();
    fetchClients();
  }

  List<String> get clientOptions =>
      clients.map((ClientModel client) => client.name).toList();

  void updateClient(String value) => selectedClient.value = value;
  void updateCheckinType(String value) => selectedCheckinType.value = value;
  void updateScheduleDate(String value) => scheduleDate.value = value;
  void updateScheduleTime(String value) => scheduleTime.value = value;

  Future<void> fetchClients() async {
    if (isLoadingClients.value) {
      return;
    }

    isLoadingClients.value = true;
    clientsError.value = '';

    try {
      final response = await _viewAllClientsService.fetchClients();
      clients.assignAll(response.items);
      if (clients.isNotEmpty) {
        if (!_hasClientName(selectedClient.value)) {
          selectedClient.value = clients.first.name;
        }
      } else {
        selectedClient.value = '';
      }
      debugPrint('ScheduleCheckin: clients loaded=${clients.length}');
    } catch (e) {
      clientsError.value = _normalizeErrorMessage(e);
      clients.clear();
      selectedClient.value = '';
      debugPrint('ScheduleCheckin: clients load failed: $e');
    } finally {
      isLoadingClients.value = false;
    }
  }

  Future<void> submitScheduleCheckin() async {
    if (isSubmitting.value) {
      return;
    }

    final String date = scheduleDate.value.trim();
    final String time = scheduleTime.value.trim();
    final String note = scheduleNoteController.text.trim();

    if (date.isEmpty) {
      _showError('Please select a date.');
      return;
    }

    if (time.isEmpty) {
      _showError('Please select a time.');
      return;
    }

    final int clientId = _resolveClientId(selectedClient.value);
    if (clientId <= 0) {
      _showError('Please select a valid client.');
      return;
    }

    if (isLoadingClients.value) {
      _showError('Please wait while clients are loading.');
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
      checkInType: selectedCheckinType.value,
      date: apiDate,
      time: apiTime,
      privateNote: note,
    );

    debugPrint('━━━━ SCHEDULE CHECK-IN REQUEST START ━━━━');
    debugPrint('Payload: ${request.toJson()}');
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

      debugPrint('✓ Schedule check-in API success');
      debugPrint('success: ${response.success}');
      debugPrint('message: ${response.message}');
      debugPrint('data: ${response.data}');
      debugPrint('━━━━ SCHEDULE CHECK-IN REQUEST END ━━━━');

      Get.snackbar(
        'Success',
        response.message.isNotEmpty
            ? response.message
            : 'Schedule check-in submitted successfully.',
        snackPosition: SnackPosition.BOTTOM,
      );

      Get.off(() => const CalenderDashboard());
    } catch (e) {
      final String message = _normalizeErrorMessage(e);

      debugPrint('✗ Schedule check-in API failed');
      debugPrint('error: $message');
      debugPrint('raw error: $e');
      debugPrint('━━━━ SCHEDULE CHECK-IN REQUEST END ━━━━');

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

  void _showError(String message) {
    Get.snackbar(
      'Validation Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  int _resolveClientId(String selectedName) {
    if (selectedName.trim().isEmpty) {
      return -1;
    }
    for (final ClientModel client in clients) {
      if (client.name == selectedName) {
        return client.id;
      }
    }
    return -1;
  }

  bool _hasClientName(String name) {
    if (name.trim().isEmpty) {
      return false;
    }
    return clients.any((ClientModel client) => client.name == name);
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
    final String normalized = value
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll('\u202f', ' ');

    // Support both 12-hour (e.g. 9:49 AM) and 24-hour (e.g. 09:49) inputs.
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

  @override
  void onClose() {
    scheduleNoteController.dispose();
    super.onClose();
  }
}
