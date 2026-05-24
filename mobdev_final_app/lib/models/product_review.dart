class ProductReview {
  const ProductReview({
    required this.userName,
    required this.rating,
    required this.comment,
    required this.purchasedAt,
  });

  final String userName;
  final double rating;
  final String comment;
  final DateTime purchasedAt;
}
