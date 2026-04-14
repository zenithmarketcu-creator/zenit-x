import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../models/user.dart';
import '../../services/auth_service.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';
import '../auth/login_screen.dart';
import '../home/home_screen.dart' show kLocations;
import 'my_products_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  ZenitUser? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final u = await context.read<AuthService>().getCurrentZenitUser();
    if (mounted) setState(() { _user = u; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: ZenitColors.background,
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        children: [
          _ProfileHeader(user: _user, onChanged: _load),
          const SizedBox(height: 8),

          _SectionHeader('Cuenta'),
          _Tile(
            icon: Icons.person_outline_rounded,
            title: 'Editar perfil',
            subtitle: 'Nombre, bio, ubicación',
            onTap: () async {
              await Navigator.push(context,
                  MaterialPageRoute(builder: (_) => EditProfileScreen(user: _user)));
              _load();
            },
          ),
          _Tile(
            icon: Icons.lock_outline_rounded,
            title: 'Cambiar contraseña',
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ChangePasswordScreen())),
          ),

          const SizedBox(height: 8),
          _SectionHeader('Mis publicaciones'),
          _Tile(
            icon: Icons.inventory_2_outlined,
            title: 'Gestionar productos',
            subtitle: 'Editar estado o eliminar',
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const MyProductsScreen())),
          ),

          const SizedBox(height: 8),
          _SectionHeader('Soporte'),
          _Tile(icon: Icons.help_outline_rounded, title: 'Ayuda', onTap: () {}),
          _Tile(icon: Icons.privacy_tip_outlined, title: 'Privacidad', onTap: () {}),
          _Tile(
            icon: Icons.info_outline_rounded,
            title: 'Acerca de Zenit',
            subtitle: 'Versión 1.0.0',
            onTap: () {},
          ),

          const SizedBox(height: 8),
          _Tile(
            icon: Icons.logout_rounded,
            title: 'Cerrar sesión',
            titleColor: ZenitColors.error,
            iconColor: ZenitColors.error,
            onTap: () => _confirmLogout(),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('¿Cerrar sesión?'),
        content: const Text('Podrás volver a iniciar sesión cuando quieras.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              await context.read<AuthService>().signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: ZenitColors.error),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }
}

// ── Cabecera perfil ────────────────────────────────────────
class _ProfileHeader extends StatelessWidget {
  final ZenitUser? user;
  final VoidCallback onChanged;
  const _ProfileHeader({required this.user, required this.onChanged});

  Future<void> _changePhoto(BuildContext context) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (picked == null) return;
    try {
      final auth = context.read<AuthService>();
      final uid = auth.currentUserId;
      if (uid == null) return;
      final url = await context.read<StorageService>().uploadAvatar(uid, File(picked.path));
      await auth.updateProfile(photoUrl: url);
      onChanged();
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: ZenitColors.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ZenitColors.surface,
      padding: const EdgeInsets.all(20),
      child: Row(children: [
        GestureDetector(
          onTap: () => _changePhoto(context),
          child: Stack(children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: ZenitColors.primary.withOpacity(0.15),
              backgroundImage: user?.photoUrl != null
                  ? CachedNetworkImageProvider(user!.photoUrl!) : null,
              child: user?.photoUrl == null
                  ? Text(user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : '?',
                      style: const TextStyle(color: ZenitColors.primary, fontSize: 26, fontWeight: FontWeight.w800))
                  : null,
            ),
            Positioned(bottom: 0, right: 0,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(color: ZenitColors.primary, shape: BoxShape.circle),
                child: const Icon(Icons.camera_alt_rounded, size: 14, color: Colors.white),
              )),
          ]),
        ),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(user?.name ?? 'Usuario',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          if (user?.location.isNotEmpty == true)
            Text(user!.location,
                style: const TextStyle(color: ZenitColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.star_rounded, size: 15, color: ZenitColors.accent),
            const SizedBox(width: 4),
            Text('${user?.rating.toStringAsFixed(1) ?? '0.0'} · ${user?.ratingCount ?? 0} reseñas',
                style: const TextStyle(fontSize: 13, color: ZenitColors.textSecondary)),
          ]),
        ])),
      ]),
    );
  }
}

// ── Editar perfil ─────────────────────────────────────────
class EditProfileScreen extends StatefulWidget {
  final ZenitUser? user;
  const EditProfileScreen({super.key, this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _bioCtrl;
  late String _location;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.user?.name ?? '');
    _bioCtrl = TextEditingController(text: widget.user?.bio ?? '');
    _location = widget.user?.location.isNotEmpty == true ? widget.user!.location : 'La Habana';
  }

  @override
  void dispose() { _nameCtrl.dispose(); _bioCtrl.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('El nombre es obligatorio')));
      return;
    }
    setState(() => _loading = true);
    try {
      await context.read<AuthService>().updateProfile(
        name: _nameCtrl.text.trim(),
        bio: _bioCtrl.text.trim(),
        location: _location,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil actualizado'), backgroundColor: ZenitColors.success));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: ZenitColors.error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZenitColors.background,
      appBar: AppBar(
        title: const Text('Editar perfil'),
        actions: [
          TextButton(onPressed: _loading ? null : _save,
              child: const Text('Guardar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        _fieldLabel('Nombre'),
        TextField(controller: _nameCtrl, decoration: const InputDecoration(hintText: 'Tu nombre completo')),
        const SizedBox(height: 16),
        _fieldLabel('Sobre mí'),
        TextField(controller: _bioCtrl, maxLines: 3,
            decoration: const InputDecoration(hintText: 'Cuéntanos algo sobre ti...')),
        const SizedBox(height: 16),
        _fieldLabel('Ubicación'),
        DropdownButtonFormField<String>(
          value: _location,
          decoration: const InputDecoration(),
          items: kLocations.where((l) => l != 'Todo Cuba')
              .map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
          onChanged: (v) => setState(() => _location = v ?? _location),
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: _loading ? null : _save,
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
          child: _loading
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text('Guardar cambios', style: TextStyle(fontSize: 16)),
        ),
      ]),
    );
  }

  Widget _fieldLabel(String t) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)));
}

// ── Cambiar contraseña ────────────────────────────────────
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure1 = true, _obscure2 = true;

  @override
  void dispose() { _newCtrl.dispose(); _confirmCtrl.dispose(); super.dispose(); }

  Future<void> _change() async {
    if (_newCtrl.text != _confirmCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Las contraseñas no coinciden')));
      return;
    }
    if (_newCtrl.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mínimo 6 caracteres')));
      return;
    }
    setState(() => _loading = true);
    try {
      await context.read<AuthService>().changePassword(_newCtrl.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Contraseña actualizada'), backgroundColor: ZenitColors.success));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: ZenitColors.error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZenitColors.background,
      appBar: AppBar(title: const Text('Cambiar contraseña')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Nueva contraseña', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          controller: _newCtrl, obscureText: _obscure1,
          decoration: InputDecoration(
            hintText: 'Mínimo 6 caracteres',
            suffixIcon: IconButton(
              icon: Icon(_obscure1 ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              onPressed: () => setState(() => _obscure1 = !_obscure1),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Confirmar contraseña', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          controller: _confirmCtrl, obscureText: _obscure2,
          decoration: InputDecoration(
            hintText: 'Repite la nueva contraseña',
            suffixIcon: IconButton(
              icon: Icon(_obscure2 ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              onPressed: () => setState(() => _obscure2 = !_obscure2),
            ),
          ),
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: _loading ? null : _change,
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
          child: _loading
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text('Cambiar contraseña', style: TextStyle(fontSize: 16)),
        ),
      ]),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
    child: Text(title.toUpperCase(),
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
            color: ZenitColors.textTertiary, letterSpacing: 1)),
  );
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color? titleColor;
  final Color? iconColor;

  const _Tile({required this.icon, required this.title, this.subtitle,
    required this.onTap, this.titleColor, this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ZenitColors.surface,
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: iconColor ?? ZenitColors.textSecondary),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: titleColor)),
        subtitle: subtitle != null ? Text(subtitle!, style: const TextStyle(fontSize: 13)) : null,
        trailing: const Icon(Icons.chevron_right_rounded, color: ZenitColors.textTertiary),
      ),
    );
  }
}
