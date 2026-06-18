import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/My_product_screen/data/my_product_data.dart';
import 'package:flutter/material.dart';

class MyProductHeaderBar extends StatelessWidget {
  const MyProductHeaderBar({
    super.key,
    required this.onMenuTap,
  });

  final VoidCallback onMenuTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onMenuTap,
                borderRadius: BorderRadius.circular(12),
                child: const SizedBox(
                  width: 28,
                  height: 28,
                  child: Icon(
                    Icons.menu_rounded,
                    size: 18,
                    color: Color(0xFF4B5568),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text(
                MyProductScreenVariables.title,
                textAlign: TextAlign.center,
                style: appBoldStyle(
                  fontSize: 16,
                  lineHeight: 20,
                  color: MyProductScreenVariables.primaryTextColor,
                ),
              ),
            ),
            const SizedBox(width: 28),
          ],
        ),
      ),
    );
  }
}
