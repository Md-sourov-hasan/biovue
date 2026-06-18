import 'package:biovue/features/My_product_screen/data/my_product_data.dart';
import 'package:biovue/features/My_product_screen/data/my_product_models.dart';
import 'package:biovue/features/My_product_screen/data/services/my_product_service.dart';
import 'package:biovue/features/My_product_screen/widgets/my_product_edit_dialog.dart';
import 'package:biovue/features/view_product/data/view_product_data.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:get/get.dart';

class MyProductScreenController extends GetxController {
  MyProductScreenController({MyProductService? myProductService})
      : _myProductService = myProductService ?? MyProductService();

  final MyProductService _myProductService;
  bool _isFetching = false;

  final RxString selectedStatus = MyProductScreenVariables.statusAll.obs;
  final RxString searchQuery = ''.obs;
  final RxList<MyProductItemModel> _allProducts = <MyProductItemModel>[].obs;
  final RxList<MyProductItemModel> filteredProducts =
      <MyProductItemModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isUpdatingProduct = false.obs;
  final RxBool isUpdatingProductStatus = false.obs;
  final RxString deletingProductId = ''.obs;
  final RxString loadError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
  }

  Future<void> fetchProducts({bool showLoader = true}) async {
    if (_isFetching) {
      return;
    }

    _isFetching = true;
    if (showLoader || _allProducts.isEmpty) {
      isLoading.value = true;
    }
    loadError.value = '';

    try {
      final MyProductListResponseModel response =
          await _myProductService.fetchProducts();
      _allProducts.assignAll(response.items);
      _applyFilters();
    } catch (error) {
      loadError.value = _normalizeErrorMessage(error);
      if (_allProducts.isEmpty) {
        filteredProducts.clear();
      }
    } finally {
      _isFetching = false;
      isLoading.value = false;
    }
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
    _applyFilters();
  }

  void onStatusChanged(String value) {
    selectedStatus.value = value;
    _applyFilters();
  }

  void onAddProduct() {
    final Future<dynamic>? route = Get.toNamed(
      AppRoute.getAddNewProductScreenModuleRoute(),
    );
    route?.then((_) => fetchProducts(showLoader: false));
  }

  void onViewProduct(MyProductItemModel item) {
    final Map<String, dynamic> arguments = item.toViewArguments();
    final String description =
        (arguments['description'] as String? ?? '').trim().isEmpty
            ? ViewProductScreenVariables.defaultDescription
            : arguments['description'] as String;

    Get.toNamed(
      AppRoute.getViewProductScreenModuleRoute(),
      arguments: <String, dynamic>{
        ...arguments,
        'description': description,
      },
    );
  }

  void onEditProduct(MyProductItemModel item) {
    if (item.id.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'This product cannot be updated because it has no valid id.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    Get.dialog<void>(
      MyProductEditDialog(
        product: item,
        isSubmitting: isUpdatingProduct,
        onSubmit: (MyProductUpdateRequestModel request) =>
            submitProductUpdate(item: item, request: request),
      ),
      barrierDismissible: false,
    );
  }

  Future<void> onDeleteProduct(MyProductItemModel item) async {
    if (deletingProductId.value.isNotEmpty) {
      return;
    }

    if (item.id.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'This product cannot be deleted because it has no valid id.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    deletingProductId.value = item.id;

    try {
      final MyProductDeleteResponseModel response =
          await _myProductService.deleteProduct(item.id);

      _allProducts
          .removeWhere((MyProductItemModel product) => product.id == item.id);
      _applyFilters();

      Get.snackbar(
        'Success',
        response.message.isEmpty
            ? '${item.name} deleted successfully'
            : response.message,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      Get.snackbar(
        'Error',
        _normalizeErrorMessage(error),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      deletingProductId.value = '';
    }
  }

  Future<void> submitProductUpdate({
    required MyProductItemModel item,
    required MyProductUpdateRequestModel request,
  }) async {
    if (isUpdatingProduct.value) {
      return;
    }

    if (item.id.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'This product cannot be updated because it has no valid id.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final String? validationMessage = _validateUpdateRequest(request);
    if (validationMessage != null) {
      Get.snackbar(
        'Info',
        validationMessage,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isUpdatingProduct.value = true;

    try {
      final MyProductUpdateResponseModel response =
          await _myProductService.updateProduct(item.id, request);

      final MyProductItemModel fallbackProduct =
          _mergeUpdatedFields(item, request);
      final MyProductItemModel updatedProduct =
          _mergeResponseProduct(
        current: item,
        fallback: fallbackProduct,
        responseProduct: response.product,
      );

      _replaceProduct(updatedProduct);
      _applyFilters();
      await fetchProducts(showLoader: false);

      if (Get.isDialogOpen ?? false) {
        Get.back<void>();
      }

      Get.snackbar(
        'Success',
        response.message.isEmpty
            ? 'Product updated successfully'
            : response.message,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      Get.snackbar(
        'Error',
        _normalizeErrorMessage(error),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isUpdatingProduct.value = false;
    }
  }

  Future<void> updateProductStatus({
    required MyProductItemModel item,
    required String status,
    bool showSuccess = true,
  }) async {
    if (isUpdatingProductStatus.value) {
      return;
    }

    if (item.id.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'This product has no valid id for a status update.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isUpdatingProductStatus.value = true;

    try {
      final MyProductStatusUpdateResponseModel response =
          await _myProductService.updateProductStatus(
        item.id,
        MyProductStatusUpdateRequestModel(status: status),
      );

      final String effectiveStatus =
          response.currentStatus?.trim().isNotEmpty == true
              ? response.currentStatus!
              : status;

      _replaceProduct(
        item.copyWith(status: _statusLabelFromApiValue(effectiveStatus)),
      );
      _applyFilters();
      await fetchProducts(showLoader: false);

      if (showSuccess) {
        Get.snackbar(
          'Success',
          response.message.isEmpty
              ? 'Product status updated successfully'
              : response.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (error) {
      Get.snackbar(
        'Error',
        _normalizeErrorMessage(error),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isUpdatingProductStatus.value = false;
    }
  }

  void _applyFilters() {
    final String query = searchQuery.value.trim().toLowerCase();
    final String selected = selectedStatus.value.trim().toLowerCase();

    final List<MyProductItemModel> result = _allProducts.where((item) {
      final String itemStatus = item.status.trim().toLowerCase();
      final bool statusMatches =
          selected == MyProductScreenVariables.statusAll.toLowerCase() ||
          itemStatus == selected;
      final bool queryMatches =
          query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.redirectUrl.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query);

      return statusMatches && queryMatches;
    }).toList(growable: false);

    filteredProducts.assignAll(result);
  }

  MyProductItemModel _mergeUpdatedFields(
    MyProductItemModel item,
    MyProductUpdateRequestModel request,
  ) {
    return item.copyWith(
      name: request.productName.trim(),
      category: request.category.trim(),
      description: request.description.trim(),
      price: request.normalizedPrice,
      redirectUrl: request.normalizedUrl,
      status: request.isDraft
          ? MyProductScreenVariables.statusDraft
          : MyProductScreenVariables.statusActive,
    );
  }

  MyProductItemModel _mergeResponseProduct({
    required MyProductItemModel current,
    required MyProductItemModel fallback,
    required MyProductItemModel? responseProduct,
  }) {
    if (responseProduct == null) {
      return fallback;
    }

    return responseProduct.copyWith(
      id: responseProduct.id.trim().isEmpty ? current.id : responseProduct.id,
      supplierId: responseProduct.supplierId.trim().isEmpty
          ? current.supplierId
          : responseProduct.supplierId,
      name: responseProduct.name.trim().isEmpty
          ? fallback.name
          : responseProduct.name,
      description: responseProduct.description.trim().isEmpty
          ? fallback.description
          : responseProduct.description,
      redirectUrl: responseProduct.redirectUrl.trim().isEmpty
          ? fallback.redirectUrl
          : responseProduct.redirectUrl,
      price: responseProduct.price.trim().isEmpty
          ? fallback.price
          : responseProduct.price,
      status: responseProduct.status.trim().isEmpty
          ? fallback.status
          : responseProduct.status,
      imageUrl: responseProduct.imageUrl.trim().isEmpty
          ? fallback.imageUrl
          : responseProduct.imageUrl,
      category: responseProduct.category.trim().isEmpty
          ? fallback.category
          : responseProduct.category,
      createdAt: responseProduct.createdAt ?? fallback.createdAt,
      updatedAt: responseProduct.updatedAt ?? fallback.updatedAt,
    );
  }

  void _replaceProduct(MyProductItemModel updatedProduct) {
    final int index =
        _allProducts.indexWhere((item) => item.id == updatedProduct.id);
    if (index == -1) {
      return;
    }

    _allProducts[index] = updatedProduct;
    _allProducts.refresh();
  }

  String? _validateUpdateRequest(MyProductUpdateRequestModel request) {
    if (request.productName.trim().isEmpty) {
      return 'Product name is required';
    }

    if (request.category.trim().isEmpty) {
      return 'Category is required';
    }

    if (request.description.trim().isEmpty) {
      return 'Description is required';
    }

    final String sanitizedPrice = request.price.replaceAll(',', '').trim();
    final double? priceValue = double.tryParse(sanitizedPrice);
    if (priceValue == null || priceValue <= 0) {
      return 'Enter a valid price';
    }

    final String urlText = request.redirectUrl.trim();
    if (urlText.isEmpty) {
      return 'Redirect URL is required';
    }

    final Uri? parsedUrl = Uri.tryParse(request.normalizedUrl);
    if (parsedUrl == null || parsedUrl.host.trim().isEmpty) {
      return 'Enter a valid redirect URL';
    }

    return null;
  }

  String _normalizeErrorMessage(Object error) {
    final String raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw.trim();
  }

  String _statusLabelFromApiValue(String value) {
    return myProductStatusLabelFromApiValue(value);
  }
}
