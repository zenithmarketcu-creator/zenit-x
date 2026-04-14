import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/review.dart';

class ReviewService {
  final _db = Supabase.instance.client;
  final _uuid = const Uuid();

  Stream<List<Review>> watchSellerReviews(String sellerId) {
    return _db
        .from('reviews')
        .stream(primaryKey: ['id'])
        .eq('seller_id', sellerId)
        .order('created_at', ascending: false)
        .map((rows) => rows.map((r) => Review.fromMap(r)).toList());
  }

  Future<bool> hasReviewed(String reviewerId, String sellerId) async {
    final data = await _db
        .from('reviews')
        .select('id')
        .eq('reviewer_id', reviewerId)
        .eq('seller_id', sellerId)
        .maybeSingle();
    return data != null;
  }

  Future<void> addReview({
    required String reviewerId,
    required String reviewerName,
    String? reviewerPhotoUrl,
    required String sellerId,
    String? productId,
    String? productTitle,
    required double rating,
    required String comment,
  }) async {
    final review = Review(
      id: _uuid.v4(),
      reviewerId: reviewerId,
      reviewerName: reviewerName,
      reviewerPhotoUrl: reviewerPhotoUrl,
      sellerId: sellerId,
      productId: productId,
      productTitle: productTitle,
      rating: rating,
      comment: comment,
      createdAt: DateTime.now(),
    );

    await _db.from('reviews').insert({...review.toMap(), 'id': review.id});

    // Recalcular rating usando RPC en Supabase
    await _db.rpc('recalculate_seller_rating', params: {'sid': sellerId});
  }
}
