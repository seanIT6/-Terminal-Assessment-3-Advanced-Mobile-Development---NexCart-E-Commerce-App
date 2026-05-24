import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/paylater_bill.dart';
import '../services/preferences_service.dart';

class WalletProvider extends ChangeNotifier {
  WalletProvider(this._prefs) {
    _walletBalance = _prefs.walletBalance;
    _coinsBalance = _prefs.coinsBalance;
    _payLaterLimit = _prefs.payLaterLimit;
    _payLaterUsed = _prefs.payLaterUsed;
    _loadBills();
  }

  final PreferencesService _prefs;

  late double _walletBalance;
  late double _coinsBalance;
  late double _payLaterLimit;
  late double _payLaterUsed;
  List<PayLaterBill> _bills = [];

  static const dailyCheckInCoins = 10.0;
  static const penaltyRate = 0.05;

  double get walletBalance => _walletBalance;
  double get coinsBalance => _coinsBalance;
  double get payLaterLimit => _payLaterLimit;
  double get payLaterUsed => _payLaterUsed;
  double get payLaterAvailable =>
      (_payLaterLimit - _payLaterUsed).clamp(0, _payLaterLimit);
  List<PayLaterBill> get payLaterBills => List.unmodifiable(_bills);
  String get walletRequestId => _prefs.walletRequestId;

  bool get canClaimDailyCoins {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return _prefs.lastCoinCheckInDate != today;
  }

  double maxCoinsForTotal(double orderTotal) {
    final half = orderTotal * 0.5;
    return _coinsBalance < half ? _coinsBalance : half;
  }

  void _loadBills() {
    try {
      final list = jsonDecode(_prefs.payLaterBillsJson) as List<dynamic>;
      _bills = list
          .map((e) => PayLaterBill.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      _bills = [];
    }
  }

  Future<void> _saveBills() async {
    await _prefs.setPayLaterBillsJson(
      jsonEncode(_bills.map((b) => b.toJson()).toList()),
    );
  }

  Future<String?> claimDailyCoins() async {
    if (!canClaimDailyCoins) {
      return 'You already claimed today\'s coins. Come back tomorrow!';
    }
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _coinsBalance += dailyCheckInCoins;
    await _prefs.setCoinsBalance(_coinsBalance);
    await _prefs.setLastCoinCheckInDate(today);
    notifyListeners();
    return null;
  }

  Future<void> cashIn(double amount) async {
    if (amount <= 0) return;
    _walletBalance += amount;
    await _prefs.setWalletBalance(_walletBalance);
    notifyListeners();
  }

  Future<bool> payFromWallet(double amount) async {
    if (amount <= 0 || amount > _walletBalance) return false;
    _walletBalance -= amount;
    await _prefs.setWalletBalance(_walletBalance);
    notifyListeners();
    return true;
  }

  Future<void> addPayLaterBill({
    required int? orderId,
    required double amount,
    required int dueDays,
  }) async {
    final bill = PayLaterBill(
      id: 'pl_${DateTime.now().millisecondsSinceEpoch}',
      orderId: orderId,
      amount: amount,
      dueDateMs: DateTime.now().add(Duration(days: dueDays)).millisecondsSinceEpoch,
      paid: false,
    );
    _bills.insert(0, bill);
    await _saveBills();
    notifyListeners();
  }

  Future<String?> payPayLaterBill(String billId) async {
    final index = _bills.indexWhere((b) => b.id == billId);
    if (index < 0) return 'Bill not found';
    final bill = _bills[index];
    if (bill.paid) return 'Already paid';

    final penalty = bill.isOverdue ? bill.amount * penaltyRate : 0.0;
    final total = bill.amount + penalty;
    if (total > _walletBalance) {
      return 'Insufficient NexCart Wallet balance. Top up via Cash In.';
    }

    _walletBalance -= total;
    await _prefs.setWalletBalance(_walletBalance);
    _payLaterUsed = (_payLaterUsed - bill.amount).clamp(0, _payLaterLimit);
    await _prefs.setPayLaterUsed(_payLaterUsed);

    _bills[index] = bill.copyWith(
      paid: true,
      paidAtMs: DateTime.now().millisecondsSinceEpoch,
      penaltyApplied: penalty,
    );
    await _saveBills();
    notifyListeners();
    return null;
  }

  Future<void> applyPayment({
    required String paymentMethod,
    required double total,
    required double coinsUsed,
    int? orderId,
    int? payLaterMonths,
  }) async {
    if (coinsUsed > 0) {
      _coinsBalance = (_coinsBalance - coinsUsed).clamp(0, double.infinity);
      await _prefs.setCoinsBalance(_coinsBalance);
    }

    final cashDue = total - coinsUsed;
    if (cashDue <= 0) {
      notifyListeners();
      return;
    }

    if (paymentMethod.contains('Wallet')) {
      _walletBalance = (_walletBalance - cashDue).clamp(0, double.infinity);
      await _prefs.setWalletBalance(_walletBalance);
    } else if (paymentMethod.contains('PayLater')) {
      _payLaterUsed += cashDue;
      await _prefs.setPayLaterUsed(_payLaterUsed);
      final months = payLaterMonths ?? 1;
      await addPayLaterBill(
        orderId: orderId,
        amount: cashDue,
        dueDays: months * 30,
      );
    }

    notifyListeners();
  }
}
