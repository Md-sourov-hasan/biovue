import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../Landingpage/home/presentation/screens/landingpage/homepage.dart';

class BottomController extends GetxController {
  final currentIndex = 0.obs;

  final items = const <BottomNavItemModel>[
    BottomNavItemModel(icon: Iconsax.home_11, label: 'Home'),
    BottomNavItemModel(icon: Icons.explore, label: 'Explore'),
    BottomNavItemModel(icon: Icons.qr_code_scanner_rounded, label: 'Scan'),
    BottomNavItemModel(icon: Icons.person_rounded, label: 'Profile'),
  ];

  final pages = const <Widget>[
    Homepage(),
    _PlaceholderPage(title: 'Explore'),
    _PlaceholderPage(title: 'Scan'),
    _PlaceholderPage(title: 'Profile'),
  ];

  void changeIndex(int index) {
    if (index == currentIndex.value) return;
    currentIndex.value = index;
  }
}

class BottomNavItemModel {
  final IconData icon;
  final String label;

  const BottomNavItemModel({
    required this.icon,
    required this.label,
  });
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          title,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}
