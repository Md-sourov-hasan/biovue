import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/supplier_match_suggestion/model/supplier_match_suggestion_model.dart';
import 'package:biovue/features/supplier_match_suggestion/service/supplier_match_suggestion_service.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';

class SupplierMatchSuggestionController extends GetxController {
  SupplierMatchSuggestionController({
    SupplierMatchSuggestionService? supplierMatchSuggestionService,
  }) : _supplierMatchSuggestionService =
            supplierMatchSuggestionService ?? SupplierMatchSuggestionService();

  final SupplierMatchSuggestionService _supplierMatchSuggestionService;

  final Rx<SupplierMatchSuggestionClientModel> client =
      const SupplierMatchSuggestionClientModel(
    userId: '',
    supplierId: '',
    name: 'Recommended Client',
    subtitle: 'AI-powered product matching',
    initials: 'RC',
    goal: '',
    status: '',
  ).obs;

  final Rxn<SupplierMatchSuggestionResponseModel> result =
      Rxn<SupplierMatchSuggestionResponseModel>();
  final RxList<SupplierMatchSuggestionItemModel> suggestions =
      <SupplierMatchSuggestionItemModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString loadError = ''.obs;

  String _activeUserId = '';
  String _activeSupplierId = '';

  @override
  void onInit() {
    super.onInit();
    syncFromArguments();
  }

  void syncFromArguments() {
    final Map<String, String> args = _readArguments(Get.arguments);
    final String userId = args['userId'] ?? '';
    final String supplierId =
        (args['supplierId'] ?? StorageService.userId ?? '').trim();

    if (userId.isEmpty || supplierId.isEmpty) {
      loadError.value = 'Unable to load match request right now.';
      return;
    }

    if (_activeUserId == userId &&
        _activeSupplierId == supplierId &&
        (result.value != null || isLoading.value || suggestions.isNotEmpty)) {
      return;
    }

    _activeUserId = userId;
    _activeSupplierId = supplierId;

    client.value = SupplierMatchSuggestionClientModel(
      userId: userId,
      supplierId: supplierId,
      name: (args['clientName'] ?? '').trim().isNotEmpty
          ? args['clientName']!.trim()
          : 'User #$userId',
      subtitle: (args['clientSubtitle'] ?? '').trim().isNotEmpty
          ? args['clientSubtitle']!.trim()
          : 'AI-powered product matching',
      initials: (args['clientInitials'] ?? '').trim().isNotEmpty
          ? args['clientInitials']!.trim()
          : _deriveInitials((args['clientName'] ?? 'User #$userId').trim()),
      goal: (args['clientGoal'] ?? '').trim(),
      status: (args['clientStatus'] ?? '').trim(),
    );

    fetchSuggestions();
  }

  Future<void> fetchSuggestions() async {
    if (isLoading.value || _activeUserId.isEmpty || _activeSupplierId.isEmpty) {
      return;
    }

    try {
      isLoading.value = true;
      loadError.value = '';

      final SupplierMatchSuggestionResponseModel response =
          await _supplierMatchSuggestionService.fetchMatches(
        userId: _activeUserId,
        supplierId: _activeSupplierId,
      );

      client.value = client.value.copyWith(
        userId: response.userId.isNotEmpty ? response.userId : client.value.userId,
        supplierId: response.supplierId.isNotEmpty
            ? response.supplierId
            : client.value.supplierId,
      );
      result.value = response;
      suggestions.assignAll(response.matchedProducts);
    } catch (error) {
      loadError.value = _normalizeError(error);
      result.value = null;
      suggestions.clear();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onOpenProduct(SupplierMatchSuggestionItemModel item) async {
    if (!item.hasRedirectUrl) {
      Get.snackbar(
        'No Product Link',
        'This matched product does not have a redirect link yet.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      final bool didLaunch = await launchUrlString(
        item.redirectUrl,
        mode: LaunchMode.externalApplication,
      );

      if (didLaunch) {
        return;
      }
    } catch (_) {
      // Fall through to the user-facing error below.
    }

    Get.snackbar(
      'Open Failed',
      'Unable to open this product right now.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void onClose() {
    Get.until(
      (route) => route.settings.name == AppRoute.getSupplierClientHubRoute(),
    );

    if (Get.currentRoute != AppRoute.getSupplierClientHubRoute()) {
      Get.offNamed(AppRoute.getSupplierClientHubRoute());
    }
  }

  String _normalizeError(Object error) {
    final String raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw.trim();
  }

  Map<String, String> _readArguments(dynamic rawArgs) {
    if (rawArgs is Map) {
      return rawArgs.map(
        (dynamic key, dynamic value) =>
            MapEntry(key.toString(), (value ?? '').toString()),
      );
    }
    return <String, String>{};
  }

  String _deriveInitials(String value) {
    final List<String> parts = value
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList(growable: false);

    if (parts.isEmpty) {
      return 'RC';
    }

    if (parts.length == 1) {
      final String word = parts.first;
      return word.substring(0, word.length > 1 ? 2 : 1).toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
