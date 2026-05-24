import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/wallet_provider.dart';
import '../../utils/currency_format.dart';
import '../../widgets/settings_scaffold.dart';

class WalletCashInScreen extends StatefulWidget {
  const WalletCashInScreen({super.key});

  @override
  State<WalletCashInScreen> createState() => _WalletCashInScreenState();
}

class _WalletCashInScreenState extends State<WalletCashInScreen> {
  final _amountCtrl = TextEditingController();

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _topUp() async {
    final amount = double.tryParse(_amountCtrl.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount')),
      );
      return;
    }
    await context.read<WalletProvider>().cashIn(amount);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added ${AppCurrency.format(amount)} to your wallet')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SettingsScaffold(
      title: 'Cash In',
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Recharge your NexCart Wallet using your linked bank or e-wallet (demo).',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Amount (₱)',
                prefixIcon: Icon(Icons.payments),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [100, 500, 1000, 5000].map((v) {
                return ActionChip(
                  label: Text('₱$v'),
                  onPressed: () => _amountCtrl.text = v.toString(),
                );
              }).toList(),
            ),
            const Spacer(),
            FilledButton(
              onPressed: _topUp,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Confirm Cash In'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
