import 'package:biovue/features/addnew_product_screen/data/addnew_product_model.dart';
import 'package:biovue/features/addnew_product_screen/data/services/addnew_product_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class AddNewProductController extends GetxController {
  AddNewProductController({AddNewProductService? addNewProductService})
      : _addNewProductService = addNewProductService ?? AddNewProductService();

  final AddNewProductService _addNewProductService;

  final TextEditingController productNameController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController redirectUrlController = TextEditingController();

  final RxnString selectedImagePath = RxnString();
  final RxnString selectedImageName = RxnString();
  final RxBool isSubmitting = false.obs;
  final RxBool isPublishing = false.obs;
  final RxString submitError = ''.obs;

  final ImagePicker _picker = ImagePicker();

  Future<void> pickImage() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1800,
    );
    if (image == null) return;
    selectedImagePath.value = image.path;
    selectedImageName.value = image.name;
  }

  AddNewProductModel _buildPayload({required bool isDraft}) {
    return AddNewProductModel(
      productName: productNameController.text.trim(),
      category: categoryController.text.trim(),
      description: descriptionController.text.trim(),
      price: priceController.text.trim(),
      redirectUrl: redirectUrlController.text.trim(),
      imagePath: selectedImagePath.value,
      isDraft: isDraft,
    );
  }

  Future<void> publishProduct() async {
    await _submitProduct(isDraft: false);
  }

  Future<void> saveAsDraft() async {
    await _submitProduct(isDraft: true);
  }

  Future<void> _submitProduct({required bool isDraft}) async {
    if (isSubmitting.value) {
      return;
    }

    submitError.value = '';

    final String? validationMessage = _validateForm();
    if (validationMessage != null) {
      _showInfo(validationMessage);
      return;
    }

    final AddNewProductModel payload = _buildPayload(isDraft: isDraft);

    isSubmitting.value = true;
    isPublishing.value = !isDraft;

    try {
      final AddNewProductResponseModel response =
          await _addNewProductService.createProduct(payload);

      _showSuccess(
        response.message.isEmpty
            ? isDraft
                ? 'Draft saved successfully'
                : 'Product published successfully'
            : response.message,
      );

      final bool canPop = Get.key.currentState?.canPop() ?? false;
      if (canPop) {
        Get.back(result: response);
      } else {
        _resetForm();
      }
    } catch (e) {
      submitError.value = _normalizeErrorMessage(e);
      _showError(submitError.value);
    } finally {
      isSubmitting.value = false;
      isPublishing.value = false;
    }
  }

  String? _validateForm() {
    if (productNameController.text.trim().isEmpty) {
      return 'Product name is required';
    }

    if (categoryController.text.trim().isEmpty) {
      return 'Category is required';
    }

    if (descriptionController.text.trim().isEmpty) {
      return 'Description is required';
    }

    final String sanitizedPrice = priceController.text.replaceAll(',', '').trim();
    final double? priceValue = double.tryParse(sanitizedPrice);
    if (priceValue == null || priceValue <= 0) {
      return 'Enter a valid price';
    }

    final String urlText = redirectUrlController.text.trim();
    if (urlText.isEmpty) {
      return 'Redirect URL is required';
    }

    final String normalizedUrl = urlText.startsWith('http://') ||
            urlText.startsWith('https://')
        ? urlText
        : 'https://$urlText';
    final Uri? parsedUrl = Uri.tryParse(normalizedUrl);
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

  void _resetForm() {
    productNameController.clear();
    categoryController.clear();
    descriptionController.clear();
    priceController.clear();
    redirectUrlController.clear();
    selectedImagePath.value = null;
    selectedImageName.value = null;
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
    productNameController.dispose();
    categoryController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    redirectUrlController.dispose();
    super.onClose();
  }
}
