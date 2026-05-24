import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/settings_scaffold.dart';
import 'settings/account_activity_screen.dart';
import 'settings/bank_cards_screen.dart';
import 'settings/change_password_screen.dart';
import 'settings/login_devices_screen.dart';
import 'settings/my_addresses_screen.dart';
import 'settings/my_profile_screen.dart';
import 'settings/social_accounts_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _editField(
    BuildContext context, {
    required String title,
    required String initial,
    required Future<void> Function(String) onSave,
  }) async {
    final ctrl = TextEditingController(text: initial);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(controller: ctrl),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await onSave(ctrl.text.trim());
    }
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final profile = context.watch<UserProfileProvider>();
    final p = profile.profile;

    return SettingsScaffold(
      title: 'Settings',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Account & Security',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Text(
            'Account',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          _tile(
            context,
            icon: Icons.person_outline,
            title: 'My Profile',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyProfileScreen()),
            ),
          ),
          _tile(
            context,
            icon: Icons.alternate_email,
            title: 'Username',
            onTap: () => _editField(
              context,
              title: 'Username',
              initial: p.username,
              onSave: (v) => profile.updateField(username: v),
            ),
          ),
          _tile(
            context,
            icon: Icons.phone_outlined,
            title: 'Phone number',
            onTap: () => _editField(
              context,
              title: 'Phone number',
              initial: p.phone,
              onSave: (v) => profile.updateField(phone: v),
            ),
          ),
          _tile(
            context,
            icon: Icons.email_outlined,
            title: 'Email',
            onTap: () => _editField(
              context,
              title: 'Email',
              initial: p.email,
              onSave: (v) => profile.updateField(email: v),
            ),
          ),
          _tile(
            context,
            icon: Icons.share_outlined,
            title: 'Social Media Accounts',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SocialAccountsScreen()),
            ),
          ),
          _tile(
            context,
            icon: Icons.lock_outline,
            title: 'Change Password',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Security',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          _tile(
            context,
            icon: Icons.history,
            title: 'Check Account Activity',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AccountActivityScreen()),
            ),
          ),
          _tile(
            context,
            icon: Icons.devices,
            title: 'Manage Login Devices',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LoginDevicesScreen()),
            ),
          ),
          const Divider(height: 32),
          Text('My Addresses', style: Theme.of(context).textTheme.titleMedium),
          _tile(
            context,
            icon: Icons.location_on_outlined,
            title: 'My Addresses',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyAddressesScreen()),
            ),
          ),
          const Divider(height: 32),
          Text('Bank Accounts / Cards', style: Theme.of(context).textTheme.titleMedium),
          _tile(
            context,
            icon: Icons.account_balance_wallet_outlined,
            title: 'Bank Accounts / Cards',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BankCardsScreen()),
            ),
          ),
          const Divider(height: 32),
          Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
          Card(
            color: SettingsScaffold.cardBackground(context),
            child: SwitchListTile(
              title: const Text('Dark mode'),
              value: settings.useDarkMode,
              onChanged: (v) => context.read<SettingsProvider>().setDarkMode(v),
            ),
          ),
          const Divider(height: 32),
          Text('Session', style: Theme.of(context).textTheme.titleMedium),
          Card(
            color: SettingsScaffold.cardBackground(context),
            child: ListTile(
              leading: Icon(Icons.logout, color: Theme.of(context).colorScheme.primary),
              title: const Text('Sign out'),
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text('Sign out?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                      FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sign out')),
                    ],
                  ),
                );
                if (ok == true && context.mounted) {
                  await context.read<AuthProvider>().logout();
                  if (!context.mounted) return;
                  Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      color: SettingsScaffold.cardBackground(context),
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
