import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/wallet_assets.dart';
import '../../providers/wallet_provider.dart';
import '../../utils/currency_format.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/settings_scaffold.dart';
import 'wallet_cash_in_screen.dart';
import 'wallet_request_screen.dart';
import 'wallet_scan_pay_screen.dart';
import 'wallet_send_money_screen.dart';

class NexcartWalletScreen extends StatelessWidget {
  const NexcartWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();

    return SettingsScaffold(
      title: 'NexCart Wallet',
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(child: BrandLogo(assetPath: WalletAssets.nexcartWallet, size: 72)),
          const SizedBox(height: 16),
          Card(
            color: SettingsScaffold.cardBackground(context),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('Available balance', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    AppCurrency.format(wallet.walletBalance),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Services', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          _ServiceTile(
            icon: Icons.add_card,
            title: 'Cash In',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WalletCashInScreen()),
            ),
          ),
          _ServiceTile(
            icon: Icons.qr_code_scanner,
            title: 'Scan & Pay',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WalletScanPayScreen()),
            ),
          ),
          _ServiceTile(
            icon: Icons.send,
            title: 'Send Money',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WalletSendMoneyScreen()),
            ),
          ),
          _ServiceTile(
            icon: Icons.qr_code_2,
            title: 'Request',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WalletRequestScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: SettingsScaffold.cardBackground(context),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
