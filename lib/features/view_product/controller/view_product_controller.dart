import 'package:biovue/features/view_product/data/view_product_data.dart';
import 'package:biovue/features/view_product/data/view_product_model.dart';
import 'package:get/get.dart';

class ViewProductController extends GetxController {
  final Rx<ViewProductModel> product = viewProductDummyData.obs;

  @override
  void onInit() {
    super.onInit();
    _loadFromArguments();
  }

  void _loadFromArguments() {
    final args = Get.arguments;
    if (args is Map<String, dynamic>) {
      final parsed = ViewProductModel.fromMap(args);
      if (parsed.name.isNotEmpty) {
        product.value = parsed;
      }
    }
  }
}
