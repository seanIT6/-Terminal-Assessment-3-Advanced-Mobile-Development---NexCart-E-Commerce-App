import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../services/preferences_service.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider(this._prefs) {
    _path = _prefs.profileImagePath;
  }

  final PreferencesService _prefs;
  final ImagePicker _picker = ImagePicker();
  String? _path;

  String? get imagePath => _path;

  File? get imageFile {
    final p = _path;
    if (p == null) return null;
    final f = File(p);
    return f.existsSync() ? f : null;
  }

  Future<String?> pickFromGallery() async {
    try {
      final x = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (x == null) return null;
      _path = x.path;
      await _prefs.setProfileImagePath(_path);
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> pickFromCamera() async {
    try {
      final x = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (x == null) return null;
      _path = x.path;
      await _prefs.setProfileImagePath(_path);
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> clearPhoto() async {
    _path = null;
    await _prefs.setProfileImagePath(null);
    notifyListeners();
  }
}
