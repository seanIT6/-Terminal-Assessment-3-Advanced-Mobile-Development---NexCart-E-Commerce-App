import 'pending_checkout.dart';

enum ChatMessageKind { text, orderPending, orderConfirmed }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.fromStore,
    required this.createdAt,
    this.text,
    this.imageUrl,
    this.kind = ChatMessageKind.text,
    this.pendingCheckout,
    this.orderId,
  });

  final String id;
  final bool fromStore;
  final DateTime createdAt;
  final String? text;
  final String? imageUrl;
  final ChatMessageKind kind;
  final PendingCheckout? pendingCheckout;
  final int? orderId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fromStore': fromStore,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'text': text,
        'imageUrl': imageUrl,
        'kind': kind.name,
        'orderId': orderId,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      fromStore: json['fromStore'] as bool? ?? false,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        json['createdAt'] as int? ?? 0,
      ),
      text: json['text'] as String?,
      imageUrl: json['imageUrl'] as String?,
      kind: ChatMessageKind.values.firstWhere(
        (e) => e.name == json['kind'],
        orElse: () => ChatMessageKind.text,
      ),
      orderId: json['orderId'] as int?,
    );
  }
}

class StoreChatThread {
  const StoreChatThread({
    required this.id,
    required this.storeName,
    required this.messages,
    this.pendingCheckoutId,
  });

  final String id;
  final String storeName;
  final List<ChatMessage> messages;
  final String? pendingCheckoutId;

  bool get hasPendingOrder => pendingCheckoutId != null;

  StoreChatThread copyWith({
    List<ChatMessage>? messages,
    String? pendingCheckoutId,
    bool clearPending = false,
  }) {
    return StoreChatThread(
      id: id,
      storeName: storeName,
      messages: messages ?? this.messages,
      pendingCheckoutId:
          clearPending ? null : (pendingCheckoutId ?? this.pendingCheckoutId),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'storeName': storeName,
        'messages': messages.map((m) => m.toJson()).toList(),
        'pendingCheckoutId': pendingCheckoutId,
      };

  factory StoreChatThread.fromJson(Map<String, dynamic> json) {
    final msgs = (json['messages'] as List<dynamic>? ?? [])
        .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
        .toList();
    return StoreChatThread(
      id: json['id'] as String,
      storeName: json['storeName'] as String? ?? 'Store',
      messages: msgs,
      pendingCheckoutId: json['pendingCheckoutId'] as String?,
    );
  }
}
