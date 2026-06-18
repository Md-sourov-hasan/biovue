import 'package:biovue/features/view_product/controller/view_product_controller.dart';
import 'package:biovue/features/view_product/data/view_product_data.dart';
import 'package:biovue/features/view_product/widgets/view_product_description_block.dart';
import 'package:biovue/features/view_product/widgets/view_product_hero_image.dart';
import 'package:biovue/features/view_product/widgets/view_product_title_price_row.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ViewProductScreen extends StatelessWidget {
  const ViewProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ViewProductController>()
        ? Get.find<ViewProductController>()
        : Get.put(ViewProductController());

    return Scaffold(
      backgroundColor: ViewProductScreenVariables.backgroundColor,
      appBar: AppBar(
        backgroundColor: ViewProductScreenVariables.backgroundColor,
        surfaceTintColor: ViewProductScreenVariables.backgroundColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: Get.back,
          icon: Icon(
            Icons.arrow_back_rounded,
            color: ViewProductScreenVariables.primaryTextColor,
          ),
        ),
        title: Text(
          'Product View',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: ViewProductScreenVariables.primaryTextColor,
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final contentWidth = constraints.maxWidth >
                    ViewProductScreenVariables.maxContentWidth
                ? ViewProductScreenVariables.maxContentWidth
                : constraints.maxWidth;
            final horizontalPadding = constraints.maxWidth >= 700 ? 24.0 : 16.0;

            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: contentWidth,
                child: Obx(
                  () {
                    final product = controller.product.value;
                    return SingleChildScrollView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        16,
                        horizontalPadding,
                        24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ViewProductHeroImage(imageUrl: product.imageUrl),
                          const SizedBox(height: 20),
                          ViewProductTitlePriceRow(
                            name: product.name,
                            price: product.price,
                          ),
                          const SizedBox(height: 10),
                          ViewProductDescriptionBlock(
                            url: product.url,
                            description: product.description,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
