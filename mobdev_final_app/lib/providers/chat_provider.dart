import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/product_detail_data.dart';
import '../models/chat_models.dart';
import '../models/pending_checkout.dart';
import '../models/product.dart';
import '../services/preferences_service.dart';

class ChatProvider extends ChangeNotifier {
  ChatProvider(this._prefs) {
    _loadThreads();
  }

  final PreferencesService _prefs;
  final Map<String, StoreChatThread> _threads = {};
  final Map<String, PendingCheckout> _pendingByMessageId = {};

  List<StoreChatThread> get threads {
    final list = _threads.values.toList()
      ..sort((a, b) {
        final at = a.messages.isEmpty ? 0 : a.messages.last.createdAt.millisecondsSinceEpoch;
        final bt = b.messages.isEmpty ? 0 : b.messages.last.createdAt.millisecondsSinceEpoch;
        return bt.compareTo(at);
      });
    return list;
  }

  StoreChatThread? threadById(String id) => _threads[id];

  PendingCheckout? pendingForMessage(String messageId) =>
      _pendingByMessageId[messageId];

  void _loadThreads() {
    try {
      final list = jsonDecode(_prefs.chatThreadsJson) as List<dynamic>;
      for (final raw in list) {
        final t = StoreChatThread.fromJson(raw as Map<String, dynamic>);
        _threads[t.id] = t;
      }
    } catch (_) {
      _threads.clear();
    }
  }

  Future<void> _persistThreads() async {
    final list = _threads.values.map((t) => t.toJson()).toList();
    await _prefs.setChatThreadsJson(jsonEncode(list));
  }

  String _threadIdForStore(String storeName) {
    return storeName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
  }

  /// Sends order confirmation request to store chat.
  Future<({String threadId, String messageId})> sendOrderConfirmation(
    PendingCheckout checkout,
  ) async {
    final storeName = checkout.storeName;
    final threadId = _threadIdForStore(storeName);
    final messageId = 'msg_${DateTime.now().millisecondsSinceEpoch}';

    _pendingByMessageId[messageId] = checkout;

    final storeMsg = ChatMessage(
      id: messageId,
      fromStore: true,
      createdAt: DateTime.now(),
      kind: ChatMessageKind.orderPending,
      text:
          'Please review your order below. Confirm and finalize when everything looks correct.',
      pendingCheckout: checkout,
    );

    final existing = _threads[threadId];
    if (existing != null) {
      _threads[threadId] = existing.copyWith(
        messages: [...existing.messages, storeMsg],
        pendingCheckoutId: messageId,
      );
    } else {
      _threads[threadId] = StoreChatThread(
        id: threadId,
        storeName: storeName,
        messages: [
          ChatMessage(
            id: 'welcome_$threadId',
            fromStore: true,
            createdAt: DateTime.now().subtract(const Duration(minutes: 1)),
            text: 'Welcome to $storeName! We are happy to assist you.',
          ),
          storeMsg,
        ],
        pendingCheckoutId: messageId,
      );
    }

    await _persistThreads();
    notifyListeners();
    return (threadId: threadId, messageId: messageId);
  }

  Future<void> addUserText(String threadId, String text) async {
    final thread = _threads[threadId];
    if (thread == null) return;

    final msg = ChatMessage(
      id: 'u_${DateTime.now().millisecondsSinceEpoch}',
      fromStore: false,
      createdAt: DateTime.now(),
      text: text,
    );

    _threads[threadId] = thread.copyWith(
      messages: [...thread.messages, msg],
    );
    await _persistThreads();
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 800), () async {
      final t = _threads[threadId];
      if (t == null) return;
      final reply = ChatMessage(
        id: 's_${DateTime.now().millisecondsSinceEpoch}',
        fromStore: true,
        createdAt: DateTime.now(),
        text:
            'Thank you for your message! Our team will get back to you shortly.',
      );
      _threads[threadId] = t.copyWith(messages: [...t.messages, reply]);
      await _persistThreads();
      notifyListeners();
    });
  }

  Future<void> finalizeOrder({
    required String threadId,
    required String pendingMessageId,
    required int orderId,
  }) async {
    final thread = _threads[threadId];
    if (thread == null) return;

    _pendingByMessageId.remove(pendingMessageId);
    final storeName = thread.storeName;

    final userMsg = ChatMessage(
      id: 'fin_u_${DateTime.now().millisecondsSinceEpoch}',
      fromStore: false,
      createdAt: DateTime.now(),
      text: 'I confirm and finalize this order. ✅',
      kind: ChatMessageKind.orderConfirmed,
    );

    final storeReply = ChatMessage(
      id: 'fin_s_${DateTime.now().millisecondsSinceEpoch}',
      fromStore: true,
      createdAt: DateTime.now().add(const Duration(milliseconds: 400)),
      kind: ChatMessageKind.orderConfirmed,
      text:
          '🎉 Thank you so much for ordering from $storeName! '
          'Your order #$orderId is confirmed and your products are on their way. '
          'We appreciate your trust in NexCart!',
      orderId: orderId,
    );

    _threads[threadId] = thread.copyWith(
      messages: [...thread.messages, userMsg, storeReply],
      clearPending: true,
    );

    await _persistThreads();
    notifyListeners();
  }

  static String storeNameForProduct(Product product) {
    return ProductDetailData.shopFor(product).name;
  }
}
