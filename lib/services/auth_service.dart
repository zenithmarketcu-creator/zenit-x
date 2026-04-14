import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user.dart';

class AuthService {
  final _supabase = Supabase.instance.client;

  // ── Getters ──────────────────────────────────────────────
  User? get currentUser => _supabase.auth.currentUser;
  String? get currentUserId => _supabase.auth.currentUser?.id;
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  // ── Email / Password ─────────────────────────────────────

  Future<void> signInWithEmail(String email, String password) async {
    await _supabase.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> registerWithEmail({
    required String email,
    required String password,
    required String name,
    required String location,
  }) async {
    final res = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'name': name},
    );

    final uid = res.user?.id;
    if (uid == null) throw Exception('Error al crear usuario');

    // Crear perfil en tabla users
    await _supabase.from('users').insert({
      'id': uid,
      'name': name,
      'location': location,
      'rating': 0.0,
      'rating_count': 0,
      'product_count': 0,
      'follower_count': 0,
      'sales_count': 0,
      'response_time': 'Responde en minutos',
      'is_verified': false,
      'is_business': false,
    });
  }

  // ── Google Sign-In ───────────────────────────────────────

  Future<void> signInWithGoogle() async {
    const webClientId =
        'TU_GOOGLE_WEB_CLIENT_ID'; // de Google Cloud Console

    final googleSignIn = GoogleSignIn(serverClientId: webClientId);
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) throw Exception('Inicio con Google cancelado');

    final googleAuth = await googleUser.authentication;
    final idToken = googleAuth.idToken;
    final accessToken = googleAuth.accessToken;

    if (idToken == null) throw Exception('No se obtuvo token de Google');

    final res = await _supabase.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: accessToken,
    );

    // Crear perfil si es usuario nuevo
    final uid = res.user?.id;
    if (uid == null) return;

    final exists = await _supabase
        .from('users')
        .select('id')
        .eq('id', uid)
        .maybeSingle();

    if (exists == null) {
      await _supabase.from('users').insert({
        'id': uid,
        'name': googleUser.displayName ?? 'Usuario',
        'photo_url': googleUser.photoUrl,
        'location': '',
        'rating': 0.0,
        'rating_count': 0,
        'product_count': 0,
        'follower_count': 0,
        'sales_count': 0,
        'response_time': 'Responde en minutos',
        'is_verified': false,
        'is_business': false,
      });
    }
  }

  // ── Sign Out ─────────────────────────────────────────────

  Future<void> signOut() async {
    await GoogleSignIn().signOut().catchError((_) {});
    await _supabase.auth.signOut();
  }

  // ── Perfil ───────────────────────────────────────────────

  Future<ZenitUser?> getCurrentZenitUser() async {
    final uid = currentUserId;
    if (uid == null) return null;
    final data = await _supabase
        .from('users')
        .select()
        .eq('id', uid)
        .maybeSingle();
    if (data == null) return null;
    return ZenitUser.fromMap(data);
  }

  Future<ZenitUser?> getUserById(String uid) async {
    final data = await _supabase
        .from('users')
        .select()
        .eq('id', uid)
        .maybeSingle();
    if (data == null) return null;
    return ZenitUser.fromMap(data);
  }

  Future<void> updateProfile({
    String? name,
    String? bio,
    String? location,
    String? photoUrl,
  }) async {
    final uid = currentUserId;
    if (uid == null) return;
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (bio != null) updates['bio'] = bio;
    if (location != null) updates['location'] = location;
    if (photoUrl != null) updates['photo_url'] = photoUrl;
    if (updates.isNotEmpty) {
      await _supabase.from('users').update(updates).eq('id', uid);
    }
  }

  Future<void> changePassword(String newPassword) async {
    await _supabase.auth.updateUser(UserAttributes(password: newPassword));
  }

  Future<void> resetPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }
}
