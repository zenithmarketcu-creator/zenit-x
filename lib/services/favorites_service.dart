import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';

class FavoritesService {
  final _db = Supabase.instance.client;

  Future<void> toggleFavorite(String userId, String productId) async {
    final existing = await _db
        .from('favorites')
        .select('id')
        .eq('user_id', userId)
        .eq('product_id', productId)
        .maybeSingle();

    if (existing != null) {
      await _db.from('favorites').delete()
          .eq('user_id', userId)
          .eq('product_id', productId);
    } else {
      await _db.from('favorites').insert({
        'user_id': userId,
        'product_id': productId,
      });
    }
  }

  Stream<bool> watchIsFavorite(String userId, String productId) {
    return _db
        .from('favorites')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .map((rows) => rows.any((r) => r['product_id'] == productId));
  }

  Future<List<Product>> getFavoriteProducts(String userId) async {
    final rows = await _db
        .from('favorites')
        .select('product_id, products(*)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return rows
        .where((r) => r['products'] != null)
        .map((r) => Product.fromMap(r['products'] as Map<String, dynamic>))
        .toList();
  }
}
