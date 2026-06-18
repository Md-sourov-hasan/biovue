import 'package:biovue/features/Trainer/presentation/screens/calender/controllers/calender_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/data/models/send_reminder_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/data/services/send_reminder_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/presentation/screens/calender_dashboard.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/view_all_clients_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/services/view_all_clients_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SendReminderController extends GetxController {
  SendReminderController({
    SendReminderService? sendReminderService,
    ViewAllClientsService? viewAllClientsService,
    this.initialClientId,
  })  : _sendReminderService = sendReminderService ?? SendReminderService(),
        _viewAllClientsService =
            viewAllClientsService ?? ViewAllClientsService();

  final SendReminderService _sendReminderService;
  final ViewAllClientsService _viewAllClientsService;
  final int? initialClientId;

  final RxList<ClientModel> clients = <ClientModel>[].obs;
  final RxBool isLoadingClients = false.obs;
  final RxString clientsError = ''.obs;

  final RxString selectedClient = ''.obs;
  final RxInt selectedClientId = 0.obs;
  final RxBool isClientLocked = false.obs;
  final RxString selectedReminderType = reminderTypes.first.obs;
  final RxSet<String> deliveryMethods = <String>{deliveryOptions.first}.obs;
  final RxBool isSubmitting = false.obs;

  final TextEditingController reminderMessageController =
      TextEditingController();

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
    fetchClients();
  }

  List<String> get clientOptions =>
      clients.map((ClientModel client) => client.name).toList();

  void updateClient(String value) => selectedClient.value = value;
  void updateReminderType(String value) => selectedReminderType.value = value;

  void setInitialClientId(int? clientId, {String? clientName}) {
    if (clientId == null || clientId <= 0) {
      return;
    }
    selectedClientId.value = clientId;
    isClientLocked.value = true;
    if (clientName != null && clientName.trim().isNotEmpty) {
      selectedClient.value = clientName.trim();
    }
    for (final ClientModel client in clients) {
      if (client.id == clientId) {
        selectedClient.value = client.name;
        return;
      }
    }
  }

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
        final bool appliedInitial = _applyInitialClientSelection();
        if (!appliedInitial &&
            !_hasClientName(selectedClient.value) &&
            !isClientLocked.value) {
          selectedClient.value = clients.first.name;
          selectedClientId.value = clients.first.id;
        }
      } else {
        selectedClient.value = '';
      }
      debugPrint('SendReminder: clients loaded=${clients.length}');
    } catch (e) {
      clientsError.value = _normalizeErrorMessage(e);
      clients.clear();
      selectedClient.value = '';
      debugPrint('SendReminder: clients load failed: $e');
    } finally {
      isLoadingClients.value = false;
    }
  }

  void toggleDeliveryMethod(String value) {
    if (deliveryMethods.contains(value)) {
      deliveryMethods.remove(value);
      return;
    }
    deliveryMethods.add(value);
  }

  Future<void> submitSendReminder() async {
    if (isSubmitting.value) {
      return;
    }

    final int clientId = _resolveClientId(selectedClient.value);
    if (clientId <= 0) {
      _showError('Please select a valid client.');
      return;
    }

    final String message = reminderMessageController.text.trim();
    if (message.isEmpty) {
      _showError('Please type a reminder message.');
      return;
    }

    final String reminderType = _toApiReminderType(selectedReminderType.value);
    if (reminderType.isEmpty) {
      _showError('Please select a valid reminder type.');
      return;
    }

    final bool inApp = deliveryMethods.contains('In-app Message');
    final bool pushNotification = deliveryMethods.contains('Push Notification');
    if (!inApp && !pushNotification) {
      _showError('Please select at least one delivery method.');
      return;
    }

    if (isLoadingClients.value) {
      _showError('Please wait while clients are loading.');
      return;
    }

    final request = SendReminderRequestModel(
      clientId: clientId,
      reminderType: reminderType,
      message: message,
      inApp: inApp,
      pushNotification: pushNotification,
    );

    debugPrint('━━━━ SEND REMINDER REQUEST START ━━━━');
    debugPrint('Payload: ${request.toJson()}');
    isSubmitting.value = true;

    try {
      final response = await _sendReminderService.sendReminder(request);

      final CalenderController calenderController =
          Get.isRegistered<CalenderController>()
              ? Get.find<CalenderController>()
              : Get.put(CalenderController());
      await calenderController.fetchActivities(focusDate: DateTime.now());

      debugPrint('✓ Send reminder API success');
      debugPrint('success: ${response.success}');
      debugPrint('message: ${response.message}');
      debugPrint('data: ${response.data}');
      debugPrint('━━━━ SEND REMINDER REQUEST END ━━━━');

      Get.snackbar(
        'Success',
        response.message.isNotEmpty
            ? response.message
            : 'Reminder sent successfully.',
        snackPosition: SnackPosition.BOTTOM,
      );

      Get.off(() => const CalenderDashboard());
    } catch (e) {
      final String errorMessage = _normalizeErrorMessage(e);

      debugPrint('✗ Send reminder API failed');
      debugPrint('error: $errorMessage');
      debugPrint('raw error: $e');
      debugPrint('━━━━ SEND REMINDER REQUEST END ━━━━');

      Get.snackbar(
        'Request Failed',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  bool _hasClientName(String name) {
    if (name.trim().isEmpty) {
      return false;
    }
    return clients.any((ClientModel client) => client.name == name);
  }

  bool _applyInitialClientSelection() {
    final int? clientId = initialClientId ?? selectedClientId.value;
    if (clientId == null || clientId <= 0) {
      return false;
    }
    for (final ClientModel client in clients) {
      if (client.id == clientId) {
        selectedClient.value = client.name;
        selectedClientId.value = client.id;
        return true;
      }
    }
    return false;
  }

  int _resolveClientId(String selectedName) {
    if (selectedClientId.value > 0) {
      return selectedClientId.value;
    }
    if (selectedName.trim().isEmpty) {
      return -1;
    }
    for (final ClientModel client in clients) {
      if (client.name == selectedName) {
        selectedClientId.value = client.id;
        return client.id;
      }
    }
    return -1;
  }

  String _toApiReminderType(String uiReminderType) {
    switch (uiReminderType.trim().toLowerCase()) {
      case 'motivation':
        return 'motivation';
      case 'habit':
        return 'habit';
      case 'missed':
        return 'missed';
      default:
        return '';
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

  @override
  void onClose() {
    reminderMessageController.dispose();
    super.onClose();
  }
}
