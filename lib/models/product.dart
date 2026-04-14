enum ProductStatus { available, reserved, sold }
enum ProductCondition { newItem, used }

class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final String currency;
  final String category;
  final List<String> imageUrls;
  final String sellerId;
  final String sellerName;
  final String? sellerPhotoUrl;
  final double sellerRating;
  final String location;
  final bool hasDelivery;
  final ProductStatus status;
  final ProductCondition condition;
  final DateTime createdAt;
  final int views;
  final bool isHighlighted;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.currency = 'CUP',
    required this.category,
    required this.imageUrls,
    required this.sellerId,
    required this.sellerName,
    this.sellerPhotoUrl,
    this.sellerRating = 0,
    required this.location,
    this.hasDelivery = false,
    this.status = ProductStatus.available,
    this.condition = ProductCondition.used,
    required this.createdAt,
    this.views = 0,
    this.isHighlighted = false,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as String,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      currency: map['currency'] as String? ?? 'CUP',
      category: map['category'] as String? ?? '',
      imageUrls: List<String>.from(map['image_urls'] ?? []),
      sellerId: map['seller_id'] as String? ?? '',
      sellerName: map['seller_name'] as String? ?? '',
      sellerPhotoUrl: map['seller_photo_url'] as String?,
      sellerRating: (map['seller_rating'] as num?)?.toDouble() ?? 0,
      location: map['location'] as String? ?? '',
      hasDelivery: map['has_delivery'] as bool? ?? false,
      status: ProductStatus.values.firstWhere(
        (e) => e.name == (map['status'] as String? ?? 'available'),
        orElse: () => ProductStatus.available,
      ),
      condition: ProductCondition.values.firstWhere(
        (e) => e.name == (map['condition'] as String? ?? 'used'),
        orElse: () => ProductCondition.used,
      ),
      createdAt: DateTime.parse(map['created_at'] as String? ?? DateTime.now().toIso8601String()),
      views: map['views'] as int? ?? 0,
      isHighlighted: map['is_highlighted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'price': price,
    'currency': currency,
    'category': category,
    'image_urls': imageUrls,
    'seller_id': sellerId,
    'seller_name': sellerName,
    'seller_photo_url': sellerPhotoUrl,
    'seller_rating': sellerRating,
    'location': location,
    'has_delivery': hasDelivery,
    'status': status.name,
    'condition': condition.name,
    'is_highlighted': isHighlighted,
  };

  String get formattedPrice {
    if (price >= 1000) {
      return '${(price / 1000).toStringAsFixed(price % 1000 == 0 ? 0 : 1)}k $currency';
    }
    return '${price.toStringAsFixed(0)} $currency';
  }

  Product copyWith({ProductStatus? status}) => Product(
    id: id, title: title, description: description, price: price,
    currency: currency, category: category, imageUrls: imageUrls,
    sellerId: sellerId, sellerName: sellerName, sellerPhotoUrl: sellerPhotoUrl,
    sellerRating: sellerRating, location: location, hasDelivery: hasDelivery,
    status: status ?? this.status, condition: condition,
    createdAt: createdAt, views: views, isHighlighted: isHighlighted,
  );
}
