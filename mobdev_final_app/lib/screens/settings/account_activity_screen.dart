import 'package:flutter/material.dart';

import '../../widgets/settings_scaffold.dart';

class AccountActivityScreen extends StatelessWidget {
  const AccountActivityScreen({super.key});

  static const _activities = [
    ('Signed in', 'Today, 9:12 AM', 'Manila, Philippines'),
    ('Updated delivery address', 'Yesterday, 4:30 PM', 'Manila, Philippines'),
    ('Placed order #1042', 'May 20, 2026', 'Quezon City, Philippines'),
    ('Changed password', 'May 15, 2026', 'Manila, Philippines'),
    ('Linked debit card', 'May 10, 2026', 'Manila, Philippines'),
  ];

  @override
  Widget build(BuildContext context) {
    return SettingsScaffold(
      title: 'Account Activity',
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _activities.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final a = _activities[i];
          return ListTile(
            leading: const CircleAvatar(child: Icon(Icons.history, size: 20)),
            title: Text(a.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${a.$2}\n${a.$3}'),
            isThreeLine: true,
          );
        },
      ),
    );
  }
}
