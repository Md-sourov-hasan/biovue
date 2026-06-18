import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/constants/colors.dart';
import '../controllers/bottom_controller.dart';

class BottomNav extends StatelessWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BottomController());

    return Scaffold(
      extendBody: true, // Allows content to flow behind the bar
      body: Obx(() => IndexedStack(
            index: controller.currentIndex.value,
            children: controller.pages,
          )),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20), // Floating style
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Obx(() => Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(controller.items.length, (index) {
                final isSelected = controller.currentIndex.value == index;
                final item = controller.items[index];

                return GestureDetector(
                  onTap: () => controller.changeIndex(index),
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 60, // Fixed width for consistent spacing
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Animated Icon Scale
                        AnimatedScale(
                          scale: isSelected ? 1.15 : 1.0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            item.icon,
                            size: 26,
                            color: isSelected
                                ? AppColors.primarybutton
                                : AppColors.textSecondary.withOpacity(0.5),
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Label showing under icon
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? AppColors.primarybutton
                                : AppColors.textSecondary.withOpacity(0.6),
                          ),
                        ),
                        // // Small dot indicator (optional, adds a nice touch)
                        // AnimatedContainer(
                        //   duration: const Duration(milliseconds: 200),
                        //   margin: const EdgeInsets.only(top: 4),
                        //   height: 4,
                        //   width: isSelected ? 4 : 0,
                        //   decoration: BoxDecoration(
                        //     color: AppColors.primarybutton,
                        //     shape: BoxShape.circle,
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                );
              }),
            )),
      ),
    );
  }
}