import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../home/home_screen.dart' show kCategories;
import '../product/product_detail_screen.dart';
import '../../models/product.dart';
import 'package:provider/provider.dart';
import '../../services/product_service.dart';
import '../../widgets/product_card.dart';

const kCategoryIcons = {
  'Electrónica': Icons.devices_rounded,
  'Hogar': Icons.home_rounded,
  'Moda': Icons.checkroom_rounded,
  'Comida': Icons.restaurant_rounded,
  'Vehículos': Icons.directions_car_rounded,
  'Servicios': Icons.miscellaneous_services_rounded,
  'Otros': Icons.category_rounded,
};

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZenitColors.background,
      appBar: AppBar(
        title: const Text('Categorías'),
        automaticallyImplyLeading: false,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.3,
        ),
        itemCount: kCategories.length - 1, // skip 'Todos'
        itemBuilder: (_, i) {
          final cat = kCategories[i + 1];
          final icon = kCategoryIcons[cat] ?? Icons.category_rounded;
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => CategoryProductsScreen(category: cat)),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: ZenitColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: ZenitColors.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ZenitColors.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: ZenitColors.primary, size: 28),
                  ),
                  const SizedBox(height: 10),
                  Text(cat, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class CategoryProductsScreen extends StatelessWidget {
  final String category;
  const CategoryProductsScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZenitColors.background,
      appBar: AppBar(title: Text(category)),
      body: FutureBuilder<List<Product>>(
        future: context.read<ProductService>().getFeedProducts(category: category),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final products = snapshot.data ?? [];
          if (products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_off_rounded, size: 48, color: ZenitColors.textTertiary),
                  const SizedBox(height: 12),
                  Text('Sin productos en $category', style: const TextStyle(color: ZenitColors.textSecondary)),
                ],
              ),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.72,
            ),
            itemCount: products.length,
            itemBuilder: (_, i) => ProductCard(
              product: products[i],
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProductDetailScreen(product: products[i])),
              ),
            ),
          );
        },
      ),
    );
  }
}
