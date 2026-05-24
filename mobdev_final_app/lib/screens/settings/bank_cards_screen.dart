import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/linked_card.dart';
import '../../providers/user_profile_provider.dart';
import '../../widgets/settings_scaffold.dart';

class BankCardsScreen extends StatelessWidget {
  const BankCardsScreen({super.key});

  Future<void> _addCard(BuildContext context, CardLinkType type) async {
    final labelCtrl = TextEditingController();
    final lastFourCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Link ${_typeLabel(type)}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: labelCtrl,
              decoration: const InputDecoration(labelText: 'Bank / card name'),
            ),
            TextField(
              controller: lastFourCtrl,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: const InputDecoration(labelText: 'Last 4 digits'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Link')),
        ],
      ),
    );

    if (ok != true || !context.mounted) return;
    if (lastFourCtrl.text.length != 4) return;

    await context.read<UserProfileProvider>().addLinkedCard(
          LinkedCard(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            type: type,
            label: labelCtrl.text.trim().isEmpty ? _typeLabel(type) : labelCtrl.text.trim(),
            lastFour: lastFourCtrl.text,
          ),
        );
    labelCtrl.dispose();
    lastFourCtrl.dispose();
  }

  static String _typeLabel(CardLinkType type) {
    switch (type) {
      case CardLinkType.debit:
        return 'Debit Card';
      case CardLinkType.credit:
        return 'Credit Card';
      case CardLinkType.bank:
        return 'Bank Account';
    }
  }

  static IconData _typeIcon(CardLinkType type) {
    switch (type) {
      case CardLinkType.debit:
        return Icons.credit_card;
      case CardLinkType.credit:
        return Icons.payment;
      case CardLinkType.bank:
        return Icons.account_balance;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cards = context.watch<UserProfileProvider>().linkedCards;

    return SettingsScaffold(
      title: 'Bank Accounts / Cards',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Link payment method', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: CardLinkType.values.map((t) {
              return ActionChip(
                avatar: Icon(_typeIcon(t), size: 18),
                label: Text(_typeLabel(t)),
                onPressed: () => _addCard(context, t),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text('Saved methods', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          if (cards.isEmpty)
            const Text('No linked cards or bank accounts yet.')
          else
            ...cards.map((c) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Icon(_typeIcon(c.type)),
                  title: Text(c.label),
                  subtitle: Text('${_typeLabel(c.type)} · **** ${c.lastFour}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () =>
                        context.read<UserProfileProvider>().removeLinkedCard(c.id),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
