import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../services/auth_service.dart';
import '../../services/product_service.dart';
import '../../theme/app_theme.dart';
import '../product/product_detail_screen.dart';

class MyProductsScreen extends StatelessWidget {
  const MyProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthService>().currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: ZenitColors.background,
      appBar: AppBar(title: const Text('Mis productos')),
      body: StreamBuilder<List<Product>>(
        stream: context.read<ProductService>().watchSellerProducts(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final products = snapshot.data ?? [];
          if (products.isEmpty) return const _Empty();

          final available = products.where((p) => p.status == ProductStatus.available).toList();
          final reserved = products.where((p) => p.status == ProductStatus.reserved).toList();
          final sold = products.where((p) => p.status == ProductStatus.sold).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Stats
              Row(children: [
                _StatCard(value: available.length, label: 'Activos', color: ZenitColors.available),
                const SizedBox(width: 10),
                _StatCard(value: reserved.length, label: 'Reservados', color: ZenitColors.reserved),
                const SizedBox(width: 10),
                _StatCard(value: sold.length, label: 'Vendidos', color: ZenitColors.sold),
              ]),
              const SizedBox(height: 20),
              if (available.isNotEmpty) ...[
                _GroupHeader('Disponibles', available.length, ZenitColors.available),
                ...available.map((p) => _Tile(product: p)),
                const SizedBox(height: 16),
              ],
              if (reserved.isNotEmpty) ...[
                _GroupHeader('Reservados', reserved.length, ZenitColors.reserved),
                ...reserved.map((p) => _Tile(product: p)),
                const SizedBox(height: 16),
              ],
              if (sold.isNotEmpty) ...[
                _GroupHeader('Vendidos', sold.length, ZenitColors.sold),
                ...sold.map((p) => _Tile(product: p)),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final int value;
  final String label;
  final Color color;
  const _StatCard({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(children: [
          Text('$value', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color)),
          Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _GroupHeader(this.label, this.count, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
          child: Text('$count', style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}

class _Tile extends StatelessWidget {
  final Product product;
  const _Tile({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: ZenitColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ZenitColors.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product))),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: product.imageUrls.isNotEmpty
              ? Image.network(product.imageUrls.first, width: 56, height: 56, fit: BoxFit.cover)
              : Container(width: 56, height: 56, color: ZenitColors.surfaceVariant,
                  child: const Icon(Icons.image_outlined, color: ZenitColors.textTertiary)),
        ),
        title: Text(product.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(product.formattedPrice, style: const TextStyle(color: ZenitColors.primary, fontWeight: FontWeight.w800)),
          Text('${product.views} vistas', style: const TextStyle(fontSize: 11, color: ZenitColors.textTertiary)),
        ]),
        trailing: _ActionMenu(product: product),
      ),
    );
  }
}

class _ActionMenu extends StatelessWidget {
  final Product product;
  const _ActionMenu({required this.product});

  void _handleAction(BuildContext context, String action) async {
    final svc = context.read<ProductService>();
    if (action == 'delete') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('¿Eliminar producto?'),
          content: const Text('Esta acción no se puede deshacer.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: ZenitColors.error),
              child: const Text('Eliminar'),
            ),
          ],
        ),
      );
      if (ok == true) await svc.deleteProduct(product.id, product.sellerId);
      return;
    }
    final status = action == 'available' ? ProductStatus.available
        : action == 'reserved' ? ProductStatus.reserved
        : ProductStatus.sold;
    await svc.updateStatus(product.id, status);
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert_rounded, color: ZenitColors.textSecondary),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (v) => _handleAction(context, v),
      itemBuilder: (_) => [
        if (product.status != ProductStatus.available)
          const PopupMenuItem(value: 'available', child: _MRow(icon: Icons.check_circle_outline_rounded, label: 'Marcar disponible', color: ZenitColors.available)),
        if (product.status != ProductStatus.reserved)
          const PopupMenuItem(value: 'reserved', child: _MRow(icon: Icons.pause_circle_outline_rounded, label: 'Marcar reservado', color: ZenitColors.reserved)),
        if (product.status != ProductStatus.sold)
          const PopupMenuItem(value: 'sold', child: _MRow(icon: Icons.sell_outlined, label: 'Marcar vendido', color: ZenitColors.sold)),
        const PopupMenuDivider(),
        const PopupMenuItem(value: 'delete', child: _MRow(icon: Icons.delete_outline_rounded, label: 'Eliminar', color: ZenitColors.error)),
      ],
    );
  }
}

class _MRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _MRow({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 10),
      Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
    ]);
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.inventory_2_outlined, size: 64, color: ZenitColors.textTertiary),
      SizedBox(height: 16),
      Text('Aún no has publicado nada', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      SizedBox(height: 8),
      Text('Toca el + para publicar tu primer producto', style: TextStyle(color: ZenitColors.textSecondary)),
    ]));
  }
}
