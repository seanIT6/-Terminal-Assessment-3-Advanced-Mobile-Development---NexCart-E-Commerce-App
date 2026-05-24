class PayLaterBill {
  const PayLaterBill({
    required this.id,
    required this.orderId,
    required this.amount,
    required this.dueDateMs,
    required this.paid,
    this.paidAtMs,
    this.penaltyApplied = 0,
  });

  final String id;
  final int? orderId;
  final double amount;
  final int dueDateMs;
  final bool paid;
  final int? paidAtMs;
  final double penaltyApplied;

  DateTime get dueDate => DateTime.fromMillisecondsSinceEpoch(dueDateMs);

  bool get isOverdue => !paid && DateTime.now().isAfter(dueDate);

  double penaltyAmount({double rate = 0.05}) =>
      isOverdue ? amount * rate : penaltyApplied;

  double get totalDue => amount + penaltyAmount();

  Map<String, dynamic> toJson() => {
        'id': id,
        'orderId': orderId,
        'amount': amount,
        'dueDateMs': dueDateMs,
        'paid': paid,
        'paidAtMs': paidAtMs,
        'penaltyApplied': penaltyApplied,
      };

  factory PayLaterBill.fromJson(Map<String, dynamic> json) {
    return PayLaterBill(
      id: json['id'] as String,
      orderId: json['orderId'] as int?,
      amount: (json['amount'] as num).toDouble(),
      dueDateMs: json['dueDateMs'] as int,
      paid: json['paid'] as bool? ?? false,
      paidAtMs: json['paidAtMs'] as int?,
      penaltyApplied: (json['penaltyApplied'] as num?)?.toDouble() ?? 0,
    );
  }

  PayLaterBill copyWith({
    bool? paid,
    int? paidAtMs,
    double? penaltyApplied,
  }) {
    return PayLaterBill(
      id: id,
      orderId: orderId,
      amount: amount,
      dueDateMs: dueDateMs,
      paid: paid ?? this.paid,
      paidAtMs: paidAtMs ?? this.paidAtMs,
      penaltyApplied: penaltyApplied ?? this.penaltyApplied,
    );
  }
}
