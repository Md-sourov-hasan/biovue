import 'package:biovue/core/models/user_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/controllers/messaging_controller.dart';
import 'package:get/get.dart';

class PendingMessagesController extends GetxController {
  late final MessagingController _messagingController;

  final RxList<UserModel> unreadUsers = <UserModel>[].obs;
  final RxInt unreadCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _messagingController = Get.isRegistered<MessagingController>()
        ? Get.find<MessagingController>()
        : Get.put(MessagingController(autoFetch: true, autoRefresh: false));
    if (_messagingController.conversations.isEmpty) {
      _messagingController.fetchConversations();
    }
    _refreshUnread();

    everAll(
      [
        _messagingController.allUsers,
        _messagingController.conversations,
        _messagingController.lastOpenedMessageIdByUser,
      ],
      (_) => _refreshUnread(),
    );
  }

  Future<void> refresh() async {
    await _messagingController.refreshUsers();
    _refreshUnread();
  }

  MessagingController get messagingController => _messagingController;

  void _refreshUnread() {
    final List<UserModel> source = List<UserModel>.from(
      _messagingController.allUsers.where(
        (user) => user.id != _messagingController.currentUserId,
      ),
    );

    final List<UserModel> unread = source
        .where((user) => _messagingController.hasUnreadForUser(user.id))
        .toList();

    unread.sort((a, b) {
      final aDate = _lastMessageTime(a.id);
      final bDate = _lastMessageTime(b.id);
      if (aDate == null && bDate == null) return a.name.compareTo(b.name);
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      return bDate.compareTo(aDate);
    });

    unreadUsers.assignAll(unread);
    unreadCount.value = unread.length;
  }

  DateTime? _lastMessageTime(int userId) {
    final message = _messagingController.lastMessageForUser(userId);
    if (message == null) return null;
    return DateTime.tryParse(message.createdAt);
  }
}
