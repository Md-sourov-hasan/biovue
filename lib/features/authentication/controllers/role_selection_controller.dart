import 'package:biovue/features/authentication/data/models/role_selection_option_model.dart';
import 'package:biovue/features/authentication/data/services/role_selection_service.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:get/get.dart';

class RoleSelectionController extends GetxController {
  RoleSelectionController({RoleSelectionService? service})
      : _service = service ?? const RoleSelectionService();

  final RoleSelectionService _service;

  late final List<RoleSelectionOptionModel> roleOptions;
  final Rxn<RoleSelectionOptionModel> selectedOption =
      Rxn<RoleSelectionOptionModel>();

  @override
  void onInit() {
    super.onInit();
    roleOptions = _service.getRoleOptions();
    if (roleOptions.isNotEmpty) {
      selectedOption.value = roleOptions.last;
    }
  }

  void selectOption(RoleSelectionOptionModel option) {
    selectedOption.value = option;
  }

  void onNextTap() {
    final option = selectedOption.value;
    if (option == null) return;

    Get.toNamed(
      AppRoute.getRegisterScreen(),
      arguments: <String, dynamic>{
        'role': option.role,
        'user_type': option.userType,
        'account_type': option.title,
      },
    );
  }
}
