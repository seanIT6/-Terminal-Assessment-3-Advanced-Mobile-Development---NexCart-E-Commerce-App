import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/linked_card.dart';
import '../models/saved_address.dart';
import '../models/user_profile.dart';

class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static Future<PreferencesService> create() async {
    final p = await SharedPreferences.getInstance();
    return PreferencesService(p);
  }

  static const _kLoggedIn = 'is_logged_in';
  static const _kEmail = 'user_email';
  static const _kDarkMode = 'dark_mode';
  static const _kProfileImage = 'profile_image_path';
  static const _kDeliveryAddress = 'delivery_address';
  static const _kUserProfile = 'user_profile_json';
  static const _kSocialLinks = 'social_links_json';
  static const _kAddresses = 'saved_addresses_json';
  static const _kLinkedCards = 'linked_cards_json';
  static const _kWalletBalance = 'wallet_balance';
  static const _kCoinsBalance = 'coins_balance';
  static const _kPayLaterLimit = 'paylater_limit';
  static const _kPayLaterUsed = 'paylater_used';
  static const _kChatThreads = 'chat_threads_json';
  static const _kLastCoinCheckIn = 'last_coin_check_in';
  static const _kPayLaterBills = 'paylater_bills_json';
  static const _kWalletRequestId = 'wallet_request_id';

  bool get isLoggedIn => _prefs.getBool(_kLoggedIn) ?? false;

  Future<void> setLoggedIn(bool value) => _prefs.setBool(_kLoggedIn, value);

  String? get userEmail => _prefs.getString(_kEmail);

  Future<void> setUserEmail(String? value) async {
    if (value == null) {
      await _prefs.remove(_kEmail);
    } else {
      await _prefs.setString(_kEmail, value);
    }
  }

  bool get useDarkMode => _prefs.getBool(_kDarkMode) ?? false;

  Future<void> setUseDarkMode(bool value) => _prefs.setBool(_kDarkMode, value);

  String? get profileImagePath => _prefs.getString(_kProfileImage);

  Future<void> setProfileImagePath(String? path) async {
    if (path == null || path.isEmpty) {
      await _prefs.remove(_kProfileImage);
    } else {
      await _prefs.setString(_kProfileImage, path);
    }
  }

  String get deliveryAddress =>
      _prefs.getString(_kDeliveryAddress) ?? '';

  Future<void> setDeliveryAddress(String value) async {
    await _prefs.setString(_kDeliveryAddress, value);
  }

  Future<void> clearSession() async {
    await _prefs.remove(_kLoggedIn);
    await _prefs.remove(_kEmail);
  }

  UserProfile get userProfile {
    final raw = _prefs.getString(_kUserProfile);
    if (raw == null || raw.isEmpty) return const UserProfile();
    try {
      return UserProfile.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return const UserProfile();
    }
  }

  Future<void> setUserProfile(UserProfile profile) async {
    await _prefs.setString(_kUserProfile, jsonEncode(profile.toJson()));
  }

  Map<String, bool> get socialLinks {
    final raw = _prefs.getString(_kSocialLinks);
    if (raw == null || raw.isEmpty) return {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return map.map((k, v) => MapEntry(k, v == true));
    } catch (_) {
      return {};
    }
  }

  Future<void> setSocialLink(String platform, bool linked) async {
    final current = Map<String, bool>.from(socialLinks);
    current[platform] = linked;
    await _prefs.setString(_kSocialLinks, jsonEncode(current));
  }

  List<SavedAddress> get savedAddresses {
    final raw = _prefs.getString(_kAddresses);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => SavedAddress.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> setSavedAddresses(List<SavedAddress> addresses) async {
    await _prefs.setString(
      _kAddresses,
      jsonEncode(addresses.map((e) => e.toJson()).toList()),
    );
  }

  List<LinkedCard> get linkedCards {
    final raw = _prefs.getString(_kLinkedCards);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => LinkedCard.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> setLinkedCards(List<LinkedCard> cards) async {
    await _prefs.setString(
      _kLinkedCards,
      jsonEncode(cards.map((e) => e.toJson()).toList()),
    );
  }

  double get walletBalance => _prefs.getDouble(_kWalletBalance) ?? 5000.0;

  Future<void> setWalletBalance(double value) async {
    await _prefs.setDouble(_kWalletBalance, value);
  }

  double get coinsBalance => _prefs.getDouble(_kCoinsBalance) ?? 1200.0;

  Future<void> setCoinsBalance(double value) async {
    await _prefs.setDouble(_kCoinsBalance, value);
  }

  double get payLaterLimit => _prefs.getDouble(_kPayLaterLimit) ?? 15000.0;

  Future<void> setPayLaterLimit(double value) async {
    await _prefs.setDouble(_kPayLaterLimit, value);
  }

  double get payLaterUsed => _prefs.getDouble(_kPayLaterUsed) ?? 0.0;

  Future<void> setPayLaterUsed(double value) async {
    await _prefs.setDouble(_kPayLaterUsed, value);
  }

  String get chatThreadsJson => _prefs.getString(_kChatThreads) ?? '[]';

  Future<void> setChatThreadsJson(String value) async {
    await _prefs.setString(_kChatThreads, value);
  }

  String? get lastCoinCheckInDate => _prefs.getString(_kLastCoinCheckIn);

  Future<void> setLastCoinCheckInDate(String yyyyMmDd) async {
    await _prefs.setString(_kLastCoinCheckIn, yyyyMmDd);
  }

  String get payLaterBillsJson => _prefs.getString(_kPayLaterBills) ?? '[]';

  Future<void> setPayLaterBillsJson(String value) async {
    await _prefs.setString(_kPayLaterBills, value);
  }

  String get walletRequestId =>
      _prefs.getString(_kWalletRequestId) ?? 'NEXCART-DEMO-USER';

  Future<void> setWalletRequestId(String id) async {
    await _prefs.setString(_kWalletRequestId, id);
  }
}
