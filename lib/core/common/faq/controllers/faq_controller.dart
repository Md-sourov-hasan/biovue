import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/common/faq/models/faq_item_model.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/utils/logging/logger.dart';
import 'package:get/get.dart';

class FaqController extends GetxController {
  FaqController({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final RxList<FaqItemModel> items = <FaqItemModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchFaqs();
  }

  Future<void> fetchFaqs() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await _networkCaller.getRequest(ApiEndpoints.faq);
      AppLoggerHelper.debug('faq: response ${response.responseData}');

      if (!response.isSuccess ||
          response.responseData is! Map<String, dynamic>) {
        errorMessage.value = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'We could not load FAQs right now.';
        items.clear();
        return;
      }

      final Map<String, dynamic> data =
          response.responseData as Map<String, dynamic>;
      final List<dynamic> rawItems =
          data['data'] as List<dynamic>? ?? <dynamic>[];

      items.assignAll(
        rawItems
            .whereType<Map<String, dynamic>>()
            .map(FaqItemModel.fromJson)
            .where((item) => item.isActive)
            .toList(growable: false),
      );
    } catch (error) {
      errorMessage.value = 'We could not load FAQs right now.';
      items.clear();
      AppLoggerHelper.error('faq fetch failed', error);
    } finally {
      isLoading.value = false;
    }
  }
}
