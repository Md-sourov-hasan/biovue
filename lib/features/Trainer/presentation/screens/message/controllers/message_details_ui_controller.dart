import 'dart:async';

import 'package:biovue/features/Trainer/presentation/screens/message/controllers/messaging_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MessageDetailsUiController extends GetxController {
  MessageDetailsUiController({required this.userId});

  final int userId;
  final MessagingController messagingController =
      Get.find<MessagingController>();
  final ScrollController scrollController = ScrollController();
  final TextEditingController inputController = TextEditingController();

  final RxInt unseenDownCount = 0.obs;
  final RxInt remainingDownCount = 0.obs;

  Worker? _messageWorker;
  int _lastSeenCountAtBottom = 0;
  bool _isDisposed = false;
  bool _shouldStickToBottom = true;
  bool _hasPositionedInitialMessages = false;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    _openChatAndPositionToLatest();

    _messageWorker = ever(messagingController.messages, (_) {
      final int messageCount = messagingController.messages.length;
      final bool shouldAutoScroll =
          !_hasPositionedInitialMessages || _shouldStickToBottom;

      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (_isDisposed || isClosed) return;

        if (shouldAutoScroll && messageCount > 0) {
          await _scrollToBottom(animated: _hasPositionedInitialMessages);
          _hasPositionedInitialMessages = true;
          _lastSeenCountAtBottom = messagingController.messages.length;
          unseenDownCount.value = 0;
          remainingDownCount.value = 0;
          _shouldStickToBottom = true;
          return;
        }

        if (_isNearBottom()) {
          _lastSeenCountAtBottom = messagingController.messages.length;
          unseenDownCount.value = 0;
          remainingDownCount.value = 0;
        } else {
          final int delta =
              messagingController.messages.length - _lastSeenCountAtBottom;
          unseenDownCount.value = delta > 0 ? delta : 0;
          remainingDownCount.value = _calculateRemainingMessageCount();
        }
      });
    });
  }

  @override
  void onClose() {
    _isDisposed = true;
    _messageWorker?.dispose();
    messagingController.stopMessagesAutoRefresh();
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    inputController.dispose();
    super.onClose();
  }

  Future<void> sendCurrentMessage() async {
    if (messagingController.isSendingMessage.value) return;
    final String draft = inputController.text;
    final String text = draft.trim();
    if (text.isEmpty) return;

    inputController.clear();
    final success = await messagingController.sendMessage(userId, text);
    if (!_isDisposed && !isClosed && !success) {
      inputController.text = draft;
      inputController.selection =
          TextSelection.collapsed(offset: inputController.text.length);
    }
  }

  Future<void> jumpToBottom() async {
    _shouldStickToBottom = true;
    await _scrollToBottom(animated: true);
    _hasPositionedInitialMessages = true;
    _lastSeenCountAtBottom = messagingController.messages.length;
    unseenDownCount.value = 0;
    remainingDownCount.value = 0;
  }

  String formatBadgeCount(int value) {
    if (value > 99) return '99+';
    if (value < 0) return '0';
    return value.toString();
  }

  String formatMessageDate(String raw) {
    final date = DateTime.tryParse(raw);
    if (date == null) return '';
    final diff = DateTime.now().difference(date.toLocal());
    if (diff.isNegative || diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    if (diff.inDays < 365) return '${(diff.inDays / 30).floor()}mo ago';
    return '${(diff.inDays / 365).floor()}y ago';
  }

  void _onScroll() {
    final bool nearBottom = _isNearBottom();
    _shouldStickToBottom = nearBottom;

    if (nearBottom) {
      _lastSeenCountAtBottom = messagingController.messages.length;
      unseenDownCount.value = 0;
      remainingDownCount.value = 0;
      return;
    }
    remainingDownCount.value = _calculateRemainingMessageCount();
  }

  bool _isNearBottom() {
    if (!scrollController.hasClients) return true;
    final position = scrollController.position;
    return position.maxScrollExtent - position.pixels <= 80;
  }

  Future<void> _openChatAndPositionToLatest() async {
    await messagingController.openChat(userId);
    if (_isDisposed || isClosed || messagingController.messages.isEmpty) {
      return;
    }
    await _scrollToBottom(animated: false);
    _hasPositionedInitialMessages = true;
    _lastSeenCountAtBottom = messagingController.messages.length;
    unseenDownCount.value = 0;
    remainingDownCount.value = 0;
    _shouldStickToBottom = true;
  }

  Future<void> _scrollToBottom({required bool animated}) async {
    await Future<void>.delayed(Duration.zero);
    if (_isDisposed || !scrollController.hasClients) return;

    final double target = scrollController.position.maxScrollExtent;
    if (animated) {
      await scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    } else {
      scrollController.jumpTo(target);
    }

    await Future<void>.delayed(const Duration(milliseconds: 16));
    if (_isDisposed || !scrollController.hasClients) return;

    final double settledTarget = scrollController.position.maxScrollExtent;
    if ((settledTarget - scrollController.position.pixels).abs() <= 1) {
      return;
    }

    scrollController.jumpTo(settledTarget);
  }

  int _calculateRemainingMessageCount() {
    if (!scrollController.hasClients || messagingController.messages.isEmpty) {
      return 0;
    }
    final position = scrollController.position;
    final int total = messagingController.messages.length;
    final int lastVisibleIndex = _estimateLastVisibleMessageIndex(
      pixels: position.pixels,
      viewport: position.viewportDimension,
      maxScroll: position.maxScrollExtent,
      totalItems: total,
    );
    final int remaining = (total - 1) - lastVisibleIndex;
    return remaining.clamp(0, total);
  }

  int _estimateLastVisibleMessageIndex({
    required double pixels,
    required double viewport,
    required double maxScroll,
    required int totalItems,
  }) {
    if (totalItems <= 1) return totalItems - 1;
    final double track = maxScroll + viewport;
    if (track <= 0) return totalItems - 1;
    final double visibleBottom = (pixels + viewport).clamp(0, track);
    final double ratio = visibleBottom / track;
    final int index = (ratio * totalItems).ceil() - 1;
    return index.clamp(0, totalItems - 1);
  }
}
