// lib/config/supabase_config.dart
// ─────────────────────────────────────────────────────────────
// REEMPLAZA estos valores con los de tu proyecto en:
// https://supabase.com/dashboard → Settings → API
// ─────────────────────────────────────────────────────────────

class SupabaseConfig {
  /// Project URL  (ej: https://xyzabc.supabase.co)
  static const String url = 'TU_SUPABASE_URL';

  /// anon / public key
  static const String anonKey = 'TU_SUPABASE_ANON_KEY';

  // ── Storage buckets ──────────────────────────────────────
  static const String productsBucket = 'products';
  static const String avatarsBucket  = 'avatars';

  // ── Realtime channels ────────────────────────────────────
  static const String messagesChannel = 'messages';
  static const String chatsChannel    = 'chats';
}
