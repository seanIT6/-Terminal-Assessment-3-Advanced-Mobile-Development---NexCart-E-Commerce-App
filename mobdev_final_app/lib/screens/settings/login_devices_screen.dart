import 'package:flutter/material.dart';

import '../../models/login_device.dart';
import '../../widgets/settings_scaffold.dart';

class LoginDevicesScreen extends StatelessWidget {
  const LoginDevicesScreen({super.key});

  static const _devices = [
    LoginDevice(
      deviceName: 'This phone (Android)',
      lastActivity: 'Active now',
      location: 'Manila, Philippines',
      isCurrent: true,
    ),
    LoginDevice(
      deviceName: 'Chrome on Windows',
      lastActivity: 'May 22, 2026 · 8:45 PM',
      location: 'Quezon City, Philippines',
      isCurrent: false,
    ),
    LoginDevice(
      deviceName: 'Safari on iPhone',
      lastActivity: 'May 18, 2026 · 2:10 PM',
      location: 'Cebu City, Philippines',
      isCurrent: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SettingsScaffold(
      title: 'Manage Login Devices',
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _devices.length,
        itemBuilder: (context, i) {
          final d = _devices[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Icon(
                d.isCurrent ? Icons.smartphone : Icons.devices,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      d.deviceName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (d.isCurrent)
                    Chip(
                      label: const Text('Current'),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text('Last activity: ${d.lastActivity}'),
                  Text('Location: ${d.location}'),
                ],
              ),
              isThreeLine: true,
              trailing: d.isCurrent
                  ? null
                  : TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Removed ${d.deviceName} (demo)')),
                        );
                      },
                      child: const Text('Remove'),
                    ),
            ),
          );
        },
      ),
    );
  }
}
