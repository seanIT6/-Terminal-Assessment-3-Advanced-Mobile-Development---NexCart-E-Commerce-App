import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/wallet_provider.dart';
import '../../utils/currency_format.dart';
import '../../widgets/settings_scaffold.dart';

class WalletSendMoneyScreen extends StatefulWidget {
  const WalletSendMoneyScreen({super.key});

  @override
  State<WalletSendMoneyScreen> createState() => _WalletSendMoneyScreenState();
}

class _WalletSendMoneyScreenState extends State<WalletSendMoneyScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _nameCtrl = TextEditingController();
  final _detailCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    _nameCtrl.dispose();
    _detailCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _send(String method) async {
    final amount = double.tryParse(_amountCtrl.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter amount')),
      );
      return;
    }
    final wallet = context.read<WalletProvider>();
    final ok = await wallet.payFromWallet(amount);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Insufficient balance')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Sent ${AppCurrency.format(amount)} via $method to ${_nameCtrl.text}',
        ),
      ),
    );
    _amountCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return SettingsScaffold(
      title: 'Send Money',
      body: Column(
        children: [
          TabBar(
            controller: _tab,
            isScrollable: true,
            tabs: const [
              Tab(text: 'Contact'),
              Tab(text: 'Bank'),
              Tab(text: 'E-Wallet'),
              Tab(text: 'Send via QR'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _form('Contact', 'Phone or NexCart username'),
                _form('Bank Account', 'Account number'),
                _form('E-Wallet', 'GCash / Maya number'),
                _qrSendTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _form(String method, String detailHint) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          controller: _nameCtrl,
          decoration: InputDecoration(labelText: '$method recipient'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _detailCtrl,
          decoration: InputDecoration(labelText: detailHint),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _amountCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Amount (₱)'),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => _send(method),
          child: const Text('Send now'),
        ),
      ],
    );
  }

  Widget _qrSendTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          height: 160,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.qr_code_scanner,
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Scan recipient\'s QR code to send money instantly.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _amountCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Amount (₱)'),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => _send('QR'),
          child: const Text('Send via QR'),
        ),
      ],
    );
  }
}
