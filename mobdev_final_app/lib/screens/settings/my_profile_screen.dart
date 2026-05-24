import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/user_profile.dart';
import '../../providers/user_profile_provider.dart';
import '../../widgets/settings_scaffold.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _bio;
  late final TextEditingController _gender;
  late final TextEditingController _birthday;
  late final TextEditingController _phone;
  late final TextEditingController _email;

  @override
  void initState() {
    super.initState();
    final p = context.read<UserProfileProvider>().profile;
    _name = TextEditingController(text: p.name);
    _bio = TextEditingController(text: p.bio);
    _gender = TextEditingController(text: p.gender);
    _birthday = TextEditingController(text: p.birthday);
    _phone = TextEditingController(text: p.phone);
    _email = TextEditingController(text: p.email);
  }

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    _gender.dispose();
    _birthday.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await context.read<UserProfileProvider>().updateProfile(
          UserProfile(
            name: _name.text.trim(),
            bio: _bio.text.trim(),
            gender: _gender.text.trim(),
            birthday: _birthday.text.trim(),
            phone: _phone.text.trim(),
            email: _email.text.trim(),
            username: context.read<UserProfileProvider>().profile.username,
          ),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SettingsScaffold(
      title: 'My Profile',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _field('Name', _name),
          _field('Bio', _bio, maxLines: 3),
          _field('Gender', _gender),
          _field('Birthday', _birthday, hint: 'e.g. Jan 15, 2000'),
          _field('Phone Number', _phone, keyboard: TextInputType.phone),
          _field('Email', _email, keyboard: TextInputType.emailAddress),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: const Text('Save profile')),
        ],
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController ctrl, {
    int maxLines = 1,
    String? hint,
    TextInputType? keyboard,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        maxLines: maxLines,
        keyboardType: keyboard,
        decoration: InputDecoration(labelText: label, hintText: hint),
      ),
    );
  }
}
