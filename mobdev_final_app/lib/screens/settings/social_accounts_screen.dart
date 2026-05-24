import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/user_profile_provider.dart';
import '../../widgets/settings_scaffold.dart';

class SocialAccountsScreen extends StatelessWidget {
  const SocialAccountsScreen({super.key});

  static const _platforms = [
    ('facebook', 'Facebook', 'assets/social/facebook.jpg'),
    ('google', 'Google', 'assets/social/google.jpg'),
    ('tiktok', 'TikTok', 'assets/social/tiktok.jpg'),
    ('instagram', 'Instagram', 'assets/social/instagram.jpg'),
    ('youtube', 'YouTube', 'assets/social/youtube.jpg'),
    ('x', 'X', 'assets/social/x.jpg'),
  ];

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<UserProfileProvider>();

    return SettingsScaffold(
      title: 'Social Media Accounts',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: _platforms.map((p) {
          final linked = profile.socialLinks[p.$1] ?? false;
          return Card(
            color: SettingsScaffold.cardBackground(context),
            margin: const EdgeInsets.only(bottom: 10),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
              ),
            ),
            child: SwitchListTile(
              secondary: _SocialLogo(assetPath: p.$3),
              title: Text(
                p.$2,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(linked ? 'Linked' : 'Not linked'),
              value: linked,
              onChanged: (v) => profile.setSocialLink(p.$1, v),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SocialLogo extends StatelessWidget {
  const _SocialLogo({required this.assetPath});

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.asset(
        assetPath,
        width: 40,
        height: 40,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 40,
            height: 40,
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Icon(Icons.link, color: Theme.of(context).colorScheme.primary),
          );
        },
      ),
    );
  }
}
