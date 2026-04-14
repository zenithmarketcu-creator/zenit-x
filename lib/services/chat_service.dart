import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/user.dart';

class ChatService {
  final _db = Supabase.instance.client;
  final _uuid = const Uuid();

  // ── Obtener o crear chat ─────────────────────────────────

  Future<String> getOrCreateChat({
    required String productId,
    required String productTitle,
    String? productImageUrl,
    required double productPrice,
    required String currency,
    required String buyerId,
    required String buyerName,
    String? buyerPhotoUrl,
    required String sellerId,
    required String sellerName,
    String? sellerPhotoUrl,
  }) async {
    // Buscar chat existente
    final existing = await _db
        .from('chats')
        .select('id')
        .eq('product_id', productId)
        .eq('buyer_id', buyerId)
        .maybeSingle();

    if (existing != null) return existing['id'] as String;

    // Crear nuevo
    final chatId = _uuid.v4();
    await _db.from('chats').insert({
      'id': chatId,
      'product_id': productId,
      'product_title': productTitle,
      'product_image_url': productImageUrl,
      'product_price': productPrice,
      'currency': currency,
      'buyer_id': buyerId,
      'buyer_name': buyerName,
      'buyer_photo_url': buyerPhotoUrl,
      'seller_id': sellerId,
      'seller_name': sellerName,
      'seller_photo_url': sellerPhotoUrl,
      'last_message': '',
      'last_message_at': DateTime.now().toIso8601String(),
      'unread_count': 0,
    });
    return chatId;
  }

  // ── Stream de chats del usuario ──────────────────────────

  Stream<List<Chat>> watchUserChats(String userId) {
    // Supabase stream filtra por una sola columna; usamos OR en el cliente
    return _db
        .from('chats')
        .stream(primaryKey: ['id'])
        .order('last_message_at', ascending: false)
        .map((rows) => rows
            .where((r) => r['buyer_id'] == userId || r['seller_id'] == userId)
            .map((r) => Chat.fromMap(r))
            .toList());
  }

  // ── Stream de mensajes (Realtime) ────────────────────────

  Stream<List<ChatMessage>> watchMessages(String chatId) {
    return _db
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('chat_id', chatId)
        .order('created_at', ascending: true)
        .map((rows) => rows.map((r) => ChatMessage.fromMap(r)).toList());
  }

  // ── Enviar mensaje ───────────────────────────────────────

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String content,
  }) async {
    final msgId = _uuid.v4();

    await _db.from('messages').insert({
      'id': msgId,
      'chat_id': chatId,
      'sender_id': senderId,
      'content': content,
      'is_read': false,
    });

    await _db.from('chats').update({
      'last_message': content,
      'last_message_at': DateTime.now().toIso8601String(),
      'unread_count': _db.rpc('get_unread_increment'), // fallback abajo
    }).eq('id', chatId);

    // Fallback simple si RPC no existe
    await _incrementUnread(chatId);
  }

  Future<void> _incrementUnread(String chatId) async {
    try {
      await _db.rpc('increment_chat_unread', params: {'cid': chatId});
    } catch (_) {
      // Si no existe la RPC, actualiza manualmente
      final chat = await _db
          .from('chats')
          .select('unread_count')
          .eq('id', chatId)
          .maybeSingle();
      if (chat != null) {
        final current = chat['unread_count'] as int? ?? 0;
        await _db
            .from('chats')
            .update({'unread_count': current + 1})
            .eq('id', chatId);
      }
    }
  }

  // ── Marcar como leído ────────────────────────────────────

  Future<void> markAsRead(String chatId) async {
    await _db
        .from('chats')
        .update({'unread_count': 0})
        .eq('id', chatId);
    await _db
        .from('messages')
        .update({'is_read': true})
        .eq('chat_id', chatId);
  }

  // ── Total no leídos del usuario ──────────────────────────

  Future<int> getTotalUnread(String userId) async {
    final rows = await _db
        .from('chats')
        .select('unread_count, seller_id, buyer_id')
        .or('buyer_id.eq.$userId,seller_id.eq.$userId');
    return rows.fold<int>(0, (sum, r) {
      // Solo cuenta no leídos para mensajes dirigidos al usuario
      final isSellerAndBuyerSent = r['seller_id'] == userId;
      if (isSellerAndBuyerSent || r['buyer_id'] == userId) {
        return sum + (r['unread_count'] as int? ?? 0);
      }
      return sum;
    });
  }
}
