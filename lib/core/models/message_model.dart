import 'user_model.dart';

class MessageModel {
  final int id;
  final int senderId;
  final int receiverId;
  final String message;
  final String createdAt;
  final String updatedAt;
  final String? deliveredAt;
  final String? seenAt;
  final UserModel? sender;
  final UserModel? receiver;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.createdAt,
    required this.updatedAt,
    this.deliveredAt,
    this.seenAt,
    this.sender,
    this.receiver,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] ?? 0,
      senderId: json['sender_id'] ?? 0,
      receiverId: json['receiver_id'] ?? 0,
      message: json['message'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      deliveredAt: json['delivered_at']?.toString(),
      seenAt: json['seen_at']?.toString(),
      sender: json['sender'] != null ? UserModel.fromJson(json['sender']) : null,
      receiver: json['receiver'] != null ? UserModel.fromJson(json['receiver']) : null,
    );
  }
}

class SendMessageResponseModel {
  final bool success;
  final String? message;
  final MessageModel? data;

  SendMessageResponseModel({
    required this.success,
    this.message,
    this.data,
  });

  factory SendMessageResponseModel.fromJson(Map<String, dynamic> json) {
    final dynamic payload = json['data'] ?? json['message_data'] ?? json['result'];
    MessageModel? parsedData;
    if (payload is Map<String, dynamic>) {
      parsedData = MessageModel.fromJson(payload);
    } else if (json['id'] != null && json['sender_id'] != null) {
      parsedData = MessageModel.fromJson(json);
    }

    return SendMessageResponseModel(
      success: json['success'] == true || json['status'] == true || json['ok'] == true,
      message: json['message']?.toString(),
      data: parsedData,
    );
  }
}
