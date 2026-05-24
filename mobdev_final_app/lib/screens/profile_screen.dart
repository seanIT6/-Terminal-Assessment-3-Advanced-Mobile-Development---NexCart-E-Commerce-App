import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/profile_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = context.watch<ProfileProvider>();
    final file = profile.imageFile;

    return ListView(
      padding: EdgeInsets.all(
        (MediaQuery.sizeOf(context).width * 0.06).clamp(16.0, 32.0),
      ),
      children: [
        Center(
          child: CircleAvatar(
            radius: 64,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            backgroundImage: file != null ? FileImage(file) : null,
            child: file == null
                ? Icon(
                    Icons.person,
                    size: 64,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  )
                : null,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          auth.displayName,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        if (auth.userEmail != null) ...[
          const SizedBox(height: 4),
          Text(
            auth.userEmail!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
        const SizedBox(height: 28),
        Text(
          'Profile photo (device)',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Uses image_picker to read from gallery or camera. Path is stored '
          'locally with SharedPreferences.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        FilledButton.tonalIcon(
          onPressed: () async {
            final err = await context.read<ProfileProvider>().pickFromGallery();
            if (!context.mounted) return;
            if (err != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(err)),
              );
            }
          },
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Choose from gallery'),
        ),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          onPressed: () async {
            final err = await context.read<ProfileProvider>().pickFromCamera();
            if (!context.mounted) return;
            if (err != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(err)),
              );
            }
          },
          icon: const Icon(Icons.photo_camera_outlined),
          label: const Text('Take a photo'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: profile.imagePath == null
              ? null
              : () => context.read<ProfileProvider>().clearPhoto(),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Remove photo'),
        ),
      ],
    );
  }
}
