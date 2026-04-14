import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../models/review.dart';
import '../../services/auth_service.dart';
import '../../services/review_service.dart';
import '../../theme/app_theme.dart';
import 'package:timeago/timeago.dart' as timeago;

class ReviewsScreen extends StatelessWidget {
  final String sellerId;
  final String sellerName;
  final bool canReview;

  const ReviewsScreen({
    super.key,
    required this.sellerId,
    required this.sellerName,
    this.canReview = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZenitColors.background,
      appBar: AppBar(
        title: Text('Reseñas de $sellerName'),
        actions: [
          if (canReview)
            TextButton.icon(
              onPressed: () => _showAddReview(context),
              icon: const Icon(Icons.star_rounded, color: Colors.white, size: 18),
              label: const Text('Valorar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
      body: StreamBuilder<List<Review>>(
        stream: context.read<ReviewService>().watchSellerReviews(sellerId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final reviews = snapshot.data ?? [];
          if (reviews.isEmpty) {
            return _EmptyReviews(
              canReview: canReview,
              onAdd: () => _showAddReview(context),
            );
          }

          // Calcular promedio
          final avg = reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;
          final dist = List.generate(5, (i) {
            final star = 5 - i;
            return reviews.where((r) => r.rating.round() == star).length;
          });

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _RatingSummary(avg: avg, total: reviews.length, distribution: dist),
              const SizedBox(height: 20),
              if (canReview)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: OutlinedButton.icon(
                    onPressed: () => _showAddReview(context),
                    icon: const Icon(Icons.rate_review_rounded),
                    label: const Text('Escribir una reseña'),
                  ),
                ),
              ...reviews.map((r) => _ReviewCard(review: r)),
            ],
          );
        },
      ),
    );
  }

  void _showAddReview(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddReviewSheet(
        sellerId: sellerId,
        sellerName: sellerName,
      ),
    );
  }
}

class _RatingSummary extends StatelessWidget {
  final double avg;
  final int total;
  final List<int> distribution; // [5★, 4★, 3★, 2★, 1★]

  const _RatingSummary({required this.avg, required this.total, required this.distribution});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ZenitColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ZenitColors.border),
      ),
      child: Row(
        children: [
          // Promedio grande
          Column(
            children: [
              Text(
                avg.toStringAsFixed(1),
                style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w900, color: ZenitColors.primary, height: 1),
              ),
              _StarRow(rating: avg, size: 18),
              const SizedBox(height: 4),
              Text('$total reseñas', style: const TextStyle(color: ZenitColors.textSecondary, fontSize: 13)),
            ],
          ),
          const SizedBox(width: 24),
          // Barras distribución
          Expanded(
            child: Column(
              children: List.generate(5, (i) {
                final star = 5 - i;
                final count = distribution[i];
                final pct = total > 0 ? count / total : 0.0;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text('$star', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      const Icon(Icons.star_rounded, size: 12, color: ZenitColors.accent),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: pct,
                            backgroundColor: ZenitColors.border,
                            valueColor: const AlwaysStoppedAnimation(ZenitColors.accent),
                            minHeight: 8,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 20,
                        child: Text('$count', style: const TextStyle(fontSize: 11, color: ZenitColors.textTertiary)),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Review review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ZenitColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ZenitColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: ZenitColors.primary.withOpacity(0.15),
                backgroundImage: review.reviewerPhotoUrl != null
                    ? CachedNetworkImageProvider(review.reviewerPhotoUrl!)
                    : null,
                child: review.reviewerPhotoUrl == null
                    ? Text(
                        review.reviewerName.isNotEmpty ? review.reviewerName[0].toUpperCase() : '?',
                        style: const TextStyle(color: ZenitColors.primary, fontWeight: FontWeight.w700, fontSize: 14),
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.reviewerName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    _StarRow(rating: review.rating, size: 14),
                  ],
                ),
              ),
              Text(
                timeago.format(review.createdAt, locale: 'es'),
                style: const TextStyle(fontSize: 11, color: ZenitColors.textTertiary),
              ),
            ],
          ),
          if (review.comment.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(review.comment, style: const TextStyle(color: ZenitColors.textSecondary, height: 1.5)),
          ],
          if (review.productTitle != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: ZenitColors.surfaceVariant,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Sobre: ${review.productTitle}',
                style: const TextStyle(fontSize: 11, color: ZenitColors.textTertiary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  final double rating;
  final double size;
  const _StarRow({required this.rating, required this.size});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) => Icon(
        i < rating.round() ? Icons.star_rounded : Icons.star_outline_rounded,
        size: size,
        color: ZenitColors.accent,
      )),
    );
  }
}

class _EmptyReviews extends StatelessWidget {
  final bool canReview;
  final VoidCallback onAdd;
  const _EmptyReviews({required this.canReview, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.star_outline_rounded, size: 64, color: ZenitColors.textTertiary),
          const SizedBox(height: 16),
          const Text('Sin reseñas todavía', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text('Sé el primero en valorar a este vendedor', style: TextStyle(color: ZenitColors.textSecondary)),
          if (canReview) ...[
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.rate_review_rounded),
              label: const Text('Escribir reseña'),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Formulario de nueva reseña ─────────────────────────────
class AddReviewSheet extends StatefulWidget {
  final String sellerId;
  final String sellerName;

  const AddReviewSheet({super.key, required this.sellerId, required this.sellerName});

  @override
  State<AddReviewSheet> createState() => _AddReviewSheetState();
}

class _AddReviewSheetState extends State<AddReviewSheet> {
  double _rating = 5;
  final _commentCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_commentCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe un comentario')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final auth = context.read<AuthService>();
      final user = auth.currentUser!;
      final zenitUser = await auth.getCurrentZenitUser();

      await context.read<ReviewService>().addReview(
        reviewerId: user.uid,
        reviewerName: zenitUser?.name ?? user.displayName ?? 'Usuario',
        reviewerPhotoUrl: zenitUser?.photoUrl ?? user.photoURL,
        sellerId: widget.sellerId,
        rating: _rating,
        comment: _commentCtrl.text.trim(),
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Reseña publicada!'), backgroundColor: ZenitColors.success),
        );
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
    return Container(
      decoration: const BoxDecoration(
        color: ZenitColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: ZenitColors.border, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          Text('Valorar a ${widget.sellerName}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          // Estrellas interactivas
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                return GestureDetector(
                  onTap: () => setState(() => _rating = (i + 1).toDouble()),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(
                      i < _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: 44,
                      color: i < _rating ? ZenitColors.accent : ZenitColors.border,
                    ),
                  ),
                );
              }),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 20),
              child: Text(
                _rating == 5 ? '¡Excelente!' : _rating == 4 ? 'Muy bueno' : _rating == 3 ? 'Regular' : _rating == 2 ? 'Malo' : 'Muy malo',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _rating >= 4 ? ZenitColors.success : _rating == 3 ? ZenitColors.warning : ZenitColors.error,
                ),
              ),
            ),
          ),
          // Comentario
          TextField(
            controller: _commentCtrl,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Cuéntanos tu experiencia con este vendedor...',
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _submit,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              child: _loading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Publicar reseña', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
