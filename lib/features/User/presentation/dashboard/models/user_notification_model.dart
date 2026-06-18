import 'package:flutter/material.dart';

class UserNotificationModel {
  const UserNotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.type,
    required this.createdAt,
    this.readAt,
    required this.icon,
    required this.iconColor,
    required this.iconBackgroundColor,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final String timeAgo;
  final String? type;
  final String createdAt;
  final String? readAt;
  final IconData icon;
  final Color iconColor;
  final Color iconBackgroundColor;
  final bool isRead;

  factory UserNotificationModel.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String?;
    final readAt = json['read_at'];
    
    // Derive icon and colors based on type
    IconData iconData = Icons.notifications_none_rounded;
    Color iconColor = const Color(0xFF0BA5A5);
    Color bgColor = const Color(0xFFE8F7F6);

    switch (type) {
      case 'insight_msg':
        iconData = Icons.auto_awesome_outlined;
        iconColor = const Color(0xFFC1A032);
        bgColor = const Color(0xFFFBF7E8);
        break;
      case 'coach_message':
        iconData = Icons.chat_bubble_outline_rounded;
        iconColor = const Color(0xFF8A49FF);
        bgColor = const Color(0xFFF1ECFF);
        break;
      case 'habit':
        iconData = Icons.track_changes_rounded;
        iconColor = const Color(0xFF3D83F6);
        bgColor = const Color(0xFFEAF2FF);
        break;
      default:
        // Default values already set
        break;
    }

    return UserNotificationModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? 'Notification',
      message: json['message'] ?? '',
      timeAgo: json['created_at_formatted'] ?? '',
      type: type,
      createdAt: json['created_at'] ?? '',
      readAt: (readAt == null || readAt == "" || readAt == "null") ? null : readAt.toString(),
      isRead: (readAt != null && readAt != "" && readAt != "null"),
      icon: iconData,
      iconColor: iconColor,
      iconBackgroundColor: bgColor,
    );
  }

  UserNotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    String? timeAgo,
    String? type,
    String? createdAt,
    String? readAt,
    IconData? icon,
    Color? iconColor,
    Color? iconBackgroundColor,
    bool? isRead,
  }) {
    return UserNotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      timeAgo: timeAgo ?? this.timeAgo,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      iconBackgroundColor: iconBackgroundColor ?? this.iconBackgroundColor,
      isRead: isRead ?? this.isRead,
    );
  }
}
