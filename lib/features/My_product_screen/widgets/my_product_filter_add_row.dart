import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/My_product_screen/data/my_product_data.dart';
import 'package:flutter/material.dart';

class MyProductFilterAddRow extends StatelessWidget {
  const MyProductFilterAddRow({
    super.key,
    required this.selectedStatus,
    required this.statusOptions,
    required this.onStatusChanged,
    required this.onAddTap,
  });

  final String selectedStatus;
  final List<String> statusOptions;
  final ValueChanged<String> onStatusChanged;
  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: MyProductScreenVariables.borderColor),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedStatus,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF97A1B1),
                  size: 20,
                ),
                style: appRegularStyle(
                  fontSize: 12,
                  lineHeight: 14,
                  color: MyProductScreenVariables.secondaryTextColor,
                ),
                items: statusOptions
                    .map(
                      (item) => DropdownMenuItem<String>(
                        value: item,
                        child: Text(item),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (value) {
                  if (value == null) return;
                  onStatusChanged(value);
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          height: 42,
          child: ElevatedButton.icon(
            onPressed: onAddTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: MyProductScreenVariables.addButtonColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              elevation: 0,
            ),
            icon: const Icon(Icons.add, size: 20),
            label: Text(
              MyProductScreenVariables.addButtonLabel,
              style: appSemiBoldStyle(
                fontSize: 15,
                lineHeight: 17,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
