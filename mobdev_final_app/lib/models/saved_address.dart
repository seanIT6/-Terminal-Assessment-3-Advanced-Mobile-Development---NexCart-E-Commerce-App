class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.fullAddress,
    required this.isDefault,
  });

  final String id;
  final String label;
  final String fullAddress;
  final bool isDefault;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'fullAddress': fullAddress,
        'isDefault': isDefault,
      };

  factory SavedAddress.fromJson(Map<String, dynamic> json) {
    return SavedAddress(
      id: json['id'] as String,
      label: json['label'] as String? ?? 'Address',
      fullAddress: json['fullAddress'] as String? ?? '',
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  SavedAddress copyWith({
    String? label,
    String? fullAddress,
    bool? isDefault,
  }) {
    return SavedAddress(
      id: id,
      label: label ?? this.label,
      fullAddress: fullAddress ?? this.fullAddress,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
