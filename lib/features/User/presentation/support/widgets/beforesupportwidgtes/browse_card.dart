import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/common/widgets/profile_placeholder_widgets.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/presentation/support/models/support_professional.dart';
import 'package:flutter/material.dart';

class BrowseCard extends StatelessWidget {
  const BrowseCard({
    super.key,
    required this.item,
    required this.onTapAction,
  });

  final SupportProfessional item;
  final VoidCallback onTapAction;

  @override
  Widget build(BuildContext context) {
    final buttonText =
        item.role == 'SUPPLEMENT SHOP' ? 'View Shop' : 'View Profile';
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFBED2FF)),
      ),
      child: Column(
        children: [
          AppProfileImageFrame(
            width: 70,
            height: 56,
            assetPath: item.imageAsset,
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(height: 8),
          Text(
            item.role,
            style: appBoldStyle(
              fontSize: 11,
              lineHeight: 14,
              color: AppColors.subscriptionTitle,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.name,
            textAlign: TextAlign.center,
            style: appSemiBoldStyle(
              fontSize: 17 / 1.2,
              lineHeight: 18,
              color: AppColors.uiTitle,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.star,
                color: Color(0xFFFFC700),
                size: 16,
              ),
              const SizedBox(width: 3),
              Text(
                item.rating,
                style: appSemiBoldStyle(
                  fontSize: 14,
                  lineHeight: 16,
                  color: AppColors.uiTitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: CustomAppButton(
              text: buttonText,
              onPressed: onTapAction,
              fillColor: const Color(0xFF18A8AA),
              textColor: Colors.white,
              suffixIcon: Icons.arrow_forward,
              fontSize: 16 / 1.2,
              radious: 10,
              showShadow: false,
            ),
          ),
        ],
      ),
    );
  }
}
