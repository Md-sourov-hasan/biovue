import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/models/message_model.dart';
import 'package:biovue/core/models/user_model.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';

class MessagingService {
  final NetworkCaller _networkCaller = NetworkCaller();

  Future<List<UserModel>> getAllUsers({Map<String, dynamic>? queryParams}) async {
    final response = await _networkCaller.getRequest(
      ApiEndpoints.allUsers,
      token: _authorizationToken,
      queryParams: queryParams,
    );

    if (response.isSuccess) {
      final dynamic data = response.responseData;
      List<dynamic> list = [];

      if (data is List) {
        list = data;
      } else if (data is Map) {
        final dynamic nested = data['data'] ??
            data['users'] ??
            data['items'] ??
            data['individuals'] ??
            data['clients'] ??
            data['results'];
        if (nested is List) {
          list = nested;
        } else if (data['data'] is Map) {
          // Sometimes it's doubly nested: {"data": {"users": [...]}}
          final dynamic doubleNested = data['data']['users'] ?? 
                                      data['data']['items'] ?? 
                                      data['data']['data'];
          if (doubleNested is List) {
            list = doubleNested;
          }
        }
      }

      return list
          .whereType<Map<String, dynamic>>()
          .map((json) => UserModel.fromJson(json))
          .toList();
    }
    throw Exception(response.errorMessage.isNotEmpty ? response.errorMessage : 'Failed to fetch users');
  }

  Future<Map<String, List<MessageModel>>> getConversations() async {
    final response = await _networkCaller.getRequest(
      ApiEndpoints.getConversations,
      token: _authorizationToken,
    );

    if (response.isSuccess) {
      final dynamic data = _extractConversationsPayload(response.responseData);
      if (data is Map) {
        final Map<String, List<MessageModel>> conversations = {};
        data.forEach((key, value) {
          if (value is List) {
            conversations[key.toString()] = value
                .whereType<Map<String, dynamic>>()
                .map((json) => MessageModel.fromJson(json))
                .toList();
          }
        });
        return conversations;
      }
    }
    throw Exception(response.errorMessage.isNotEmpty ? response.errorMessage : 'Failed to fetch conversations');
  }

  Future<List<MessageModel>> getMessagesByUserId(int userId) async {
    final response = await _networkCaller.getRequest(
      ApiEndpoints.messagesByUserId(userId),
      token: _authorizationToken,
    );

    if (!response.isSuccess) {
      throw Exception(response.errorMessage.isNotEmpty ? response.errorMessage : 'Failed to fetch messages');
    }

    final dynamic payload = _extractMessagesPayload(response.responseData);
    if (payload is List) {
      return payload
          .whereType<Map<String, dynamic>>()
          .map((json) => MessageModel.fromJson(json))
          .toList();
    }
    if (payload is Map<String, dynamic>) {
      return <MessageModel>[MessageModel.fromJson(payload)];
    }
    return <MessageModel>[];
  }

  String? get _authorizationToken {
    final String? token = StorageService.token;
    if (token == null || token.isEmpty) {
      return null;
    }

    if (token.toLowerCase().startsWith('bearer ')) {
      return token;
    }

    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    if (tokenType.isEmpty) {
      return 'Bearer $token';
    }

    return '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';
  }

  Future<SendMessageResponseModel> sendMessage(int receiverId, String message) async {
    final response = await _networkCaller.postRequest(
      ApiEndpoints.sendMessage,
      token: _authorizationToken,
      body: {
        'receiver_id': receiverId,
        'message': message,
      },
    );

    if (response.isSuccess) {
      final dynamic data = response.responseData;
      if (data is Map<String, dynamic>) {
        final parsed = SendMessageResponseModel.fromJson(data);
        return SendMessageResponseModel(
          success: true,
          message: parsed.message ?? 'Message sent successfully',
          data: parsed.data,
        );
      }

      return SendMessageResponseModel(
        success: true,
        message: 'Message sent successfully',
        data: null,
      );
    }
    
    // Use the error message from the response if available
    return SendMessageResponseModel(
      success: false,
      message: response.errorMessage.isNotEmpty 
          ? response.errorMessage 
          : 'Failed to send message',
    );
  }

  dynamic _extractConversationsPayload(dynamic responseData) {
    if (responseData is Map<String, dynamic>) {
      final dynamic nested = responseData['data'] ??
          responseData['conversations'] ??
          responseData['items'] ??
          responseData['results'];
      if (nested is Map) {
        return nested;
      }
      return responseData;
    }
    return responseData;
  }

  dynamic _extractMessagesPayload(dynamic responseData) {
    if (responseData is List || responseData is Map<String, dynamic>) {
      if (responseData is Map<String, dynamic>) {
        final dynamic nested = responseData['data'] ??
            responseData['messages'] ??
            responseData['conversation'] ??
            responseData['result'];
        if (nested != null) {
          return nested;
        }
      }
      return responseData;
    }
    return null;
  }
}
