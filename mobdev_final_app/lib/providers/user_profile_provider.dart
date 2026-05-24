import 'package:flutter/foundation.dart';

import '../models/linked_card.dart';
import '../models/saved_address.dart';
import '../models/user_profile.dart';
import '../services/preferences_service.dart';

class UserProfileProvider extends ChangeNotifier {
  UserProfileProvider(this._prefs) {
    _profile = _prefs.userProfile;
    _social = Map<String, bool>.from(_prefs.socialLinks);
    _addresses = List.from(_prefs.savedAddresses);
    _cards = List.from(_prefs.linkedCards);
  }

  final PreferencesService _prefs;

  late UserProfile _profile;
  Map<String, bool> _social = {};
  List<SavedAddress> _addresses = [];
  List<LinkedCard> _cards = [];

  UserProfile get profile => _profile;
  Map<String, bool> get socialLinks => Map.unmodifiable(_social);
  List<SavedAddress> get addresses => List.unmodifiable(_addresses);
  List<LinkedCard> get linkedCards => List.unmodifiable(_cards);

  void syncEmailFromAuth(String? email) {
    if (email == null || email.isEmpty) return;
    if (_profile.email == email) return;
    _profile = _profile.copyWith(email: email);
    _persistProfile();
  }

  void initFromAuth({required String displayName, String? email}) {
    var p = _profile;
    if (p.name.isEmpty) p = p.copyWith(name: displayName);
    if (email != null && p.email.isEmpty) p = p.copyWith(email: email);
    if (p.username.isEmpty && email != null) {
      final local = email.split('@').first;
      p = p.copyWith(username: local);
    }
    if (p != _profile) {
      _profile = p;
      _persistProfile();
    }
  }

  Future<void> updateProfile(UserProfile profile) async {
    _profile = profile;
    await _persistProfile();
  }

  Future<void> updateField({
    String? name,
    String? bio,
    String? gender,
    String? birthday,
    String? phone,
    String? email,
    String? username,
  }) async {
    _profile = _profile.copyWith(
      name: name,
      bio: bio,
      gender: gender,
      birthday: birthday,
      phone: phone,
      email: email,
      username: username,
    );
    await _persistProfile();
  }

  Future<void> setSocialLink(String platform, bool linked) async {
    _social[platform] = linked;
    await _prefs.setSocialLink(platform, linked);
    notifyListeners();
  }

  Future<void> addAddress(SavedAddress address) async {
    var list = [..._addresses];
    if (address.isDefault) {
      list = list.map((a) => a.copyWith(isDefault: false)).toList();
    }
    list.add(address);
    _addresses = list;
    await _prefs.setSavedAddresses(_addresses);
    notifyListeners();
  }

  Future<void> removeAddress(String id) async {
    _addresses = _addresses.where((a) => a.id != id).toList();
    await _prefs.setSavedAddresses(_addresses);
    notifyListeners();
  }

  Future<void> setDefaultAddress(String id) async {
    _addresses = _addresses
        .map((a) => a.copyWith(isDefault: a.id == id))
        .toList();
    await _prefs.setSavedAddresses(_addresses);
    notifyListeners();
  }

  Future<void> addLinkedCard(LinkedCard card) async {
    _cards = [..._cards, card];
    await _prefs.setLinkedCards(_cards);
    notifyListeners();
  }

  Future<void> removeLinkedCard(String id) async {
    _cards = _cards.where((c) => c.id != id).toList();
    await _prefs.setLinkedCards(_cards);
    notifyListeners();
  }

  Future<void> _persistProfile() async {
    await _prefs.setUserProfile(_profile);
    notifyListeners();
  }
}
