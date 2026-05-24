import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/wallet_assets.dart';
import '../../providers/wallet_provider.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/settings_scaffold.dart';

class NexcartCoinsScreen extends StatelessWidget {
  const NexcartCoinsScreen({super.key});

  Future<void> _claim(BuildContext context) async {
    final err = await context.read<WalletProvider>().claimDailyCoins();
    if (!context.mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '+${WalletProvider.dailyCheckInCoins.toStringAsFixed(0)} coins claimed!',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();
    final canClaim = wallet.canClaimDailyCoins;

    return SettingsScaffold(
      title: 'NexCart Coins',
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(child: BrandLogo(assetPath: WalletAssets.nexcartCoins, size: 72)),
          const SizedBox(height: 24),
          Card(
            color: SettingsScaffold.cardBackground(context),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'Available coins',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${wallet.coinsBalance.toStringAsFixed(0)} coins',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '1 coin = ₱1 off at checkout (up to 50% of your order). '
                    'Enable coins on the checkout page before placing your order.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            color: SettingsScaffold.cardBackground(context),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Daily check-in',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    canClaim
                        ? 'Claim ${WalletProvider.dailyCheckInCoins.toStringAsFixed(0)} free coins today.'
                        : 'You already claimed today. Come back tomorrow!',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: canClaim ? () => _claim(context) : null,
                    icon: const Icon(Icons.redeem),
                    label: Text(canClaim ? 'Claim daily coins' : 'Claimed today'),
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
