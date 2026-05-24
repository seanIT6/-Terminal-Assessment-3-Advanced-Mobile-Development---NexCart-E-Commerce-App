import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/chat_models.dart';
import '../models/order_record.dart';
import '../models/pending_checkout.dart';
import '../providers/cart_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/wallet_provider.dart';
import '../utils/currency_format.dart';
import '../widgets/order_celebration_dialog.dart';
import 'main_shell.dart';

class StoreChatDetailScreen extends StatefulWidget {
  const StoreChatDetailScreen({
    super.key,
    required this.threadId,
    this.pendingMessageId,
  });

  final String threadId;
  final String? pendingMessageId;

  @override
  State<StoreChatDetailScreen> createState() => _StoreChatDetailScreenState();
}

class _StoreChatDetailScreenState extends State<StoreChatDetailScreen> {
  final _ctrl = TextEditingController();
  bool _finalizing = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _finalizeOrder(
    PendingCheckout checkout,
    String messageId,
  ) async {
    setState(() => _finalizing = true);

    final cart = context.read<CartProvider>();
    final orders = context.read<OrdersProvider>();
    final wallet = context.read<WalletProvider>();
    final chat = context.read<ChatProvider>();

    final result = await orders.placeOrder(
      lines: checkout.lines,
      subtotal: checkout.merchandiseBase,
      discount: checkout.breakdown.shippingDiscountSubtotal +
          checkout.breakdown.voucherDiscount +
          checkout.coinsUsed,
      total: checkout.totalAfterCoins,
      paymentMethod: checkout.paymentMethodLabel,
      address: checkout.address,
      shippingMethod: checkout.shippingMethod,
      productProtection: checkout.productProtection,
      messageSeller: checkout.messageSeller,
      eReceipt: checkout.eReceipt,
      installmentMonths: checkout.installmentMonths,
    );

    if (!mounted) {
      setState(() => _finalizing = false);
      return;
    }

    if (result.error != null) {
      setState(() => _finalizing = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.error!)));
      return;
    }

    final orderId = result.orderId;

    int? payLaterMonths;
    final inst = checkout.installmentMonths;
    if (inst != null) {
      payLaterMonths = int.tryParse(inst);
    }

    await wallet.applyPayment(
      paymentMethod: checkout.paymentMethodLabel,
      total: checkout.breakdown.totalPayment,
      coinsUsed: checkout.coinsUsed,
      orderId: orderId,
      payLaterMonths: payLaterMonths,
    );

    cart.removeSelectedFromCart();

    if (orderId != null) {
      await chat.finalizeOrder(
        threadId: widget.threadId,
        pendingMessageId: messageId,
        orderId: orderId,
      );
    }

    if (!mounted) return;
    setState(() => _finalizing = false);

    final statusHint = result.status == OrderRecord.statusToPay
        ? 'Your order is in To Pay. Open Me → My Purchases to track it.'
        : 'Your order is in To Ship. Open Me → My Purchases to track it.';
    await OrderCelebrationDialog.show(context, statusHint: statusHint);
  }

  void _sendText() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    context.read<ChatProvider>().addUserText(widget.threadId, text);
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();
    final thread = chat.threadById(widget.threadId);

    if (thread == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Store Chat')),
        body: const Center(child: Text('Chat not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(thread.storeName),
            const Text(
              'Confirm & finalize your order',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined),
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const MainShell(initialIndex: 2),
                ),
                (route) => route.isFirst,
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: thread.messages.length,
              itemBuilder: (context, i) {
                final m = thread.messages[i];
                return _MessageBubble(
                  message: m,
                  checkout: m.kind == ChatMessageKind.orderPending
                      ? chat.pendingForMessage(m.id)
                      : null,
                  onFinalize: m.id == thread.pendingCheckoutId &&
                          chat.pendingForMessage(m.id) != null
                      ? () => _finalizeOrder(
                            chat.pendingForMessage(m.id)!,
                            m.id,
                          )
                      : null,
                  finalizing: _finalizing,
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration: const InputDecoration(
                        hintText: 'Message the store...',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _sendText(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _sendText,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.checkout,
    this.onFinalize,
    required this.finalizing,
  });

  final ChatMessage message;
  final PendingCheckout? checkout;
  final VoidCallback? onFinalize;
  final bool finalizing;

  @override
  Widget build(BuildContext context) {
    if (message.kind == ChatMessageKind.orderPending && checkout != null) {
      return _OrderConfirmationCard(
        message: message,
        checkout: checkout!,
        onFinalize: onFinalize,
        finalizing: finalizing,
      );
    }

    return Align(
      alignment:
          message.fromStore ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.8,
        ),
        decoration: BoxDecoration(
          color: message.fromStore
              ? Theme.of(context).colorScheme.surfaceContainerHighest
              : Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(message.text ?? ''),
      ),
    );
  }
}

class _OrderConfirmationCard extends StatelessWidget {
  const _OrderConfirmationCard({
    required this.message,
    required this.checkout,
    this.onFinalize,
    required this.finalizing,
  });

  final ChatMessage message;
  final PendingCheckout checkout;
  final VoidCallback? onFinalize;
  final bool finalizing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        color: scheme.primaryContainer.withValues(alpha: 0.35),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.notifications_active, color: scheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Order confirmation',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(message.text ?? ''),
              const SizedBox(height: 12),
              ...checkout.lines.map((line) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 56,
                          height: 56,
                          color: scheme.surfaceContainerHighest,
                          padding: const EdgeInsets.all(4),
                          child: Image.network(
                            line.product.image,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.image_not_supported, size: 24),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              line.product.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text('Qty: ${line.quantity}'),
                            Text(
                              AppCurrency.format(line.lineTotal),
                              style: TextStyle(
                                color: scheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total payment'),
                  Text(
                    AppCurrency.format(checkout.totalAfterCoins),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                  ),
                ],
              ),
              if (checkout.coinsUsed > 0) ...[
                const SizedBox(height: 4),
                Text(
                  'Includes ${checkout.coinsUsed.toStringAsFixed(0)} NexCart Coins applied',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 14),
              if (onFinalize != null)
                FilledButton.icon(
                  onPressed: finalizing ? null : onFinalize,
                  icon: finalizing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      finalizing
                          ? 'Finalizing...'
                          : 'Confirm & Finalize Order',
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
