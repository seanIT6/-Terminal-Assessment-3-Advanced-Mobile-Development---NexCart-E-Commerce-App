import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/saved_address.dart';
import '../../providers/user_profile_provider.dart';
import '../../widgets/settings_scaffold.dart';

class MyAddressesScreen extends StatelessWidget {
  const MyAddressesScreen({super.key});

  Future<void> _addAddress(BuildContext context) async {
    final labelCtrl = TextEditingController();
    final addrCtrl = TextEditingController();
    var isDefault = context.read<UserProfileProvider>().addresses.isEmpty;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Add address'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: labelCtrl,
                decoration: const InputDecoration(labelText: 'Label (Home, Office)'),
              ),
              TextField(
                controller: addrCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Full address'),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Set as default'),
                value: isDefault,
                onChanged: (v) => setLocal(() => isDefault = v ?? false),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
          ],
        ),
      ),
    );

    if (ok != true || !context.mounted) return;
    if (addrCtrl.text.trim().isEmpty) return;

    await context.read<UserProfileProvider>().addAddress(
          SavedAddress(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            label: labelCtrl.text.trim().isEmpty ? 'Address' : labelCtrl.text.trim(),
            fullAddress: addrCtrl.text.trim(),
            isDefault: isDefault,
          ),
        );
    labelCtrl.dispose();
    addrCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final addresses = context.watch<UserProfileProvider>().addresses;

    return SettingsScaffold(
      title: 'My Addresses',
      body: Stack(
        children: [
          _AddressesBody(addresses: addresses),
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton.extended(
              onPressed: () => _addAddress(context),
              icon: const Icon(Icons.add),
              label: const Text('Add address'),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressesBody extends StatelessWidget {
  const _AddressesBody({required this.addresses});

  final List<SavedAddress> addresses;

  @override
  Widget build(BuildContext context) {
    if (addresses.isEmpty) {
      return const Center(child: Text('No saved addresses yet.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      itemCount: addresses.length,
      itemBuilder: (context, i) {
        final a = addresses[i];
        return Card(
          color: SettingsScaffold.cardBackground(context),
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: Icon(
              a.isDefault ? Icons.home : Icons.location_on_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: Row(
              children: [
                Text(a.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                if (a.isDefault) ...[
                  const SizedBox(width: 8),
                  const Chip(label: Text('Default'), visualDensity: VisualDensity.compact),
                ],
              ],
            ),
            subtitle: Text(a.fullAddress),
            trailing: PopupMenuButton<String>(
              onSelected: (v) async {
                final provider = context.read<UserProfileProvider>();
                if (v == 'default') {
                  await provider.setDefaultAddress(a.id);
                } else if (v == 'delete') {
                  await provider.removeAddress(a.id);
                }
              },
              itemBuilder: (_) => [
                if (!a.isDefault)
                  const PopupMenuItem(value: 'default', child: Text('Set as default')),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ),
        );
      },
    );
  }
}

