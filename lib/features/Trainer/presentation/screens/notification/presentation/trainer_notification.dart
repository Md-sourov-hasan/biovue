import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/notification_screen_content.dart';
import 'package:flutter/material.dart';

class TrainerNotificationScreen extends StatelessWidget {
  const TrainerNotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const GlobalAppBar(
        showMenuIcon: true,
        showUserActions: true,
        hasNotification: false,
      ),
      drawer: const GlobalAppDrawer(selectedIndex: 0),
      body: const NotificationScreenContent(),
    );
  }
}
