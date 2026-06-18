import 'package:biovue/core/core.dart';
import 'package:biovue/core/models/message_model.dart';
import 'package:biovue/core/models/user_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/controllers/messaging_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/data/services/messaging_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SendMotivationController extends GetxController {
  SendMotivationController({this.preselectedUserId});

  final int? preselectedUserId;
  final MessagingController messagingController =
      Get.isRegistered<MessagingController>()
          ? Get.find<MessagingController>()
          : Get.put(MessagingController());
  final MessagingService messagingService = MessagingService();
  final RxList<UserModel> allUsers = <UserModel>[].obs;
  Worker? _conversationWorker;

  final List<String> presets = const <String>[
    "Great progress this week - keep going!",
    "Consistency matters more than perfection.",
    "Small daily actions lead to big results.",
  ];

  final TextEditingController messageController = TextEditingController();
  final TextEditingController clientSearchController = TextEditingController();

  final RxString clientSearchQuery = ''.obs;
  final RxInt selectedPreset = 0.obs;
  final RxSet<int> selectedUserIds = <int>{}.obs;
  final RxSet<int> pickerSelectedUserIds = <int>{}.obs;
  final RxInt pickerSelectionVersion = 0.obs;
  final RxBool isSending = false.obs;
  final RxString lastSendSummary = ''.obs;

  @override
  void onInit() {
    super.onInit();
    messageController.text = presets.first;
    clientSearchController.addListener(_syncSearchQuery);
    _ensureUsersLoaded();
    _conversationWorker = ever(
      messagingController.conversations,
      (_) => _syncUsersFromConversations(),
    );
  }

  @override
  void onClose() {
    messageController.dispose();
    clientSearchController.dispose();
    _conversationWorker?.dispose();
    super.onClose();
  }

  Future<void> _ensureUsersLoaded() async {
    if (messagingController.conversations.isEmpty) {
      await messagingController.fetchConversations();
    } else {
      _syncUsersFromConversations();
    }
    if (preselectedUserId != null) {
      final user = allUsers.firstWhereOrNull(
        (u) => u.id == preselectedUserId,
      );
      if (user != null) {
        selectedUserIds.add(user.id);
      }
    }
  }

  void _syncSearchQuery() {
    clientSearchQuery.value = clientSearchController.text.trim().toLowerCase();
  }

  void _syncUsersFromConversations() {
    final Map<int, UserModel> byId = <int, UserModel>{};
    messagingController.conversations.forEach((key, list) {
      if (list.isEmpty) return;
      final int userId = int.tryParse(key) ?? 0;
      final MessageModel? latest =
          messagingController.lastMessageForUser(userId);
      if (latest == null) return;
      final UserModel? peer = _peerUserFromMessage(latest, userId);
      if (peer == null) return;
      if (peer.id == messagingController.currentUserId) return;
      byId[peer.id] = peer;
    });
    allUsers.assignAll(byId.values.toList());
  }

  UserModel? _peerUserFromMessage(MessageModel message, int fallbackUserId) {
    if (message.senderId != messagingController.currentUserId) {
      return message.sender ?? _fallbackUser(message.senderId);
    }
    if (message.receiverId != messagingController.currentUserId) {
      return message.receiver ?? _fallbackUser(message.receiverId);
    }
    if (fallbackUserId != 0) {
      return _fallbackUser(fallbackUserId);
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

  void setPreset(int index) {
    selectedPreset.value = index;
    messageController.text = presets[index];
  }

  List<UserModel> get filteredClients {
    final String query = clientSearchQuery.value;
    final list = allUsers
        .where((u) => u.id != messagingController.currentUserId)
        .where((u) {
      if (query.isEmpty) return true;
      return u.name.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query);
    }).toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  List<UserModel> get selectedUsers {
    return allUsers.where((u) => selectedUserIds.contains(u.id)).toList();
  }

  void toggleSelectedUser(int userId) {
    if (selectedUserIds.contains(userId)) {
      selectedUserIds.remove(userId);
    } else {
      selectedUserIds.add(userId);
    }
    selectedUserIds.refresh();
  }

  void openClientPicker() {
    clientSearchController.clear();
    pickerSelectedUserIds
      ..clear()
      ..addAll(selectedUserIds);
    pickerSelectionVersion.value = 0;

    void toggleTemp(int userId) {
      if (pickerSelectedUserIds.contains(userId)) {
        pickerSelectedUserIds.remove(userId);
      } else {
        pickerSelectedUserIds.add(userId);
      }
      pickerSelectedUserIds.refresh();
      pickerSelectionVersion.value++;
    }

    Get.bottomSheet<void>(
      FractionallySizedBox(
        heightFactor: 0.75,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: Column(
                children: <Widget>[
                  const Text(
                    'Select Client',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: clientSearchController,
                    decoration: InputDecoration(
                      hintText: 'Search client',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: Obx(() {
                      final _ = pickerSelectionVersion.value;
                      if (messagingController.isLoadingConversations.value &&
                          allUsers.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final users = filteredClients;
                      if (users.isEmpty) {
                        return const Center(child: Text('No client found'));
                      }
                      return ListView.separated(
                        itemCount: users.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final user = users[index];
                          return ListTile(
                            key: ValueKey<int>(user.id),
                            onTap: () => toggleTemp(user.id),
                            title: Text(user.name),
                            subtitle: Text(user.email),
                            trailing: Obx(
                              () {
                                final _ = pickerSelectionVersion.value;
                                final bool selected =
                                    pickerSelectedUserIds.contains(user.id);
                                return Checkbox(
                                  value: selected,
                                  onChanged: (_) => toggleTemp(user.id),
                                );
                              },
                            ),
                          );
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  Obx(
                    () => SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primarybutton),
                        onPressed: () {
                          selectedUserIds
                            ..clear()
                            ..addAll(pickerSelectedUserIds);
                          selectedUserIds.refresh();
                          pickerSelectedUserIds.clear();
                          Get.back<void>();
                        },
                        child: Text('Done (${pickerSelectedUserIds.length})'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Future<void> sendMotivation() async {
    final String text = messageController.text.trim();
    if (selectedUserIds.isEmpty) {
      Get.snackbar('Client required', 'Please select client(s) first.');
      return;
    }
    if (text.isEmpty) {
      Get.snackbar('Message required', 'Please write a motivation message.');
      return;
    }

    isSending.value = true;
    int successCount = 0;
    int failCount = 0;

    for (final id in selectedUserIds) {
      final response = await messagingService.sendMessage(id, text);
      if (response.success) {
        successCount++;
      } else {
        failCount++;
      }
    }

    isSending.value = false;
    await messagingController.fetchConversations();

    if (successCount > 0) {
      final successText = failCount > 0
          ? 'Sent to $successCount client(s), failed: $failCount'
          : 'Motivation sent to $successCount client(s)';
      lastSendSummary.value = successText;
      if (Get.isOverlaysOpen == true) {
        Get.back<void>();
      } else if (Get.key.currentState?.canPop() == true) {
        Get.back<void>();
      }
      Get.snackbar('Success', successText);
      return;
    }

    lastSendSummary.value = 'Could not send motivation';
    Get.snackbar('Failed', 'Could not send motivation');
  }
}
