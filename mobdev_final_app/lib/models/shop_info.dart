class ShopInfo {
  const ShopInfo({
    required this.name,
    required this.rating,
    required this.productCount,
    required this.chatResponsePercent,
  });

  final String name;
  final double rating;
  final int productCount;
  final int chatResponsePercent;
}
