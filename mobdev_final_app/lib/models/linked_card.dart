enum CardLinkType { debit, credit, bank }

class LinkedCard {
  const LinkedCard({
    required this.id,
    required this.type,
    required this.label,
    required this.lastFour,
  });

  final String id;
  final CardLinkType type;
  final String label;
  final String lastFour;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'label': label,
        'lastFour': lastFour,
      };

  factory LinkedCard.fromJson(Map<String, dynamic> json) {
    return LinkedCard(
      id: json['id'] as String,
      type: CardLinkType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => CardLinkType.debit,
      ),
      label: json['label'] as String? ?? 'Card',
      lastFour: json['lastFour'] as String? ?? '0000',
    );
  }
}
