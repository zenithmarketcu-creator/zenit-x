import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../services/auth_service.dart';
import '../../services/chat_service.dart';
import '../../services/product_service.dart';
import '../../theme/app_theme.dart';
import '../chats/chat_screen.dart';
import '../profile/seller_profile_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _currentImage = 0;

  @override
  void initState() {
    super.initState();
    context.read<ProductService>().incrementViews(widget.product.id);
  }

  Future<void> _openChat() async {
    final auth = context.read<AuthService>();
    final user = auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes iniciar sesión para chatear')),
      );
      return;
    }

    // CORRECCIÓN: .id para compatibilidad con Supabase
    if (user.id == widget.product.sellerId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No puedes chatear contigo mismo')),
      );
      return;
    }

    final chatService = context.read<ChatService>();
    final chatId = await chatService.getOrCreateChat(
      productId: widget.product.id,
      productTitle: widget.product.title,
      productImageUrl: widget.product.imageUrls.isNotEmpty
          ? widget.product.imageUrls.first
          : null,
      productPrice: widget.product.price,
      currency: widget.product.currency,
      buyerId: user.id, // CORRECCIÓN: .id en lugar de .uid
      buyerName: user.displayName ?? 'Usuario',
      buyerPhotoUrl: user.photoURL,
      sellerId: widget.product.sellerId,
      sellerName: widget.product.sellerName,
      sellerPhotoUrl: widget.product.sellerPhotoUrl,
    );

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            chatId: chatId,
            otherUserName: widget.product.sellerName,
            otherUserPhotoUrl: widget.product.sellerPhotoUrl,
            productTitle: widget.product.title,
            productPrice: widget.product.formattedPrice,
            productImageUrl: widget.product.imageUrls.isNotEmpty
                ? widget.product.imageUrls.first
                : null,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      backgroundColor: ZenitColors.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(p),
          SliverToBoxAdapter(child: _buildContent(p)),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(p),
    );
  }

  Widget _buildSliverAppBar(Product p) {
    return SliverAppBar(
      expandedHeight: 320,
      pinned: true,
      backgroundColor: ZenitColors.primary,
      foregroundColor: Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (p.imageUrls.isNotEmpty)
              PageView.builder(
                itemCount: p.imageUrls.length,
                onPageChanged: (i) => setState(() => _currentImage = i),
                itemBuilder: (_, i) => CachedNetworkImage(
                  imageUrl: p.imageUrls[i],
                  fit: BoxFit.cover,
                ),
              )
            else
              Container(color: ZenitColors.surfaceVariant),
            if (p.imageUrls.length > 1)
              Positioned(
                bottom: 16,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    p.imageUrls.length,
                    (i) => Container(
                      width: _currentImage == i ? 20 : 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: _currentImage == i
                            ? ZenitColors.primary
                            : Colors.white60,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(Product p) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.formattedPrice,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: ZenitColors.primary,
                      ),
                    ),
                    Text(
                      p.title,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              _StatusChip(status: p.status),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _InfoChip(icon: Icons.location_on_rounded, label: p.location),
              _InfoChip(icon: Icons.category_rounded, label: p.category),
              _InfoChip(
                icon: Icons.fiber_new_rounded,
                label:
                    p.condition == ProductCondition.newItem ? 'Nuevo' : 'Usado',
              ),
              if (p.hasDelivery)
                _InfoChip(
                    icon: Icons.local_shipping_rounded,
                    label: 'Con envío',
                    highlight: true),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Descripción',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(p.description,
              style: const TextStyle(
                  color: ZenitColors.textSecondary, height: 1.6)),
          const SizedBox(height: 20),
          _SellerCard(product: p),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildBottomBar(Product p) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: const BoxDecoration(
        color: ZenitColors.surface,
        border: Border(top: BorderSide(color: ZenitColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: ElevatedButton.icon(
              onPressed: p.status == ProductStatus.sold ? null : _openChat,
              icon: const Icon(Icons.chat_bubble_rounded),
              label: const Text('Hablar'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.bookmark_outline_rounded),
              label: const Text('Guardar'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Sub-widgets auxiliares (StatusChip, InfoChip, SellerCard) se mantienen igual 
// ya que usan product.sellerId directamente, lo cual es correcto.