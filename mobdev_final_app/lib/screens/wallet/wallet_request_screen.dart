import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../providers/wallet_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/settings_scaffold.dart';

class WalletRequestScreen extends StatelessWidget {
  const WalletRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final requestId = context.watch<WalletProvider>().walletRequestId;

    return SettingsScaffold(
      title: 'Request Money',
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Share this QR so others can send money to your NexCart Wallet.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.brandRed.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.brandRed.withValues(alpha: 0.35)),
              ),
              child: QrImageView(
                data: 'nexcart://pay?to=$requestId',
                version: QrVersions.auto,
                size: 220,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: AppTheme.brandRed,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: AppTheme.brandRed,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              requestId,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.brandRed,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
