import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../models/user.dart';
import '../../services/auth_service.dart';
import '../../services/product_service.dart';
import '../../theme/app_theme.dart';
import '../product/product_detail_screen.dart';
import '../../widgets/product_card.dart';

class SellerProfileScreen extends StatefulWidget {
  final String sellerId;
  const SellerProfileScreen({super.key, required this.sellerId});

  @override
  State<SellerProfileScreen> createState() => _SellerProfileScreenState();
}

class _SellerProfileScreenState extends State<SellerProfileScreen> {
  ZenitUser? _seller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSeller();
  }

  Future<void> _loadSeller() async {
    final user = await context.read<AuthService>().getUserById(widget.sellerId);
    if (mounted) setState(() { _seller = user; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      backgroundColor: ZenitColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [_buildHeader(_seller)],
        body: _ProductsGrid(sellerId: widget.sellerId),
      ),
    );
  }

  Widget _buildHeader(ZenitUser? seller) {
    return SliverAppBar(
      expandedHeight: 240,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          color: ZenitColors.primary,
          padding: const EdgeInsets.fromLTRB(20, 80, 20, 20),
          child: Row(children: [
            CircleAvatar(
              radius: 42,
              backgroundColor: Colors.white.withOpacity(0.2),
              backgroundImage: seller?.photoUrl != null
                  ? CachedNetworkImageProvider(seller!.photoUrl!) : null,
              child: seller?.photoUrl == null
                  ? Text(
                      seller?.name.isNotEmpty == true ? seller!.name[0].toUpperCase() : '?',
                      style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800))
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(child: Text(seller?.name ?? 'Vendedor',
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                        overflow: TextOverflow.ellipsis)),
                    if (seller?.isVerified == true)
                      const Icon(Icons.verified_rounded, color: Colors.white, size: 18),
                  ]),
                  const SizedBox(height: 4),
                  Row(children: [
                    ...List.generate(5, (i) => Icon(Icons.star_rounded, size: 15,
                        color: i < (seller?.rating ?? 0).round() ? ZenitColors.accent : Colors.white30)),
                    const SizedBox(width: 6),
                    Text('${seller?.rating.toStringAsFixed(1) ?? '0.0'} (${seller?.ratingCount ?? 0})',
                        style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    _Stat(value: '${seller?.productCount ?? 0}', label: 'productos'),
                    const SizedBox(width: 16),
                    _Stat(value: '${seller?.followerCount ?? 0}', label: 'seguidores'),
                    const SizedBox(width: 16),
                    _Stat(value: '${seller?.salesCount ?? 0}', label: 'ventas'),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.access_time_rounded, size: 13, color: Colors.white70),
                    const SizedBox(width: 4),
                    Expanded(child: Text(seller?.responseTime ?? 'Responde en minutos',
                        style: const TextStyle(color: Colors.white70, fontSize: 12))),
                  ]),
                ],
              ),
            ),
          ]),
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.person_add_outlined, color: Colors.white, size: 18),
          label: const Text('Seguir', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String value, label;
  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
    ],
  );
}

class _ProductsGrid extends StatelessWidget {
  final String sellerId;
  const _ProductsGrid({required this.sellerId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Product>>(
      stream: context.read<ProductService>().watchSellerProducts(sellerId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final products = snapshot.data ?? [];
        if (products.isEmpty) {
          return const Center(child: Text('Este vendedor no tiene productos aún'));
        }
        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.72),
          itemCount: products.length,
          itemBuilder: (_, i) => ProductCard(
            product: products[i],
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => ProductDetailScreen(product: products[i]))),
          ),
        );
      },
    );
  }
}
