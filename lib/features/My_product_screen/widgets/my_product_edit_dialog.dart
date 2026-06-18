import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/My_product_screen/data/my_product_data.dart';
import 'package:biovue/features/My_product_screen/data/my_product_models.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MyProductEditDialog extends StatefulWidget {
  const MyProductEditDialog({
    super.key,
    required this.product,
    required this.isSubmitting,
    required this.onSubmit,
  });

  final MyProductItemModel product;
  final RxBool isSubmitting;
  final Future<void> Function(MyProductUpdateRequestModel request) onSubmit;

  @override
  State<MyProductEditDialog> createState() => _MyProductEditDialogState();
}

class _MyProductEditDialogState extends State<MyProductEditDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _urlController;
  late String _selectedStatus;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product.name);
    _categoryController = TextEditingController(text: widget.product.category);
    _descriptionController =
        TextEditingController(text: widget.product.description);
    _priceController = TextEditingController(
      text: _formatPriceForInput(widget.product.price),
    );
    _urlController = TextEditingController(text: widget.product.redirectUrl);
    _selectedStatus = widget.product.isDraft
        ? MyProductScreenVariables.statusDraft
        : MyProductScreenVariables.statusActive;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  String _formatPriceForInput(String rawPrice) {
    final String sanitized = rawPrice.replaceAll(',', '').trim();
    final double? parsed = double.tryParse(sanitized);
    if (parsed == null) {
      return rawPrice;
    }

    if (parsed == parsed.truncateToDouble()) {
      return parsed.toStringAsFixed(0);
    }

    return parsed.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Update Product',
                      style: appBoldStyle(
                        fontSize: 20,
                        lineHeight: 24,
                        color: MyProductScreenVariables.primaryTextColor,
                      ),
                    ),
                  ),
                  Obx(
                    () => IconButton(
                      onPressed: widget.isSubmitting.value
                          ? null
                          : () => Get.back<void>(),
                      icon: const Icon(Icons.close_rounded),
                      color: MyProductScreenVariables.secondaryTextColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Edit the product info and submit to save it with the API.',
                style: appRegularStyle(
                  fontSize: 13,
                  lineHeight: 18,
                  color: MyProductScreenVariables.secondaryTextColor,
                ),
              ),
              const SizedBox(height: 18),
              _DialogField(
                label: 'Product Name',
                controller: _nameController,
              ),
              const SizedBox(height: 10),
              _DialogField(
                label: 'Category',
                controller: _categoryController,
              ),
              const SizedBox(height: 10),
              _DialogField(
                label: 'Description',
                controller: _descriptionController,
                minLines: 4,
                maxLines: 4,
              ),
              const SizedBox(height: 10),
              _DialogField(
                label: 'Price',
                controller: _priceController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                prefixText: '\$ ',
              ),
              const SizedBox(height: 10),
              _DialogField(
                label: 'Redirect URL',
                controller: _urlController,
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 10),
              Text(
                'Status',
                style: appSemiBoldStyle(
                  fontSize: 14,
                  lineHeight: 18,
                  color: MyProductScreenVariables.primaryTextColor,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border:
                      Border.all(color: MyProductScreenVariables.borderColor),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedStatus,
                    isExpanded: true,
                    items: myProductStatusOptions
                        .where((String item) =>
                            item != MyProductScreenVariables.statusAll)
                        .map(
                          (String item) => DropdownMenuItem<String>(
                            value: item,
                            child: Text(
                              item,
                              style: appRegularStyle(
                                fontSize: 14,
                                lineHeight: 18,
                                color:
                                    MyProductScreenVariables.primaryTextColor,
                              ),
                            ),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (String? value) {
                      if (value == null) {
                        return;
                      }

                      setState(() {
                        _selectedStatus = value;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Obx(
                () => Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: widget.isSubmitting.value
                            ? null
                            : () => Get.back<void>(),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          side: const BorderSide(
                            color: MyProductScreenVariables.borderColor,
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: appSemiBoldStyle(
                            fontSize: 15,
                            lineHeight: 18,
                            color: MyProductScreenVariables.primaryTextColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: widget.isSubmitting.value
                            ? null
                            : () => widget.onSubmit(
                                  MyProductUpdateRequestModel(
                                    productName: _nameController.text,
                                    category: _categoryController.text,
                                    description: _descriptionController.text,
                                    price: _priceController.text,
                                    redirectUrl: _urlController.text,
                                    isDraft: _selectedStatus ==
                                        MyProductScreenVariables.statusDraft,
                                  ),
                                ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              MyProductScreenVariables.addButtonColor,
                          minimumSize: const Size.fromHeight(48),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: widget.isSubmitting.value
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text(
                                'Update Product',
                                style: appSemiBoldStyle(
                                  fontSize: 15,
                                  lineHeight: 18,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogField extends StatelessWidget {
  const _DialogField({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
    this.prefixText,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? minLines;
  final String? prefixText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: appSemiBoldStyle(
            fontSize: 14,
            lineHeight: 18,
            color: MyProductScreenVariables.primaryTextColor,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          minLines: minLines,
          maxLines: maxLines,
          style: appRegularStyle(
            fontSize: 14,
            lineHeight: 18,
            color: MyProductScreenVariables.primaryTextColor,
          ),
          decoration: InputDecoration(
            prefixText: prefixText,
            prefixStyle: appSemiBoldStyle(
              fontSize: 14,
              lineHeight: 18,
              color: MyProductScreenVariables.primaryTextColor,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: MyProductScreenVariables.borderColor,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: MyProductScreenVariables.borderColor,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: MyProductScreenVariables.addButtonColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
