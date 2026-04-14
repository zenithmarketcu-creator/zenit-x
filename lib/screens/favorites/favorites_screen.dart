import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../services/auth_service.dart';
import '../../services/favorites_service.dart';
import '../../theme/app_theme.dart';
import '../product/product_detail_screen.dart';
import '../../widgets/product_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthService>().currentUserId ?? '';

    return Scaffold(
      backgroundColor: ZenitColors.background,
      appBar: AppBar(title: const Text('Guardados'), automaticallyImplyLeading: false),
      body: FutureBuilder<List<Product>>(
        future: context.read<FavoritesService>().getFavoriteProducts(uid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final products = snap.data ?? [];
          if (products.isEmpty) {
            return const Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bookmark_outline_rounded, size: 64, color: ZenitColors.textTertiary),
                SizedBox(height: 16),
                Text('Sin guardados', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                SizedBox(height: 8),
                Text('Guarda productos para verlos después',
                    style: TextStyle(color: ZenitColors.textSecondary)),
              ],
            ));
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
      ),
    );
  }
}
