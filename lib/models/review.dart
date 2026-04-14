class Review {
  final String id;
  final String reviewerId;
  final String reviewerName;
  final String? reviewerPhotoUrl;
  final String sellerId;
  final String? productId;
  final String? productTitle;
  final double rating;
  final String comment;
  final DateTime createdAt;

  const Review({
    required this.id,
    required this.reviewerId,
    required this.reviewerName,
    this.reviewerPhotoUrl,
    required this.sellerId,
    this.productId,
    this.productTitle,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory Review.fromMap(Map<String, dynamic> map) => Review(
    id: map['id'] as String,
    reviewerId: map['reviewer_id'] as String? ?? '',
    reviewerName: map['reviewer_name'] as String? ?? '',
    reviewerPhotoUrl: map['reviewer_photo_url'] as String?,
    sellerId: map['seller_id'] as String? ?? '',
    productId: map['product_id'] as String?,
    productTitle: map['product_title'] as String?,
    rating: (map['rating'] as num?)?.toDouble() ?? 0,
    comment: map['comment'] as String? ?? '',
    createdAt: DateTime.parse(map['created_at'] as String? ?? DateTime.now().toIso8601String()),
  );

  Map<String, dynamic> toMap() => {
    'reviewer_id': reviewerId,
    'reviewer_name': reviewerName,
    'reviewer_photo_url': reviewerPhotoUrl,
    'seller_id': sellerId,
    'product_id': productId,
    'product_title': productTitle,
    'rating': rating,
    'comment': comment,
  };
}
