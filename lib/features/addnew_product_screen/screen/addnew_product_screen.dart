import 'package:biovue/core/common/controllers/professional_plan_access_controller.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/professional_plan_feature_gate.dart';
import 'package:biovue/features/addnew_product_screen/controller/addnew_product_controller.dart';
import 'package:biovue/features/addnew_product_screen/data/addnew_product_data.dart';
import 'package:biovue/features/addnew_product_screen/widgets/addnew_product_action_buttons.dart';
import 'package:biovue/features/addnew_product_screen/widgets/addnew_product_input_field.dart';
import 'package:biovue/features/addnew_product_screen/widgets/addnew_product_media_picker.dart';
import 'package:biovue/features/addnew_product_screen/widgets/addnew_product_section_title.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class AddNewProductScreen extends StatelessWidget {
  const AddNewProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<AddNewProductController>()
        ? Get.find<AddNewProductController>()
        : Get.put(AddNewProductController());

    return Scaffold(
      backgroundColor: AddNewProductScreenVariables.backgroundColor,
      appBar: GlobalAppBar(
        showMenuIcon: false,
        leadingIcon: Iconsax.arrow_left_2,
        onLeadingPressed: Get.back,
        showLogoBadge: false,
        titleText: AddNewProductScreenVariables.title,
        subtitleText: 'Create a polished product listing',
        showUserActions: true,
        hasNotification: false,
        onNotificationPressed: () =>
            Get.toNamed(AppRoute.getSupplierNotification()),
      ),
      body: ProfessionalPlanFeatureGate(
        feature: ProfessionalPlanFeature.supplierAddProduct,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final contentWidth = constraints.maxWidth >
                    AddNewProductScreenVariables.maxContentWidth
                ? AddNewProductScreenVariables.maxContentWidth
                : constraints.maxWidth;
            final horizontalPadding = constraints.maxWidth >= 700 ? 18.0 : 12.0;

            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: contentWidth,
                child: Obx(
                  () => SingleChildScrollView(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      12,
                      horizontalPadding,
                      14,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AddNewProductSectionTitle(
                          title: AddNewProductScreenVariables.mediaTitle,
                        ),
                        const SizedBox(height: 8),
                        AddNewProductMediaPicker(
                          selectedImageName: controller.selectedImageName.value,
                          onTap: controller.pickImage,
                        ),
                        const SizedBox(height: 14),
                        const AddNewProductSectionTitle(
                          title: AddNewProductScreenVariables.basicInfoTitle,
                        ),
                        const SizedBox(height: 10),
                        AddNewProductInputField(
                          label: AddNewProductScreenVariables.productNameLabel,
                          hint: AddNewProductScreenVariables.productNameHint,
                          controller: controller.productNameController,
                        ),
                        const SizedBox(height: 8),
                        AddNewProductInputField(
                          label: AddNewProductScreenVariables.categoryLabel,
                          hint: AddNewProductScreenVariables.categoryHint,
                          controller: controller.categoryController,
                        ),
                        const SizedBox(height: 8),
                        AddNewProductInputField(
                          label: AddNewProductScreenVariables.descriptionLabel,
                          hint: AddNewProductScreenVariables.descriptionHint,
                          controller: controller.descriptionController,
                          maxLines: 4,
                          minLines: 4,
                        ),
                        const SizedBox(height: 14),
                        const AddNewProductSectionTitle(
                          title: AddNewProductScreenVariables.pricingTitle,
                        ),
                        const SizedBox(height: 8),
                        AddNewProductInputField(
                          label: AddNewProductScreenVariables.priceLabel,
                          hint: AddNewProductScreenVariables.priceHint,
                          controller: controller.priceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          prefixText: '\$ ',
                        ),
                        const SizedBox(height: 14),
                        const AddNewProductSectionTitle(
                          title: AddNewProductScreenVariables
                              .additionalDetailsTitle,
                        ),
                        const SizedBox(height: 8),
                        AddNewProductInputField(
                          label: AddNewProductScreenVariables.redirectUrlLabel,
                          hint: AddNewProductScreenVariables.redirectUrlHint,
                          controller: controller.redirectUrlController,
                          keyboardType: TextInputType.url,
                        ),
                        const SizedBox(height: 18),
                        AddNewProductActionButtons(
                          onPublish: controller.publishProduct,
                          onSaveDraft: controller.saveAsDraft,
                          isSubmitting: controller.isSubmitting.value,
                          isPublishing: controller.isPublishing.value,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
