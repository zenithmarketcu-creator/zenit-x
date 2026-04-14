import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/product.dart';
import '../config/supabase_config.dart';

class ProductService {
  final _db = Supabase.instance.client;
  final _uuid = const Uuid();

  // ── Feed ─────────────────────────────────────────────────

  Future<List<Product>> getFeedProducts({
    String? category,
    String? location,
    double? maxPrice,
    int limit = 40,
    int offset = 0,
  }) async {
    var query = _db
        .from('products')
        .select()
        .eq('status', 'available')
        .order('is_highlighted', ascending: false)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);

    // Filtros opcionales aplicados en cliente (Supabase free tier)
    final rows = await query;
    var products = rows.map((r) => Product.fromMap(r)).toList();

    if (category != null && category != 'Todos') {
      products = products.where((p) => p.category == category).toList();
    }
    if (location != null && location != 'Todo Cuba') {
      products = products.where((p) => p.location == location).toList();
    }
    if (maxPrice != null) {
      products = products.where((p) => p.price <= maxPrice).toList();
    }
    return products;
  }

  // Stream realtime del feed (canal Postgres changes)
  Stream<List<Product>> watchFeedProducts() {
    return _db
        .from('products')
        .stream(primaryKey: ['id'])
        .eq('status', 'available')
        .order('created_at', ascending: false)
        .map((rows) => rows.map((r) => Product.fromMap(r)).toList());
  }

  // ── Productos de un vendedor ─────────────────────────────

  Stream<List<Product>> watchSellerProducts(String sellerId) {
    return _db
        .from('products')
        .stream(primaryKey: ['id'])
        .eq('seller_id', sellerId)
        .order('created_at', ascending: false)
        .map((rows) => rows.map((r) => Product.fromMap(r)).toList());
  }

  // ── Búsqueda ─────────────────────────────────────────────

  Future<List<Product>> searchProducts(String query) async {
    final rows = await _db
        .from('products')
        .select()
        .eq('status', 'available')
        .ilike('title', '%$query%')
        .order('created_at', ascending: false)
        .limit(20);
    return rows.map((r) => Product.fromMap(r)).toList();
  }

  // ── Publicar ─────────────────────────────────────────────

  Future<String> publishProduct({
    required String title,
    required String description,
    required double price,
    required String category,
    required String sellerId,
    required String sellerName,
    String? sellerPhotoUrl,
    double sellerRating = 0,
    required String location,
    required bool hasDelivery,
    required ProductCondition condition,
    required List<File> images,
  }) async {
    final productId = _uuid.v4();

    // 1. Subir imágenes a Supabase Storage
    final imageUrls = <String>[];
    for (int i = 0; i < images.length; i++) {
      final ext = p.extension(images[i].path).replaceAll('.', '');
      final path = '$sellerId/$productId/img_$i.${ext.isEmpty ? 'jpg' : ext}';
      await _db.storage
          .from(SupabaseConfig.productsBucket)
          .upload(path, images[i], fileOptions: const FileOptions(upsert: true));
      final url = _db.storage
          .from(SupabaseConfig.productsBucket)
          .getPublicUrl(path);
      imageUrls.add(url);
    }

    // 2. Insertar producto
    final product = Product(
      id: productId,
      title: title,
      description: description,
      price: price,
      category: category,
      imageUrls: imageUrls,
      sellerId: sellerId,
      sellerName: sellerName,
      sellerPhotoUrl: sellerPhotoUrl,
      sellerRating: sellerRating,
      location: location,
      hasDelivery: hasDelivery,
      condition: condition,
      createdAt: DateTime.now(),
    );

    await _db.from('products').insert({...product.toMap(), 'id': productId});

    // 3. Incrementar product_count del vendedor
    await _db.rpc('increment_product_count', params: {'uid': sellerId});

    return productId;
  }

  // ── Actualizar estado ────────────────────────────────────

  Future<void> updateStatus(String productId, ProductStatus status) async {
    await _db
        .from('products')
        .update({'status': status.name})
        .eq('id', productId);
  }

  // ── Incrementar vistas ───────────────────────────────────

  Future<void> incrementViews(String productId) async {
    await _db.rpc('increment_product_views', params: {'pid': productId});
  }

  // ── Eliminar ─────────────────────────────────────────────

  Future<void> deleteProduct(String productId, String sellerId) async {
    // Borrar imágenes del bucket
    try {
      final files = await _db.storage
          .from(SupabaseConfig.productsBucket)
          .list(path: '$sellerId/$productId');
      final paths = files.map((f) => '$sellerId/$productId/${f.name}').toList();
      if (paths.isNotEmpty) {
        await _db.storage
            .from(SupabaseConfig.productsBucket)
            .remove(paths);
      }
    } catch (_) {}

    await _db.from('products').delete().eq('id', productId);
    await _db.rpc('decrement_product_count', params: {'uid': sellerId});
  }

  // ── Obtener producto por ID ──────────────────────────────

  Future<Product?> getProductById(String productId) async {
    final data = await _db
        .from('products')
        .select()
        .eq('id', productId)
        .maybeSingle();
    if (data == null) return null;
    return Product.fromMap(data);
  }
}
