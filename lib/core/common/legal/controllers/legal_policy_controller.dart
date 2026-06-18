import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/common/legal/models/legal_policy_model.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/utils/logging/logger.dart';
import 'package:get/get.dart';

class LegalPolicyController extends GetxController {
  LegalPolicyController({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  final RxBool isLoading = true.obs;
  final Rxn<LegalPolicyModel> policy = Rxn<LegalPolicyModel>();
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPolicy();
  }

  Future<void> fetchPolicy() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response =
          await _networkCaller.getRequest(ApiEndpoints.privacyPolicy);
      AppLoggerHelper.debug(
          'privacy-policy: response ${response.responseData}');

      if (!response.isSuccess ||
          response.responseData is! Map<String, dynamic>) {
        errorMessage.value = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'We could not load the policy right now.';
        policy.value = null;
        return;
      }

      policy.value = LegalPolicyModel.fromJson(
        response.responseData as Map<String, dynamic>,
      );
    } catch (error) {
      errorMessage.value = 'We could not load the policy right now.';
      policy.value = null;
      AppLoggerHelper.error('privacy-policy fetch failed', error);
    } finally {
      isLoading.value = false;
    }
  }
}
