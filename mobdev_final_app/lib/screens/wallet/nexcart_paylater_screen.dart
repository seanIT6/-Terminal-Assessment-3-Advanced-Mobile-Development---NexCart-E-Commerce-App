import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../constants/wallet_assets.dart';
import '../../models/paylater_bill.dart';
import '../../providers/wallet_provider.dart';
import '../../utils/currency_format.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/settings_scaffold.dart';

class NexcartPaylaterScreen extends StatelessWidget {
  const NexcartPaylaterScreen({super.key});

  Future<void> _payBill(BuildContext context, PayLaterBill bill) async {
    final err = await context.read<WalletProvider>().payPayLaterBill(bill.id);
    if (!context.mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PayLater bill paid successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();
    final bills = wallet.payLaterBills.where((b) => !b.paid).toList();
    final dateFmt = DateFormat('MMM d, yyyy');

    return SettingsScaffold(
      title: 'NexCart PayLater',
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(child: BrandLogo(assetPath: WalletAssets.nexcartPaylater, size: 72)),
          const SizedBox(height: 24),
          Card(
            color: SettingsScaffold.cardBackground(context),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'Available credit limit',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppCurrency.format(wallet.payLaterAvailable),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total limit', style: Theme.of(context).textTheme.bodyMedium),
                      Text(AppCurrency.format(wallet.payLaterLimit)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Used', style: Theme.of(context).textTheme.bodyMedium),
                      Text(AppCurrency.format(wallet.payLaterUsed)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Pay your credit',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (bills.isEmpty)
            Card(
              color: SettingsScaffold.cardBackground(context),
              child: const Padding(
                padding: EdgeInsets.all(20),
                child: Text('No outstanding PayLater bills.'),
              ),
            )
          else
            ...bills.map((bill) {
              final overdue = bill.isOverdue;
              final penalty = bill.penaltyAmount(rate: WalletProvider.penaltyRate);
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                color: SettingsScaffold.cardBackground(context),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (bill.orderId != null)
                        Text(
                          'Order #${bill.orderId}',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Amount'),
                          Text(AppCurrency.format(bill.amount)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Due date'),
                          Text(
                            dateFmt.format(bill.dueDate),
                            style: TextStyle(
                              color: overdue
                                  ? Theme.of(context).colorScheme.error
                                  : null,
                              fontWeight: overdue ? FontWeight.w700 : null,
                            ),
                          ),
                        ],
                      ),
                      if (overdue) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .errorContainer
                                .withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Overdue — ${(WalletProvider.penaltyRate * 100).toStringAsFixed(0)}% penalty: '
                            '${AppCurrency.format(penalty)}',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total due', style: TextStyle(fontWeight: FontWeight.w700)),
                          Text(
                            AppCurrency.format(bill.totalDue),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => _payBill(context, bill),
                        child: const Text('Pay from NexCart Wallet'),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
