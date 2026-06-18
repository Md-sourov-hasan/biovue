import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/assign_program_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/services/assign_program_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AssignProgramController extends GetxController {
  AssignProgramController({
    required this.programId,
    required this.programName,
    AssignProgramService? assignProgramService,
  }) : _assignProgramService = assignProgramService ?? AssignProgramService();

  final int? programId;
  final String programName;
  final AssignProgramService _assignProgramService;

  final TextEditingController searchController = TextEditingController();
  final RxList<AssignableClientModel> clients = <AssignableClientModel>[].obs;
  final RxList<int> selectedUserIds = <int>[].obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoadingClients = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxString clientsError = ''.obs;
  final RxString submitError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchClients();
  }

  List<AssignableClientModel> get filteredClients {
    final String query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) {
      return clients;
    }

    return clients.where((AssignableClientModel client) {
      return client.name.toLowerCase().contains(query) ||
          client.email.toLowerCase().contains(query);
    }).toList();
  }

  bool isSelected(int clientId) => selectedUserIds.contains(clientId);

  bool get hasSelection => selectedUserIds.isNotEmpty;

  void updateSearch(String value) {
    searchQuery.value = value;
  }

  void toggleClientSelection(int clientId, bool isSelected) {
    if (clientId <= 0) {
      return;
    }

    if (isSelected) {
      if (!selectedUserIds.contains(clientId)) {
        selectedUserIds.add(clientId);
      }
      return;
    }

    selectedUserIds.remove(clientId);
  }

  Future<void> fetchClients() async {
    if (isLoadingClients.value) {
      return;
    }

    isLoadingClients.value = true;
    clientsError.value = '';

    try {
      final AssignableClientsResponseModel response =
          await _assignProgramService.fetchClients();
      clients.assignAll(response.items);
    } catch (e) {
      clientsError.value = _normalizeErrorMessage(e);
      clients.clear();
    } finally {
      isLoadingClients.value = false;
    }
  }

  Future<bool> assignSelectedUsers() async {
    if (isSubmitting.value) {
      return false;
    }

    if (programId == null || programId! <= 0) {
      _showError('Program id not found. Please create or refresh the program first.');
      return false;
    }

    if (selectedUserIds.isEmpty) {
      _showInfo('Please select at least one client.');
      return false;
    }

    submitError.value = '';
    isSubmitting.value = true;

    try {
      final AssignProgramUsersResponseModel response =
          await _assignProgramService.assignUsers(
        AssignProgramUsersRequestModel(
          programSetId: programId!,
          userIds: selectedUserIds.toList(),
        ),
      );

      _showSuccess(
        response.message.isEmpty
            ? 'Program assigned successfully.'
            : response.message,
      );
      return true;
    } catch (e) {
      submitError.value = _normalizeErrorMessage(e);
      _showError(submitError.value);
      return false;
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

  void _showInfo(String message) {
    Get.snackbar('Info', message, snackPosition: SnackPosition.BOTTOM);
  }

  void _showError(String message) {
    Get.snackbar('Error', message, snackPosition: SnackPosition.BOTTOM);
  }

  void _showSuccess(String message) {
    Get.snackbar('Success', message, snackPosition: SnackPosition.BOTTOM);
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
