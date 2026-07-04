import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/core/models/user_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/trainer_recommended_client_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/view_all_clients_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/controllers/messaging_controller.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class TrainerOverviewClient {
  final String userName;
  final String goal;
  final String projectionUsed;
  final String status;
  final String activity;
  final String connectedAt;
  final int? userId;

  const TrainerOverviewClient({
    required this.userName,
    required this.goal,
    required this.projectionUsed,
    required this.status,
    required this.activity,
    required this.connectedAt,
    required this.userId,
  });
}

class TrainerTodayAction {
  final String title;
  final String desc;
  final String link;

  const TrainerTodayAction({
    required this.title,
    required this.desc,
    required this.link,
  });
}

class OverviewStatsController extends GetxController {
  final NetworkCaller _networkCaller = NetworkCaller();
  MessagingController? _messagingController;
  Worker? _pendingMessagesWorker;

  final RxInt activeClientsCount = 0.obs;
  final RxInt attentionClientsCount = 0.obs;
  final RxInt pendingMessagesCount = 0.obs;
  final RxInt todaysCheckinsCount = 0.obs;
  final RxList<TrainerOverviewClient> clients = <TrainerOverviewClient>[].obs;
  final RxList<TrainerTodayAction> todayActions = <TrainerTodayAction>[].obs;
  final RxList<TrainerRecommendedClient> recommendedClients =
      <TrainerRecommendedClient>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isRecommendationsLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString recommendationsErrorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _bindPendingMessages();
    fetchOverview();
    fetchRecommendedClients();
  }

  Future<void> refresh() async {
    _bindPendingMessages();
    await Future.wait<void>([
      fetchOverview(),
      fetchRecommendedClients(),
      if (_messagingController != null)
        _messagingController!.fetchConversations(),
    ]);
    final messagingController = _messagingController;
    if (messagingController != null) {
      _updatePendingFromMessaging();
    }
  }

  Future<void> fetchOverview() async {
    if (isLoading.value) return;
    _bindPendingMessages();
    final String? token = _authorizationToken;
    if (token == null) {
      errorMessage.value = 'Session expired. Please log in again.';
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _networkCaller
          .getRequest(ApiEndpoints.trainerDashboard, token: token);

      if (!response.isSuccess) {
        errorMessage.value = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to load overview';
        return;
      }

      final Map<String, dynamic>? payload = _asStringMap(response.responseData);
      if (payload == null) {
        errorMessage.value = 'Invalid overview response';
        return;
      }

      final Map<String, dynamic>? stats = _asStringMap(payload['stats']);
      activeClientsCount.value = _readStatValue(stats, 'active_clients');
      attentionClientsCount.value = _readStatValue(stats, 'needing_attention');
      _updatePendingFromMessaging();
      todaysCheckinsCount.value = _readStatValue(stats, 'todays_checkins');

      final List<dynamic> rawClients = payload['client_table'] is List
          ? payload['client_table'] as List
          : <dynamic>[];
      final List<TrainerOverviewClient> mappedClients = rawClients
          .map(_asStringMap)
          .whereType<Map<String, dynamic>>()
          .map(
            (client) => TrainerOverviewClient(
              userName: (client['user_name'] ?? '').toString(),
              goal: (client['goal'] ?? '').toString(),
              projectionUsed: (client['projection_used'] ?? '').toString(),
              status: (client['status'] ?? '').toString(),
              activity: (client['activity'] ?? '').toString(),
              connectedAt: (client['connected_at'] ?? '').toString(),
              userId: _toInt(client['user_id']),
            ),
          )
          .toList();
      clients.assignAll(mappedClients);

      final List<dynamic> rawActions = payload['today_actions'] is List
          ? payload['today_actions'] as List
          : <dynamic>[];
      final List<TrainerTodayAction> mappedActions = rawActions
          .map(_asStringMap)
          .whereType<Map<String, dynamic>>()
          .map(
            (action) => TrainerTodayAction(
              title: (action['title'] ?? '').toString(),
              desc: (action['desc'] ?? action['description'] ?? '').toString(),
              link: (action['link'] ?? '').toString(),
            ),
          )
          .toList();
      todayActions.assignAll(mappedActions);
    } catch (e) {
      errorMessage.value = 'Failed to load overview: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchRecommendedClients() async {
    if (isRecommendationsLoading.value) return;

    final String? token = _authorizationToken;
    final String trainerId = (StorageService.userId ?? '').trim();
    if (token == null) {
      recommendationsErrorMessage.value =
          'Session expired. Please log in again.';
      return;
    }
    if (trainerId.isEmpty) {
      recommendationsErrorMessage.value =
          'Unable to load recommendations right now.';
      return;
    }

    try {
      isRecommendationsLoading.value = true;
      recommendationsErrorMessage.value = '';

      final response = await _networkCaller.getRequest(
        ApiEndpoints.recommendClient(trainerId),
        token: token,
      );

      if (!response.isSuccess) {
        recommendationsErrorMessage.value = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to load recommendations';
        return;
      }

      final List<dynamic> rawSuggestions = _extractSuggestionList(
        response.responseData,
      );

      final List<TrainerRecommendedClient> mappedClients = rawSuggestions
          .map(_asStringMap)
          .whereType<Map<String, dynamic>>()
          .map(TrainerRecommendedClient.fromJson)
          .toList()
        ..sort((a, b) {
          final int left = a.priority <= 0 ? 999 : a.priority;
          final int right = b.priority <= 0 ? 999 : b.priority;
          return left.compareTo(right);
        });

      recommendedClients.assignAll(mappedClients);
    } catch (e) {
      recommendationsErrorMessage.value = 'Failed to load recommendations: $e';
    } finally {
      isRecommendationsLoading.value = false;
    }
  }

  List<TrainerRecommendedClient> get resolvedRecommendedClients {
    return recommendedClients
        .map(_mergeRecommendedClientWithOverview)
        .toList(growable: false);
  }

  List<TrainerRecommendedClient> get highPriorityRecommendedClients {
    final List<TrainerRecommendedClient> resolved = resolvedRecommendedClients;
    final List<TrainerRecommendedClient> highPriority = resolved
        .where((client) => client.isHighPriority)
        .toList(growable: false);

    if (highPriority.isNotEmpty) {
      return highPriority;
    }

    return resolved.take(3).toList(growable: false);
  }

  ClientModel? connectedClientModelFor(int userId) {
    final TrainerOverviewClient? overviewClient = _findOverviewClient(userId);
    if (overviewClient == null) {
      return null;
    }

    return ClientModel.fromOverview(
      id: overviewClient.userId ?? 0,
      name: overviewClient.userName,
      goal: overviewClient.goal,
      status: overviewClient.status,
      activity: overviewClient.activity,
      projectionUsed: overviewClient.projectionUsed,
    );
  }

  void _bindPendingMessages() {
    _messagingController = Get.isRegistered<MessagingController>()
        ? Get.find<MessagingController>()
        : Get.put(MessagingController(autoFetch: true, autoRefresh: false));
    if (_messagingController!.conversations.isEmpty) {
      _messagingController!.fetchConversations();
    }
    _updatePendingFromMessaging();
    _pendingMessagesWorker?.dispose();
    _pendingMessagesWorker = everAll(
      [
        _messagingController!.allUsers,
        _messagingController!.conversations,
        _messagingController!.lastOpenedMessageIdByUser,
      ],
      (_) => _updatePendingFromMessaging(),
    );
  }

  void _updatePendingFromMessaging() {
    final MessagingController? controller = _messagingController;
    if (controller == null) {
      pendingMessagesCount.value = 0;
      return;
    }
    final List<UserModel> source = List<UserModel>.from(
      controller.allUsers.where((user) => user.id != controller.currentUserId),
    );
    final int unread =
        source.where((user) => controller.hasUnreadForUser(user.id)).length;
    pendingMessagesCount.value = unread;
  }

  int _readStatValue(Map<String, dynamic>? stats, String key) {
    if (stats == null) return 0;
    final Map<String, dynamic>? entry = _asStringMap(stats[key]);
    final dynamic rawValue = entry?['value'];
    if (rawValue is int) return rawValue;
    if (rawValue is num) return rawValue.toInt();
    return int.tryParse(rawValue?.toString() ?? '') ?? 0;
  }

  List<dynamic> _extractSuggestionList(dynamic value) {
    if (value is List) {
      return value;
    }

    final Map<String, dynamic>? root = _asStringMap(value);
    if (root == null) {
      return const <dynamic>[];
    }

    final dynamic directSuggestions = root['suggestions'];
    if (directSuggestions is List) {
      return directSuggestions;
    }

    final Map<String, dynamic>? data = _asStringMap(root['data']);
    if (data != null && data['suggestions'] is List) {
      return data['suggestions'] as List<dynamic>;
    }

    return const <dynamic>[];
  }

  Map<String, dynamic>? _asStringMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    return null;
  }

  TrainerRecommendedClient _mergeRecommendedClientWithOverview(
    TrainerRecommendedClient client,
  ) {
    final TrainerOverviewClient? overviewClient = _findOverviewClient(
      client.userId,
    );
    if (overviewClient == null) {
      return client;
    }

    return client.copyWith(
      name:
          client.name.trim().isNotEmpty ? client.name : overviewClient.userName,
      goal: client.goal.trim().isNotEmpty ? client.goal : overviewClient.goal,
      status: client.status.trim().isNotEmpty
          ? client.status
          : overviewClient.status,
      activity: client.activity.trim().isNotEmpty
          ? client.activity
          : overviewClient.activity,
      projectionUsed: client.projectionUsed.trim().isNotEmpty
          ? client.projectionUsed
          : overviewClient.projectionUsed,
    );
  }

  TrainerOverviewClient? _findOverviewClient(int userId) {
    if (userId <= 0) return null;
    for (final TrainerOverviewClient client in clients) {
      if (client.userId == userId) {
        return client;
      }
    }
    return null;
  }

  int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  String? get _authorizationToken {
    final String? token = StorageService.token;
    if (token == null || token.isEmpty) return null;
    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    if (tokenType.isEmpty) return 'Bearer $token';
    return '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';
  }

  Future<bool> giftCredit({
    required int receiverId,
    required int amount,
  }) async {
    final String? token = _authorizationToken;
    if (token == null) {
      EasyLoading.showError('Session expired. Please log in again.');
      return false;
    }

    EasyLoading.show(status: 'Gifting projection...');
    try {
      final response = await _networkCaller.postRequest(
        ApiEndpoints.giftCredit,
        body: <String, dynamic>{
          'receiver_ids': [receiverId],
          'amount': amount,
        },
        token: token,
      );

      EasyLoading.dismiss();

      if (!response.isSuccess) {
        EasyLoading.showError(
          response.errorMessage.isNotEmpty
              ? response.errorMessage
              : 'Failed to gift projection.',
        );
        return false;
      }

      final Map<String, dynamic>? data = _asStringMap(response.responseData);
      final String message = data?['message'] ?? 'Successfully gifted projection.';
      EasyLoading.showSuccess(message);

      await refresh();
      return true;
    } catch (e) {
      EasyLoading.dismiss();
      EasyLoading.showError('Error: $e');
      return false;
    }
  }

  Future<bool> disconnectClient(int userId) async {
    final String? token = _authorizationToken;
    if (token == null) {
      EasyLoading.showError('Session expired. Please log in again.');
      return false;
    }

    EasyLoading.show(status: 'Disconnecting client...');
    try {
      final response = await _networkCaller.postRequest(
        ApiEndpoints.cancelConnectedUser,
        body: <String, dynamic>{
          'user_id': userId,
        },
        token: token,
      );

      EasyLoading.dismiss();

      if (!response.isSuccess) {
        EasyLoading.showError(
          response.errorMessage.isNotEmpty
              ? response.errorMessage
              : 'Failed to disconnect client.',
        );
        return false;
      }

      final Map<String, dynamic>? data = _asStringMap(response.responseData);
      final String message = data?['message'] ?? 'Successfully disconnected client.';
      EasyLoading.showSuccess(message);

      await refresh();
      return true;
    } catch (e) {
      EasyLoading.dismiss();
      EasyLoading.showError('Error: $e');
      return false;
    }
  }

  @override
  void onClose() {
    _pendingMessagesWorker?.dispose();
    super.onClose();
  }
}
