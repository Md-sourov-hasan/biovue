// import 'dart:convert';

// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';

// import 'notification_service.dart';

// @pragma('vm:entry-point')
// Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp();
//   await NotificationService.init();

//   final RemoteNotification? notification = message.notification;
//   if (notification == null && message.data.isNotEmpty) {
//     await NotificationService.showForegroundNotification(
//       title: (message.data['title'] ?? 'BioVue').toString(),
//       body: (message.data['body'] ?? '').toString(),
//       data: message.data,
//     );
//   }
// }

// class FCMHandler {
//   FCMHandler._();

//   static Future<void> configure() async {
//     await NotificationService.init();

//     await FirebaseMessaging.instance
//         .setForegroundNotificationPresentationOptions(
//       alert: true,
//       badge: true,
//       sound: true,
//     );

//     FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
//       final RemoteNotification? notification = message.notification;
//       if (notification == null) {
//         return;
//       }

//       await NotificationService.showForegroundNotification(
//         title: notification.title ?? 'BioVue',
//         body: notification.body ?? '',
//         data: message.data,
//       );
//     });

//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//       NotificationService.handleNotificationTap(
//         message.data.isEmpty ? null : jsonEncode(message.data),
//       );
//     });

//     final RemoteMessage? initialMessage =
//         await FirebaseMessaging.instance.getInitialMessage();
//     if (initialMessage != null) {
//       NotificationService.handleNotificationTap(
//         initialMessage.data.isEmpty ? null : jsonEncode(initialMessage.data),
//       );
//     }

//     FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

//     debugPrint('[Biovue] FCM handlers configured.');
//   }
// }
