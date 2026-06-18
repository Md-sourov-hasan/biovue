import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/addnew_product_screen/data/addnew_product_data.dart';
import 'package:flutter/material.dart';

class AddNewProductActionButtons extends StatelessWidget {
  const AddNewProductActionButtons({
    super.key,
    required this.onPublish,
    required this.onSaveDraft,
    required this.isSubmitting,
    required this.isPublishing,
  });

  final VoidCallback onPublish;
  final VoidCallback onSaveDraft;
  final bool isSubmitting;
  final bool isPublishing;

  @override
  Widget build(BuildContext context) {
    final bool isSavingDraft = isSubmitting && !isPublishing;

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: isSubmitting ? null : onPublish,
            style: ElevatedButton.styleFrom(
              backgroundColor: AddNewProductScreenVariables.primaryButtonColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 0,
            ),
            child: isPublishing
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AddNewProductScreenVariables.primaryButtonTextColor,
                      ),
                    ),
                  )
                : Text(
                    AddNewProductScreenVariables.publishButton,
                    style: appSemiBoldStyle(
                      fontSize: 16,
                      lineHeight: 18,
                      color:
                          AddNewProductScreenVariables.primaryButtonTextColor,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Opacity(
          opacity: isSubmitting ? 0.8 : 1,
          child: Container(
            width: double.infinity,
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AddNewProductScreenVariables.secondaryButtonColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: InkWell(
              onTap: isSubmitting ? null : onSaveDraft,
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: Center(
                  child: isSavingDraft
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AddNewProductScreenVariables.secondaryButtonTextColor,
                            ),
                          ),
                        )
                      : Text(
                          AddNewProductScreenVariables.saveDraftButton,
                          style: appSemiBoldStyle(
                            fontSize: 16,
                            lineHeight: 18,
                            color: AddNewProductScreenVariables
                                .secondaryButtonTextColor,
                          ),
                        ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
