import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../services/auth_service.dart';
import '../../services/product_service.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';
import '../home/home_screen.dart' show kCategories, kLocations;

class PublishScreen extends StatefulWidget {
  const PublishScreen({super.key});

  @override
  State<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends State<PublishScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String _category = 'Electrónica';
  String _location = 'La Habana';
  ProductCondition _condition = ProductCondition.used;
  bool _hasDelivery = false;
  List<File> _images = [];
  bool _loading = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(imageQuality: 75, limit: 4);
    if (picked.isNotEmpty) {
      setState(() => _images = picked.map((x) => File(x.path)).toList());
    }
  }

  Future<void> _takePicture() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.camera, imageQuality: 75);
    if (picked != null && _images.length < 4) {
      setState(() => _images.add(File(picked.path)));
    }
  }

  Future<void> _publish() async {
    if (!_formKey.currentState!.validate()) return;
    if (_images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agrega al menos una foto')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final auth = context.read<AuthService>();
      final uid = auth.currentUserId;
      if (uid == null) throw Exception('No autenticado');
      final zenitUser = await auth.getCurrentZenitUser();

      await context.read<ProductService>().publishProduct(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        price: double.parse(_priceCtrl.text.replaceAll(',', '.')),
        category: _category,
        sellerId: uid,
        sellerName: zenitUser?.name ?? 'Vendedor',
        sellerPhotoUrl: zenitUser?.photoUrl,
        sellerRating: zenitUser?.rating ?? 0,
        location: _location,
        hasDelivery: _hasDelivery,
        condition: _condition,
        images: _images,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Producto publicado! 🎉'), backgroundColor: ZenitColors.success),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: ZenitColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZenitColors.background,
      appBar: AppBar(
        title: const Text('Publicar producto'),
        actions: [
          TextButton(
            onPressed: _loading ? null : () {
              _titleCtrl.clear(); _priceCtrl.clear(); _descCtrl.clear();
              setState(() => _images = []);
            },
            child: const Text('Limpiar', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildPhotoSection(),
            const SizedBox(height: 20),
            _label('Título'),
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(hintText: 'Ej: iPhone 13, Cama matrimonial...'),
              validator: (v) => v?.trim().isEmpty == true ? 'Obligatorio' : null,
            ),
            const SizedBox(height: 14),
            _label('Estado'),
            Row(children: [
              _ConditionBtn(label: 'Nuevo', selected: _condition == ProductCondition.newItem,
                  onTap: () => setState(() => _condition = ProductCondition.newItem)),
              const SizedBox(width: 12),
              _ConditionBtn(label: 'Usado', selected: _condition == ProductCondition.used,
                  onTap: () => setState(() => _condition = ProductCondition.used)),
            ]),
            const SizedBox(height: 14),
            _label('Precio (CUP)'),
            TextFormField(
              controller: _priceCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(hintText: '0', suffixText: 'CUP'),
              validator: (v) {
                if (v?.trim().isEmpty == true) return 'Obligatorio';
                if (double.tryParse(v!.replaceAll(',', '.')) == null) return 'Precio inválido';
                return null;
              },
            ),
            const SizedBox(height: 14),
            _label('Categoría'),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(),
              items: kCategories.where((c) => c != 'Todos')
                  .map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _category = v ?? _category),
            ),
            const SizedBox(height: 14),
            _label('Ubicación'),
            DropdownButtonFormField<String>(
              value: _location,
              decoration: const InputDecoration(),
              items: kLocations.where((l) => l != 'Todo Cuba')
                  .map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
              onChanged: (v) => setState(() => _location = v ?? _location),
            ),
            const SizedBox(height: 14),
            _label('Descripción'),
            TextFormField(
              controller: _descCtrl,
              maxLines: 4,
              decoration: const InputDecoration(hintText: 'Describe el producto...'),
              validator: (v) => v?.trim().isEmpty == true ? 'Obligatorio' : null,
            ),
            const SizedBox(height: 14),
            // Delivery toggle
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: ZenitColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ZenitColors.border),
              ),
              child: Row(children: [
                const Icon(Icons.local_shipping_rounded, color: ZenitColors.textSecondary),
                const SizedBox(width: 12),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Entrega a domicilio', style: TextStyle(fontWeight: FontWeight.w600)),
                  Text('Ofrezco enviar el producto', style: TextStyle(color: ZenitColors.textSecondary, fontSize: 12)),
                ])),
                Switch(value: _hasDelivery, activeColor: ZenitColors.primary,
                    onChanged: (v) => setState(() => _hasDelivery = v)),
              ]),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _loading ? null : _publish,
              style: ElevatedButton.styleFrom(
                backgroundColor: ZenitColors.accent,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _loading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Publicar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
  );

  Widget _buildPhotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Fotos (máx. 4)'),
        SizedBox(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _PhotoAddBtn(icon: Icons.add_photo_alternate_rounded, label: 'Galería', onTap: _pickImages),
              const SizedBox(width: 10),
              _PhotoAddBtn(icon: Icons.camera_alt_rounded, label: 'Cámara', onTap: _takePicture),
              const SizedBox(width: 10),
              ..._images.asMap().entries.map((e) => Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Stack(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(e.value, width: 90, height: 90, fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 4, right: 4,
                    child: GestureDetector(
                      onTap: () => setState(() => _images.removeAt(e.key)),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                        child: const Icon(Icons.close_rounded, size: 13, color: Colors.white),
                      ),
                    ),
                  ),
                ]),
              )),
            ],
          ),
        ),
      ],
    );
  }
}

class _PhotoAddBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _PhotoAddBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 90, height: 90,
        decoration: BoxDecoration(
          color: ZenitColors.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: ZenitColors.primary.withOpacity(0.4), width: 1.5),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: ZenitColors.primary, size: 26),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 11, color: ZenitColors.primary, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}

class _ConditionBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ConditionBtn({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? ZenitColors.primary : ZenitColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? ZenitColors.primary : ZenitColors.border),
        ),
        child: Row(children: [
          Container(
            width: 16, height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: selected ? Colors.white : ZenitColors.textTertiary, width: 2),
            ),
            child: selected ? Container(margin: const EdgeInsets.all(2),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)) : null,
          ),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(fontWeight: FontWeight.w700,
              color: selected ? Colors.white : ZenitColors.textSecondary)),
        ]),
      ),
    );
  }
}
