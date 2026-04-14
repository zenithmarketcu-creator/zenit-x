class ZenitUser {
  final String id;
  final String name;
  final String? photoUrl;
  final String? bio;
  final String location;
  final double rating;
  final int ratingCount;
  final int productCount;
  final int followerCount;
  final int salesCount;
  final String responseTime;
  final bool isVerified;
  final bool isBusiness;
  final DateTime createdAt;

  const ZenitUser({
    required this.id,
    required this.name,
    this.photoUrl,
    this.bio,
    this.location = '',
    this.rating = 0,
    this.ratingCount = 0,
    this.productCount = 0,
    this.followerCount = 0,
    this.salesCount = 0,
    this.responseTime = 'Responde en minutos',
    this.isVerified = false,
    this.isBusiness = false,
    required this.createdAt,
  });

  factory ZenitUser.fromMap(Map<String, dynamic> map) => ZenitUser(
    id: map['id'] as String,
    name: map['name'] as String? ?? '',
    photoUrl: map['photo_url'] as String?,
    bio: map['bio'] as String?,
    location: map['location'] as String? ?? '',
    rating: (map['rating'] as num?)?.toDouble() ?? 0,
    ratingCount: map['rating_count'] as int? ?? 0,
    productCount: map['product_count'] as int? ?? 0,
    followerCount: map['follower_count'] as int? ?? 0,
    salesCount: map['sales_count'] as int? ?? 0,
    responseTime: map['response_time'] as String? ?? 'Responde en minutos',
    isVerified: map['is_verified'] as bool? ?? false,
    isBusiness: map['is_business'] as bool? ?? false,
    createdAt: DateTime.parse(map['created_at'] as String? ?? DateTime.now().toIso8601String()),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'photo_url': photoUrl,
    'bio': bio,
    'location': location,
    'rating': rating,
    'rating_count': ratingCount,
    'product_count': productCount,
    'follower_count': followerCount,
    'sales_count': salesCount,
    'response_time': responseTime,
    'is_verified': isVerified,
    'is_business': isBusiness,
  };
}

// ── Chat ──────────────────────────────────────────────────────

class Chat {
  final String id;
  final String productId;
  final String productTitle;
  final String? productImageUrl;
  final double productPrice;
  final String currency;
  final String buyerId;
  final String buyerName;
  final String? buyerPhotoUrl;
  final String sellerId;
  final String sellerName;
  final String? sellerPhotoUrl;
  final String lastMessage;
  final DateTime lastMessageAt;
  final int unreadCount;

  const Chat({
    required this.id,
    required this.productId,
    required this.productTitle,
    this.productImageUrl,
    required this.productPrice,
    this.currency = 'CUP',
    required this.buyerId,
    required this.buyerName,
    this.buyerPhotoUrl,
    required this.sellerId,
    required this.sellerName,
    this.sellerPhotoUrl,
    required this.lastMessage,
    required this.lastMessageAt,
    this.unreadCount = 0,
  });

  factory Chat.fromMap(Map<String, dynamic> map) => Chat(
    id: map['id'] as String,
    productId: map['product_id'] as String? ?? '',
    productTitle: map['product_title'] as String? ?? '',
    productImageUrl: map['product_image_url'] as String?,
    productPrice: (map['product_price'] as num?)?.toDouble() ?? 0,
    currency: map['currency'] as String? ?? 'CUP',
    buyerId: map['buyer_id'] as String? ?? '',
    buyerName: map['buyer_name'] as String? ?? '',
    buyerPhotoUrl: map['buyer_photo_url'] as String?,
    sellerId: map['seller_id'] as String? ?? '',
    sellerName: map['seller_name'] as String? ?? '',
    sellerPhotoUrl: map['seller_photo_url'] as String?,
    lastMessage: map['last_message'] as String? ?? '',
    lastMessageAt: DateTime.parse(map['last_message_at'] as String? ?? DateTime.now().toIso8601String()),
    unreadCount: map['unread_count'] as int? ?? 0,
  );
}

// ── ChatMessage ───────────────────────────────────────────────

class ChatMessage {
  final String id;
  final String chatId;
  final String senderId;
  final String content;
  final DateTime createdAt;
  final bool isRead;

  const ChatMessage({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.content,
    required this.createdAt,
    this.isRead = false,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> map) => ChatMessage(
    id: map['id'] as String,
    chatId: map['chat_id'] as String? ?? '',
    senderId: map['sender_id'] as String? ?? '',
    content: map['content'] as String? ?? '',
    createdAt: DateTime.parse(map['created_at'] as String? ?? DateTime.now().toIso8601String()),
    isRead: map['is_read'] as bool? ?? false,
  );

  Map<String, dynamic> toMap() => {
    'chat_id': chatId,
    'sender_id': senderId,
    'content': content,
    'is_read': isRead,
  };
}
