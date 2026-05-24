import 'package:flutter/material.dart';

import '../constants/wallet_assets.dart';
import '../screens/wallet/nexcart_coins_screen.dart';
import '../screens/wallet/nexcart_paylater_screen.dart';
import '../screens/wallet/nexcart_wallet_screen.dart';
import 'brand_logo.dart';

class MyWalletSection extends StatelessWidget {
  const MyWalletSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Wallet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          _WalletTile(
            asset: WalletAssets.nexcartWallet,
            title: 'NexCart Wallet',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NexcartWalletScreen()),
            ),
          ),
          _WalletTile(
            asset: WalletAssets.nexcartCoins,
            title: 'NexCart Coins',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NexcartCoinsScreen()),
            ),
          ),
          _WalletTile(
            asset: WalletAssets.nexcartPaylater,
            title: 'NexCart PayLater',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NexcartPaylaterScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletTile extends StatelessWidget {
  const _WalletTile({
    required this.asset,
    required this.title,
    required this.onTap,
  });

  final String asset;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      child: ListTile(
        leading: BrandLogo(assetPath: asset, size: 48),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
