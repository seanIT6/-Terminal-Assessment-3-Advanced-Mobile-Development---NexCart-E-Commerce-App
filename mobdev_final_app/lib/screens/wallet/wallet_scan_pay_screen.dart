import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/wallet_provider.dart';
import '../../utils/currency_format.dart';
import '../../widgets/settings_scaffold.dart';

class WalletScanPayScreen extends StatefulWidget {
  const WalletScanPayScreen({super.key});

  @override
  State<WalletScanPayScreen> createState() => _WalletScanPayScreenState();
}

class _WalletScanPayScreenState extends State<WalletScanPayScreen> {
  final _merchantCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();

  @override
  void dispose() {
    _merchantCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final amount = double.tryParse(_amountCtrl.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter payment amount')),
      );
      return;
    }
    final wallet = context.read<WalletProvider>();
    final ok = await wallet.payFromWallet(amount);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Insufficient balance. Cash In first.')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Paid ${AppCurrency.format(amount)} to ${_merchantCtrl.text.isEmpty ? 'merchant' : _merchantCtrl.text}',
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SettingsScaffold(
      title: 'Scan & Pay',
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.qr_code_scanner,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 8),
                const Text('Simulated QR scanner'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _merchantCtrl,
            decoration: const InputDecoration(
              labelText: 'Merchant name',
              prefixIcon: Icon(Icons.store),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Amount (₱)',
              prefixIcon: Icon(Icons.payments),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _pay,
            icon: const Icon(Icons.check),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text('Pay now'),
            ),
          ),
        ],
      ),
    );
  }
}
