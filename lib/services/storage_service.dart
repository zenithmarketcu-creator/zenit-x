import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class StorageService {
  final _storage = Supabase.instance.client.storage;

  /// Sube avatar de usuario y retorna URL pública
  Future<String> uploadAvatar(String userId, File file) async {
    final ext = p.extension(file.path).replaceAll('.', '');
    final path = '$userId/avatar.${ext.isEmpty ? 'jpg' : ext}';

    await _storage
        .from(SupabaseConfig.avatarsBucket)
        .upload(path, file, fileOptions: const FileOptions(upsert: true));

    return _storage
        .from(SupabaseConfig.avatarsBucket)
        .getPublicUrl(path);
  }

  /// Sube múltiples imágenes de producto y retorna URLs públicas
  Future<List<String>> uploadProductImages(
    String sellerId,
    String productId,
    List<File> files,
  ) async {
    final urls = <String>[];
    for (int i = 0; i < files.length; i++) {
      final ext = p.extension(files[i].path).replaceAll('.', '');
      final path = '$sellerId/$productId/img_$i.${ext.isEmpty ? 'jpg' : ext}';

      await _storage
          .from(SupabaseConfig.productsBucket)
          .upload(path, files[i], fileOptions: const FileOptions(upsert: true));

      urls.add(_storage
          .from(SupabaseConfig.productsBucket)
          .getPublicUrl(path));
    }
    return urls;
  }

  /// Elimina todas las imágenes de un producto
  Future<void> deleteProductImages(String sellerId, String productId) async {
    try {
      final files = await _storage
          .from(SupabaseConfig.productsBucket)
          .list(path: '$sellerId/$productId');
      final paths =
          files.map((f) => '$sellerId/$productId/${f.name}').toList();
      if (paths.isNotEmpty) {
        await _storage
            .from(SupabaseConfig.productsBucket)
            .remove(paths);
      }
    } catch (_) {}
  }
}
