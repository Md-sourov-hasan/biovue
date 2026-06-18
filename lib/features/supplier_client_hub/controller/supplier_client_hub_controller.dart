import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/supplier_client_hub/model/supplier_client_hub_model.dart';
import 'package:biovue/features/supplier_client_hub/service/supplier_client_hub_service.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:get/get.dart';

class SupplierClientHubController extends GetxController {
  SupplierClientHubController({
    SupplierClientHubService? supplierClientHubService,
  }) : _supplierClientHubService =
            supplierClientHubService ?? SupplierClientHubService();

  final SupplierClientHubService _supplierClientHubService;
  bool _isFetching = false;

  final RxString searchQuery = ''.obs;
  final RxList<SupplierClientHubItemModel> clients =
      <SupplierClientHubItemModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString loadError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchClients();
  }

  List<SupplierClientHubItemModel> get filteredClients {
    final String query = searchQuery.value;
    return clients
        .where((SupplierClientHubItemModel item) => item.matches(query))
        .toList(growable: false);
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  Future<void> fetchClients({bool showLoader = true}) async {
    if (_isFetching) {
      return;
    }

    _isFetching = true;
    if (showLoader || clients.isEmpty) {
      isLoading.value = true;
    }

    try {
      loadError.value = '';
      final SupplierClientHubResponseModel response =
          await _supplierClientHubService.fetchClients();
      clients.assignAll(response.items);
    } catch (error) {
      loadError.value = _normalizeError(error);
      if (clients.isEmpty) {
        clients.clear();
      }
    } finally {
      _isFetching = false;
      isLoading.value = false;
    }
  }

  Future<void> refreshClients() async {
    await fetchClients(showLoader: false);
  }

  void onFindMatch(SupplierClientHubItemModel item) {
    Get.toNamed(
      AppRoute.getSupplierMatchSuggestionRoute(),
      arguments: <String, String>{
        'userId': item.id,
        'supplierId': (StorageService.userId ?? '').trim(),
        'clientName': item.displayName,
        'clientInitials': item.initials,
        'clientSubtitle': 'AI-powered supplement matching',
        'clientGoal': item.resolvedGoal,
        'clientStatus': item.resolvedStatus,
      },
    );
  }

  String _normalizeError(Object error) {
    final String raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw.trim();
  }
}
