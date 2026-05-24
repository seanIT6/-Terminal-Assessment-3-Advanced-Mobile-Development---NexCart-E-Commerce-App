import 'package:flutter/material.dart';

import '../services/preferences_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs) {
    _dark = _prefs.useDarkMode;
  }

  final PreferencesService _prefs;
  late bool _dark;

  ThemeMode get themeMode => _dark ? ThemeMode.dark : ThemeMode.light;

  bool get useDarkMode => _dark;

  Future<void> setDarkMode(bool value) async {
    _dark = value;
    await _prefs.setUseDarkMode(value);
    notifyListeners();
  }
}
