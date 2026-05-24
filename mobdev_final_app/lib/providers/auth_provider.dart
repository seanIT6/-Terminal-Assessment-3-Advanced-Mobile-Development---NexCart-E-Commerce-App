import 'package:flutter/foundation.dart';

import '../services/preferences_service.dart';
import '../utils/validators.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._prefs) {
    _loggedIn = _prefs.isLoggedIn;
    _email = _prefs.userEmail;
  }

  final PreferencesService _prefs;
  bool _loggedIn = false;
  String? _email;

  bool get isLoggedIn => _loggedIn;
  String? get userEmail => _email;

  String get displayName {
    final e = _email;
    if (e == null || e.isEmpty) return 'Student';
    final local = e.split('@').first;
    if (local.isEmpty) return 'Student';
    return local[0].toUpperCase() + local.substring(1);
  }

  Future<String?> login({required String email, required String password}) async {
    final e = Validators.email(email);
    if (e != null) return e;
    final p = Validators.password(password);
    if (p != null) return p;

    await _prefs.setUserEmail(email.trim());
    await _prefs.setLoggedIn(true);
    _email = email.trim();
    _loggedIn = true;
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    await _prefs.clearSession();
    _loggedIn = false;
    _email = null;
    notifyListeners();
  }
}
