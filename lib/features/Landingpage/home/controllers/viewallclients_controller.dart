import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/view_all_clients_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/services/view_all_clients_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

export 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/view_all_clients_model.dart';

class ViewAllClientsController extends GetxController {
  ViewAllClientsController({
    ViewAllClientsService? viewAllClientsService,
    bool enableFetch = true,
  })  : _viewAllClientsService =
            viewAllClientsService ?? ViewAllClientsService(),
        _enableFetch = enableFetch;

  final ViewAllClientsService _viewAllClientsService;
  final bool _enableFetch;

  final RxList<ClientModel> clients = <ClientModel>[].obs;
  final RxString searchQuery = ''.obs;
  final RxString sortOption = 'Most Recent Activity'.obs;
  final RxString statusFilter = 'All Clients'.obs;
  final TextEditingController searchController = TextEditingController();

  final RxMap<String, String> primaryFocusByClient = <String, String>{}.obs;
  final RxMap<String, String> intensityByClient = <String, String>{}.obs;
  final RxMap<String, Map<String, bool>> visibilityByClient =
      <String, Map<String, bool>>{}.obs;
  final RxMap<String, Map<String, num>> targetsByClient =
      <String, Map<String, num>>{}.obs;

  final RxBool isLoadingClients = false.obs;
  final RxBool isRefreshingClients = false.obs;
  final RxString clientsError = ''.obs;

  static const List<String> focusAreas = <String>[
    'Fat Loss',
    'Muscle Gain',
    'Performance',
    'Recovery',
  ];

  static const List<String> intensityLevels = <String>[
    'Low',
    'Medium',
    'High',
    'Elite',
  ];

  @override
  void onInit() {
    super.onInit();
    if (_enableFetch) {
      fetchClients();
    }
  }

  Future<void> fetchClients({bool isRefresh = false}) async {
    if (isLoadingClients.value || isRefreshingClients.value) {
      return;
    }

    if (isRefresh) {
      isRefreshingClients.value = true;
    } else {
      isLoadingClients.value = true;
    }
    clientsError.value = '';
    debugPrint('ViewAllClients fetch start');

    try {
      final ViewAllClientsResponseModel response =
          await _viewAllClientsService.fetchClients();
      clients.assignAll(response.items);
      debugPrint('ViewAllClients fetch success: total=${clients.length}');
      for (final ClientModel client in clients) {
        debugPrint('Client user_id=${client.id}, name=${client.name}');
      }
    } catch (e) {
      clientsError.value = _normalizeErrorMessage(e);
      clients.clear();
      debugPrint('ViewAllClients fetch error: $e');
    } finally {
      if (isRefresh) {
        isRefreshingClients.value = false;
      } else {
        isLoadingClients.value = false;
      }
    }
  }

  Future<void> refreshClients() async {
    await fetchClients(isRefresh: true);
  }

  List<ClientModel> get filteredClients {
    final String query = searchQuery.value.toLowerCase();
    final String selectedStatus = statusFilter.value.toLowerCase();

    final List<ClientModel> filtered = clients.where((ClientModel client) {
      final bool matchesQuery =
          query.isEmpty || client.name.toLowerCase().contains(query);

      final bool matchesStatus = selectedStatus == 'all clients' ||
          client.status.toLowerCase() == selectedStatus;

      return matchesQuery && matchesStatus;
    }).toList();

    filtered.sort((ClientModel a, ClientModel b) {
      switch (sortOption.value) {
        case 'Least Recent Activity':
          return b.activity.compareTo(a.activity);
        case 'Name (A→Z)':
          return a.name.compareTo(b.name);
        case 'Name (Z→A)':
          return b.name.compareTo(a.name);
        case 'Most Recent Activity':
        default:
          return a.activity.compareTo(b.activity);
      }
    });

    return filtered;
  }

  void updateSearch(String value) {
    searchQuery.value = value;
  }

  void updateSort(String value) {
    sortOption.value = value;
  }

  void updateStatus(String value) {
    statusFilter.value = value;
  }

  String getPrimaryFocus(String clientKey) {
    return primaryFocusByClient[clientKey] ?? 'Fat Loss';
  }

  void updatePrimaryFocus(String clientKey, String value) {
    primaryFocusByClient[clientKey] = value;
  }

  String getIntensity(String clientKey) {
    return intensityByClient[clientKey] ?? 'Medium';
  }

  void updateIntensity(String clientKey, String value) {
    intensityByClient[clientKey] = value;
  }

  Map<String, bool> getVisibilityControls(String clientKey) {
    return visibilityByClient[clientKey] ??
        <String, bool>{
          'Show Program Goals To Client': true,
          'Show Personal Targets': true,
          'Show Progress Graphs': true,
          'Show AI Insights': true,
        };
  }

  void updateVisibility(String clientKey, String key, bool value) {
    final Map<String, bool> current =
        Map<String, bool>.from(getVisibilityControls(clientKey));
    current[key] = value;
    visibilityByClient[clientKey] = current;
  }

  Map<String, num> getTargets(String clientKey) {
    return targetsByClient[clientKey] ??
        <String, num>{
          'targetWeight': 175,
          'weeklyWorkouts': 4,
          'sleepMin': 7,
          'sleepMax': 8,
          'hydration': 2.5,
        };
  }

  num getTargetValue(String clientKey, String key) {
    return getTargets(clientKey)[key] ?? 0;
  }

  void updateTargetValue(String clientKey, String key, num value) {
    final Map<String, num> current =
        Map<String, num>.from(getTargets(clientKey));
    current[key] = value;
    targetsByClient[clientKey] = current;
  }

  String _normalizeErrorMessage(Object error) {
    final String raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw;
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
