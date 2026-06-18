import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/models/message_model.dart';
import 'package:biovue/core/models/user_model.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/data/services/messaging_realtime_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/data/services/messaging_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';

class MessagingController extends GetxController {
  MessagingController({
    this.autoFetch = true,
    this.autoRefresh = true,
  });

  final bool autoFetch;
  final bool autoRefresh;

  final MessagingService _messagingService = MessagingService();
  final MessagingRealtimeService _messagingRealtimeService =
      MessagingRealtimeService();
  final NetworkCaller _networkCaller = NetworkCaller();
  Timer? _messagePollingTimer;
  Timer? _conversationPollingTimer;

  var isLoadingUsers = false.obs;
  var isLoadingConversations = false.obs;
  var conversationsError = ''.obs;
  var isSendingMessage = false.obs;
  var allUsers = <UserModel>[].obs;
  var filteredUsers = <UserModel>[].obs;
  var searchController = TextEditingController();

  // New state for conversations
  var conversations = <String, List<MessageModel>>{}.obs;
  var messages = <MessageModel>[].obs;
  var isLoadingMessages = false.obs;
  var messagesError = ''.obs;
  var activeChatUserId = RxnInt();
  final RxMap<String, int> lastOpenedMessageIdByUser = <String, int>{}.obs;
  final RxSet<int> pendingMessageIds = <int>{}.obs;
  final RxSet<int> sentMessageIds = <int>{}.obs;
  final RxSet<int> deliveredMessageIds = <int>{}.obs;
  final RxMap<int, String> userProfileImages = <int, String>{}.obs;
  final Set<int> _profileImageRequestsInFlight = <int>{};

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) {
      fetchConversations();
    }
    if (autoRefresh) {
      startConversationsAutoRefresh();
    }
    searchController.addListener(_filterUsers);
    if (currentUserId > 0) {
      ensureUserProfileImage(currentUserId);
      unawaited(
        _messagingRealtimeService.connect(
          userId: currentUserId,
          onMessage: _handleIncomingRealtimeMessage,
        ),
      );
    }
  }

  @override
  void onClose() {
    stopMessagesAutoRefresh();
    stopConversationsAutoRefresh();
    unawaited(_messagingRealtimeService.disconnect());
    searchController.dispose();
    super.onClose();
  }

  Future<void> fetchConversations() async {
    if (isLoadingConversations.value) {
      return;
    }
    try {
      isLoadingConversations(true);
      isLoadingUsers(true);
      conversationsError('');
      final data = await _messagingService.getConversations();
      conversations.assignAll(data);
      _syncUsersFromConversations();
    } catch (e) {
      conversationsError('Failed to fetch conversations: $e');
      debugPrint(conversationsError.value);
    } finally {
      isLoadingConversations(false);
      isLoadingUsers(false);
    }
  }

  Future<void> fetchMessagesForUser(int userId,
      {bool showLoader = true}) async {
    if (showLoader) {
      isLoadingMessages(true);
    }
    messagesError('');
    try {
      final latestMessages =
          await _messagingService.getMessagesByUserId(userId);
      final cachedMessages =
          conversations[userId.toString()] ?? <MessageModel>[];
      final merged = _mergeUniqueMessages(cachedMessages, latestMessages);
      messages.assignAll(_sortedMessages(merged));
      _markDeliveredByPeerActivity(userId, messages);

      // Keep conversations cache updated so list view stays fresh.
      conversations[userId.toString()] = List<MessageModel>.from(messages);
      conversations.refresh();
      markChatAsRead(userId);

      ensureUserProfileImage(userId);
      for (final message in messages) {
        if (message.senderId > 0) {
          ensureUserProfileImage(message.senderId, seedUser: message.sender);
        }
        if (message.receiverId > 0) {
          ensureUserProfileImage(
            message.receiverId,
            seedUser: message.receiver,
          );
        }
      }
    } catch (e) {
      messagesError('Failed to load messages: $e');
      final fallback = conversations[userId.toString()] ?? <MessageModel>[];
      messages.assignAll(_sortedMessages(fallback));
    } finally {
      if (showLoader) {
        isLoadingMessages(false);
      }
    }
  }

  Future<void> refreshUsers() async {
    await Future.wait(<Future<void>>[
      fetchConversations(),
      if (activeChatUserId.value != null)
        fetchMessagesForUser(activeChatUserId.value!, showLoader: false),
    ]);
  }

  Future<void> openChat(int userId) async {
    activeChatUserId.value = userId;
    ensureUserProfileImage(userId);
    await fetchMessagesForUser(userId);
    markChatAsRead(userId);
    startMessagesAutoRefresh();
  }

  void openChatWithoutFetch(int userId) {
    activeChatUserId.value = userId;
    messagesError('');
    final cached = conversations[userId.toString()] ?? <MessageModel>[];
    messages.assignAll(_sortedMessages(cached));
    isLoadingMessages(false);
    stopMessagesAutoRefresh();
  }

  Future<void> refreshActiveChat({bool showLoader = false}) async {
    final int? userId = activeChatUserId.value;
    if (userId == null) return;
    await fetchMessagesForUser(userId, showLoader: showLoader);
  }

  void startMessagesAutoRefresh() {
    stopMessagesAutoRefresh();
    _messagePollingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      refreshActiveChat();
    });
  }

  void stopMessagesAutoRefresh() {
    _messagePollingTimer?.cancel();
    _messagePollingTimer = null;
  }

  void startConversationsAutoRefresh() {
    stopConversationsAutoRefresh();
    if (!autoRefresh) {
      return;
    }
    _conversationPollingTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      fetchConversations();
    });
  }

  void stopConversationsAutoRefresh() {
    _conversationPollingTimer?.cancel();
    _conversationPollingTimer = null;
  }

  void _filterUsers() {
    final query = searchController.text.toLowerCase();
    final List<UserModel> source =
        List<UserModel>.from(allUsers.where((u) => u.id != currentUserId));
    source.sort(_compareUsersByRecentMessage);

    if (query.isEmpty) {
      filteredUsers.assignAll(source);
    } else {
      filteredUsers.assignAll(
        source.where((user) {
          final name = user.name.toLowerCase();
          final email = user.email.toLowerCase();
          return name.contains(query) || email.contains(query);
        }).toList(),
      );
    }
  }

  void _syncUsersFromConversations() {
    final Map<int, UserModel> byId = <int, UserModel>{};
    conversations.forEach((key, list) {
      if (list.isEmpty) return;
      final MessageModel latest = _sortedMessages(list).last;
      final UserModel? peer = _peerUserFromMessage(latest);
      if (peer == null) return;
      if (peer.id == currentUserId) return;
      byId[peer.id] = peer;
    });

    allUsers.assignAll(byId.values.toList());
    for (final user in byId.values) {
      ensureUserProfileImage(user.id, seedUser: user);
    }
    _filterUsers();
  }

  UserModel? _peerUserFromMessage(MessageModel message) {
    if (message.senderId != currentUserId) {
      return message.sender ?? _fallbackUser(message.senderId);
    }
    if (message.receiverId != currentUserId) {
      return message.receiver ?? _fallbackUser(message.receiverId);
    }
    return null;
  }

  UserModel _fallbackUser(int userId) {
    return UserModel(
      id: userId,
      name: 'User $userId',
      email: '',
      status: true,
      termsAccepted: 0,
      userType: '',
      createdAt: '',
      updatedAt: '',
      imageUrl: null,
      profile: null,
      medicalHistory: null,
      emailVerifiedAt: null,
      otpExpireAt: null,
      planId: null,
      professionType: null,
    );
  }

  Future<bool> sendMessage(int receiverId, String message) async {
    if (message.trim().isEmpty) return false;

    final int tempMessageId = -DateTime.now().millisecondsSinceEpoch;
    final MessageModel tempMessage = MessageModel(
      id: tempMessageId,
      senderId: currentUserId,
      receiverId: receiverId,
      message: message.trim(),
      createdAt: DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
    );
    pendingMessageIds.add(tempMessageId);
    messages.add(tempMessage);
    messages.assignAll(_sortedMessages(messages));

    try {
      isSendingMessage(true);
      final response = await _messagingService.sendMessage(receiverId, message);
      if (response.success) {
        messages.removeWhere((m) => m.id == tempMessageId);
        pendingMessageIds.remove(tempMessageId);
        if (response.data != null) {
          _mergeRealtimeMessageIntoState(response.data!);
          sentMessageIds.add(response.data!.id);
        }

        await fetchMessagesForUser(receiverId, showLoader: false);
        await fetchConversations();
        return true;
      } else {
        messages.removeWhere((m) => m.id == tempMessageId);
        pendingMessageIds.remove(tempMessageId);
        Get.snackbar('Error', response.message ?? 'Failed to send message');
        return false;
      }
    } catch (e) {
      messages.removeWhere((m) => m.id == tempMessageId);
      pendingMessageIds.remove(tempMessageId);
      Get.snackbar('Error', 'An error occurred: $e');
      return false;
    } finally {
      isSendingMessage(false);
    }
  }

  MessageModel? lastMessageForUser(int userId) {
    final messages = conversations[userId.toString()];
    if (messages == null || messages.isEmpty) return null;
    final sorted = _sortedMessages(messages);
    return sorted.isNotEmpty ? sorted.last : null;
  }

  bool hasUnreadForUser(int userId) {
    final list = conversations[userId.toString()];
    if (list == null || list.isEmpty) return false;
    final MessageModel latest = _sortedMessages(list).last;
    final String key = userId.toString();
    final int? cached = lastOpenedMessageIdByUser[key];
    final int stored = StorageService.getLastReadMessageId(userId);
    final int lastOpenedId =
        cached == null ? stored : (stored > cached ? stored : cached);
    if (cached == null || stored > cached) {
      lastOpenedMessageIdByUser[key] = lastOpenedId;
    }
    return latest.senderId == userId && latest.id > lastOpenedId;
  }

  void markChatAsRead(int userId) {
    final list = conversations[userId.toString()];
    if (list == null || list.isEmpty) return;
    final MessageModel latest = _sortedMessages(list).last;
    lastOpenedMessageIdByUser[userId.toString()] = latest.id;
    StorageService.saveLastReadMessageId(
      chatUserId: userId,
      messageId: latest.id,
    );
  }

  String deliveryStatusForMessage(MessageModel message) {
    if (message.senderId != currentUserId) return '';
    final String? serverStatus = _serverDeliveryStatus(message);
    if (serverStatus != null) return serverStatus;
    if (pendingMessageIds.contains(message.id)) return 'Sending';
    if (deliveredMessageIds.contains(message.id)) return 'Delivered';
    return 'Sent';
  }

  String? resolveUserImage(int userId, {UserModel? user}) {
    final String? userProvided = _normalizeImageUrl(
      user?.profile?.image ?? user?.imageUrl,
    );
    if (userProvided != null) {
      return userProvided;
    }
    final String? cached = _normalizeImageUrl(userProfileImages[userId]);
    return cached;
  }

  Future<void> ensureUserProfileImage(int userId, {UserModel? seedUser}) async {
    if (userId <= 0) {
      return;
    }

    final String? seededImage = _normalizeImageUrl(
      seedUser?.profile?.image ?? seedUser?.imageUrl,
    );
    if (seededImage != null) {
      userProfileImages[userId] = seededImage;
      return;
    }

    if (_normalizeImageUrl(userProfileImages[userId]) != null) {
      return;
    }

    final String? token = _authorizationToken;
    if (token == null || _profileImageRequestsInFlight.contains(userId)) {
      return;
    }

    _profileImageRequestsInFlight.add(userId);
    try {
      final response = await _networkCaller.getRequest(
        ApiEndpoints.getMyProfile(userId.toString()),
        token: token,
      );
      if (!response.isSuccess) {
        return;
      }

      final String? profileImageUrl =
          _extractProfileImageUrl(response.responseData);
      if (profileImageUrl != null) {
        userProfileImages[userId] = profileImageUrl;
      }
    } catch (_) {
      // Ignore and fallback to placeholder avatar.
    } finally {
      _profileImageRequestsInFlight.remove(userId);
    }
  }

  List<MessageModel> _sortedMessages(List<MessageModel> list) {
    final copy = List<MessageModel>.from(list);
    copy.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return copy;
  }

  int _compareUsersByRecentMessage(UserModel a, UserModel b) {
    final aDate = _lastMessageTimeForUser(a.id);
    final bDate = _lastMessageTimeForUser(b.id);
    if (aDate == null && bDate == null) return a.name.compareTo(b.name);
    if (aDate == null) return 1;
    if (bDate == null) return -1;
    return bDate.compareTo(aDate);
  }

  DateTime? _lastMessageTimeForUser(int userId) {
    final list = conversations[userId.toString()];
    if (list == null || list.isEmpty) return null;
    final latest = _sortedMessages(list).last;
    return DateTime.tryParse(latest.createdAt);
  }

  List<MessageModel> _mergeUniqueMessages(
    List<MessageModel> first,
    List<MessageModel> second,
  ) {
    final Map<int, MessageModel> byId = <int, MessageModel>{};
    for (final message in first) {
      byId[message.id] = message;
    }
    for (final message in second) {
      byId[message.id] = message;
    }
    return byId.values.toList();
  }

  void _handleIncomingRealtimeMessage(MessageModel message) {
    _mergeRealtimeMessageIntoState(message);
  }

  void _mergeRealtimeMessageIntoState(MessageModel message) {
    final int peerUserId = _peerUserIdForMessage(message);
    if (peerUserId <= 0) {
      return;
    }

    _removeMatchingPendingMessages(message, peerUserId);

    final String conversationKey = peerUserId.toString();
    final List<MessageModel> currentConversation =
        conversations[conversationKey] ?? <MessageModel>[];
    final List<MessageModel> mergedConversation = _sortedMessages(
      _mergeUniqueMessages(currentConversation, <MessageModel>[message]),
    );
    conversations[conversationKey] = mergedConversation;
    conversations.refresh();

    if (activeChatUserId.value == peerUserId) {
      messages.assignAll(
        _sortedMessages(
          _mergeUniqueMessages(messages, <MessageModel>[message]),
        ),
      );
      _markDeliveredByPeerActivity(peerUserId, messages);
      if (message.senderId == peerUserId) {
        markChatAsRead(peerUserId);
      }
    }

    if (message.senderId == currentUserId && message.id > 0) {
      pendingMessageIds.remove(message.id);
      sentMessageIds.add(message.id);
    }

    if (message.senderId > 0) {
      ensureUserProfileImage(message.senderId, seedUser: message.sender);
    }
    if (message.receiverId > 0) {
      ensureUserProfileImage(message.receiverId, seedUser: message.receiver);
    }

    _syncUsersFromConversations();
  }

  int _peerUserIdForMessage(MessageModel message) {
    if (message.senderId == currentUserId) {
      return message.receiverId;
    }
    if (message.receiverId == currentUserId) {
      return message.senderId;
    }

    final UserModel? peer = _peerUserFromMessage(message);
    return peer?.id ?? 0;
  }

  void _removeMatchingPendingMessages(
    MessageModel confirmedMessage,
    int peerUserId,
  ) {
    final DateTime? confirmedCreatedAt = DateTime.tryParse(
      confirmedMessage.createdAt,
    );
    final Set<int> tempIdsToRemove = <int>{};

    bool isSamePendingMessage(MessageModel candidate) {
      if (candidate.id >= 0) {
        return false;
      }
      if (candidate.senderId != confirmedMessage.senderId ||
          candidate.receiverId != confirmedMessage.receiverId) {
        return false;
      }
      if (candidate.message.trim() != confirmedMessage.message.trim()) {
        return false;
      }
      if (confirmedCreatedAt == null) {
        return true;
      }
      final DateTime? candidateCreatedAt =
          DateTime.tryParse(candidate.createdAt);
      if (candidateCreatedAt == null) {
        return true;
      }
      return confirmedCreatedAt
              .difference(candidateCreatedAt)
              .inMinutes
              .abs() <=
          2;
    }

    for (final MessageModel message in messages) {
      if (isSamePendingMessage(message)) {
        tempIdsToRemove.add(message.id);
      }
    }

    final List<MessageModel> cachedConversation =
        conversations[peerUserId.toString()] ?? <MessageModel>[];
    for (final MessageModel message in cachedConversation) {
      if (isSamePendingMessage(message)) {
        tempIdsToRemove.add(message.id);
      }
    }

    if (tempIdsToRemove.isEmpty) {
      return;
    }

    messages.removeWhere((MessageModel message) {
      return tempIdsToRemove.contains(message.id);
    });
    final List<MessageModel> cleanedConversation =
        List<MessageModel>.from(cachedConversation)
          ..removeWhere((MessageModel message) {
            return tempIdsToRemove.contains(message.id);
          });
    conversations[peerUserId.toString()] = cleanedConversation;
    pendingMessageIds.removeAll(tempIdsToRemove);
  }

  void _markDeliveredByPeerActivity(int peerUserId, List<MessageModel> list) {
    // Without a server read-receipt field, treat peer activity in the thread as
    // delivery signal for previously sent messages.
    final MessageModel? peerLatest = _latestMessageFromSender(list, peerUserId);
    if (peerLatest == null) return;
    final DateTime? peerLatestTime = DateTime.tryParse(peerLatest.createdAt);
    if (peerLatestTime == null) return;

    for (final message in list) {
      if (message.senderId != currentUserId || message.id <= 0) continue;
      final created = DateTime.tryParse(message.createdAt);
      if (created == null) continue;
      if (created.isBefore(peerLatestTime) ||
          created.isAtSameMomentAs(peerLatestTime)) {
        deliveredMessageIds.add(message.id);
        sentMessageIds.remove(message.id);
      }
    }
  }

  MessageModel? _latestMessageFromSender(
      List<MessageModel> list, int senderId) {
    MessageModel? latest;
    for (final message in list) {
      if (message.senderId != senderId) continue;
      if (latest == null) {
        latest = message;
        continue;
      }
      if (message.createdAt.compareTo(latest.createdAt) > 0) {
        latest = message;
      }
    }
    return latest;
  }

  String? _serverDeliveryStatus(MessageModel message) {
    final String seen = (message.seenAt ?? '').trim();
    if (seen.isNotEmpty && seen.toLowerCase() != 'null') {
      return 'Seen';
    }
    final String delivered = (message.deliveredAt ?? '').trim();
    if (delivered.isNotEmpty && delivered.toLowerCase() != 'null') {
      return 'Delivered';
    }
    return null;
  }

  String? _extractProfileImageUrl(dynamic responseData) {
    final Map<String, dynamic>? rootMap = _asStringMap(responseData);
    if (rootMap == null) {
      return null;
    }

    final Map<String, dynamic>? dataMap = _asStringMap(rootMap['data']);
    final Map<String, dynamic>? profileMap = _asStringMap(dataMap?['profile']);

    return _firstNonEmptyString(<dynamic>[
      profileMap?['image'],
      profileMap?['current_image'],
      dataMap?['image_url'],
      rootMap['image_url'],
    ]);
  }

  String? _firstNonEmptyString(List<dynamic> values) {
    for (final dynamic value in values) {
      final String? normalized = _normalizeImageUrl(value);
      if (normalized != null) {
        return normalized;
      }
    }
    return null;
  }

  String? _normalizeImageUrl(dynamic value) {
    final String normalized = (value ?? '').toString().trim();
    if (normalized.isEmpty || normalized.toLowerCase() == 'null') {
      return null;
    }
    if (normalized.startsWith('http://')) {
      return 'https://${normalized.substring(7)}';
    }
    return normalized;
  }

  Map<String, dynamic>? _asStringMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map(
        (dynamic key, dynamic mapValue) => MapEntry(key.toString(), mapValue),
      );
    }
    return null;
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

  int get currentUserId => int.tryParse(StorageService.userId ?? '') ?? 0;
}
