import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:biovue/core/models/message_model.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/data/services/messaging_realtime_config.dart';
import 'package:flutter/foundation.dart';

class MessagingRealtimeService {
  final NetworkCaller _networkCaller = NetworkCaller();

  WebSocket? _socket;
  StreamSubscription<dynamic>? _socketSubscription;
  Timer? _reconnectTimer;
  bool _isDisposed = false;
  bool _isConnecting = false;
  int? _connectedUserId;
  void Function(MessageModel message)? _onMessage;

  bool get isConfigured => MessagingRealtimeConfig.isConfigured;

  Future<void> connect({
    required int userId,
    required void Function(MessageModel message) onMessage,
  }) async {
    _onMessage = onMessage;
    _connectedUserId = userId;
    _isDisposed = false;

    if (kIsWeb || userId <= 0 || !MessagingRealtimeConfig.isConfigured) {
      return;
    }

    if (_isConnecting) {
      return;
    }

    final String? token = _authorizationToken;
    if (token == null || token.isEmpty) {
      return;
    }

    _isConnecting = true;
    _reconnectTimer?.cancel();

    try {
      await _closeSocket();
      final WebSocket socket = await WebSocket.connect(
        MessagingRealtimeConfig.socketUri.toString(),
        headers: <String, dynamic>{
          'Accept': 'application/json',
          'Authorization': token,
        },
      );
      _socket = socket;
      _socketSubscription = socket.listen(
        _handleSocketMessage,
        onDone: _handleSocketClosed,
        onError: (_) => _scheduleReconnect(),
        cancelOnError: true,
      );
    } catch (error, stackTrace) {
      debugPrint('Realtime socket connect failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      _scheduleReconnect();
    } finally {
      _isConnecting = false;
    }
  }

  Future<void> disconnect() async {
    _connectedUserId = null;
    _reconnectTimer?.cancel();
    _isDisposed = true;
    await _closeSocket();
  }

  void _handleSocketMessage(dynamic rawEvent) {
    final Map<String, dynamic>? envelope = _toMap(rawEvent);
    if (envelope == null) {
      return;
    }

    final String eventName = envelope['event']?.toString() ?? '';
    final dynamic eventData = _decodeData(envelope['data']);

    switch (eventName) {
      case 'pusher:connection_established':
        final String? socketId = _extractSocketId(eventData);
        if (socketId != null && _connectedUserId != null) {
          unawaited(_authorizeAndSubscribe(socketId, _connectedUserId!));
        }
        return;
      case 'pusher:ping':
        _sendEvent(
          'pusher:pong',
          const <String, dynamic>{},
        );
        return;
    }

    if (!_isMessageEvent(eventName)) {
      return;
    }

    final Map<String, dynamic>? payload = _extractMessagePayload(eventData);
    if (payload == null) {
      return;
    }

    try {
      final MessageModel message = MessageModel.fromJson(payload);
      _onMessage?.call(message);
    } catch (error) {
      debugPrint('Realtime message parse failed: $error');
    }
  }

  Future<void> _authorizeAndSubscribe(String socketId, int userId) async {
    final String? token = _authorizationToken;
    if (token == null || token.isEmpty) {
      return;
    }

    final String channelName = MessagingRealtimeConfig.privateChannelName(
      userId,
    );
    final response = await _networkCaller.postRequest(
      MessagingRealtimeConfig.authEndpoint,
      token: token,
      body: <String, dynamic>{
        'socket_id': socketId,
        'channel_name': channelName,
      },
    );

    if (!response.isSuccess) {
      debugPrint('Realtime auth failed: ${response.errorMessage}');
      _scheduleReconnect();
      return;
    }

    final Map<String, dynamic>? authPayload = _toMap(response.responseData);
    final String authToken = authPayload?['auth']?.toString() ?? '';
    if (authToken.isEmpty) {
      debugPrint('Realtime auth payload missing auth token.');
      _scheduleReconnect();
      return;
    }

    final Map<String, dynamic> subscribeData = <String, dynamic>{
      'channel': channelName,
      'auth': authToken,
    };

    final String channelData = authPayload?['channel_data']?.toString() ?? '';
    if (channelData.isNotEmpty) {
      subscribeData['channel_data'] = channelData;
    }

    _sendEvent('pusher:subscribe', subscribeData);
  }

  void _sendEvent(String eventName, Map<String, dynamic> data) {
    final WebSocket? socket = _socket;
    if (socket == null) {
      return;
    }

    socket.add(
      jsonEncode(
        <String, dynamic>{
          'event': eventName,
          'data': data,
        },
      ),
    );
  }

  dynamic _decodeData(dynamic value) {
    if (value is String) {
      final String trimmed = value.trim();
      if (trimmed.isEmpty) {
        return trimmed;
      }
      try {
        return jsonDecode(trimmed);
      } catch (_) {
        return value;
      }
    }
    return value;
  }

  String? _extractSocketId(dynamic eventData) {
    final Map<String, dynamic>? dataMap = _toMap(eventData);
    final String socketId = dataMap?['socket_id']?.toString() ?? '';
    return socketId.isEmpty ? null : socketId;
  }

  bool _isMessageEvent(String eventName) {
    return eventName == 'message.new' ||
        eventName.endsWith('.message.new') ||
        eventName.endsWith('\\MessageNew') ||
        eventName.endsWith('.MessageNew');
  }

  Map<String, dynamic>? _extractMessagePayload(dynamic eventData) {
    final Map<String, dynamic>? rootMap = _toMap(eventData);
    if (rootMap == null) {
      return null;
    }

    final dynamic nested = rootMap['message'] ?? rootMap['data'] ?? rootMap;
    return _toMap(nested);
  }

  Map<String, dynamic>? _toMap(dynamic raw) {
    final dynamic decoded = _decodeData(raw);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    if (decoded is Map) {
      return decoded.map(
        (dynamic key, dynamic value) => MapEntry(key.toString(), value),
      );
    }
    return null;
  }

  Future<void> _closeSocket() async {
    await _socketSubscription?.cancel();
    _socketSubscription = null;
    await _socket?.close();
    _socket = null;
  }

  void _handleSocketClosed() {
    if (_isDisposed) {
      return;
    }
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_isDisposed || _connectedUserId == null) {
      return;
    }
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      final int? userId = _connectedUserId;
      final void Function(MessageModel message)? onMessage = _onMessage;
      if (userId == null || onMessage == null) {
        return;
      }
      unawaited(connect(userId: userId, onMessage: onMessage));
    });
  }

  String? get _authorizationToken {
    final String token = (StorageService.token ?? '').trim();
    if (token.isEmpty) {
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
}
