import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/My_product_screen/data/my_product_data.dart';
import 'package:flutter/material.dart';

class MyProductSearchBar extends StatelessWidget {
  const MyProductSearchBar({
    super.key,
    required this.onChanged,
  });

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: MyProductScreenVariables.searchHint,
        hintStyle: appRegularStyle(
          fontSize: 13,
          lineHeight: 17,
          color: const Color(0xFF95A0B2),
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 22,
          color: Color(0xFF95A0B2),
        ),
        prefixIconConstraints:
            const BoxConstraints(minWidth: 38, minHeight: 38),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: MyProductScreenVariables.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: MyProductScreenVariables.borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: MyProductScreenVariables.addButtonColor),
        ),
      ),
    );
  }
}
