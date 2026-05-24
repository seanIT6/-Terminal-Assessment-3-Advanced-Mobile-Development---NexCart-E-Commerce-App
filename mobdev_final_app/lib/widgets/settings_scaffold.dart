import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Soft red-tinted scaffold for settings flows (avoids harsh black backgrounds).
class SettingsScaffold extends StatelessWidget {
  const SettingsScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;

  static Color pageBackground(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const Color(0xFF2A1212) : const Color(0xFFFFEBEE);
  }

  static Color cardBackground(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const Color(0xFF3D1818) : const Color(0xFFFFF5F5);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground(context),
      appBar: AppBar(
        backgroundColor: pageBackground(context),
        foregroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFFFFCDD2)
            : AppTheme.brandRedDark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFFFFCDD2)
                : AppTheme.brandRedDark,
          ),
        ),
        actions: actions,
      ),
      body: body,
    );
  }
}
