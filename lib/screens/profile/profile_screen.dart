import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../models/user.dart';
import '../../services/auth_service.dart';
import '../../services/product_service.dart';
import '../../services/review_service.dart';
import '../../theme/app_theme.dart';
import '../product/product_detail_screen.dart';
import '../auth/login_screen.dart';
import '../settings/settings_screen.dart';
import '../settings/my_products_screen.dart';
import '../reviews/reviews_screen.dart';
import '../../widgets/product_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;
  ZenitUser? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _load();
  }

  Future<void> _load() async {
    final u = await context.read<AuthService>().getCurrentZenitUser();
    if (mounted) setState(() { _user = u; _loading = false; });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    if (auth.currentUser == null) return const _NotLoggedIn();
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final uid = auth.currentUser!.uid;

    return Scaffold(
      backgroundColor: ZenitColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          _buildHeader(uid),
          _buildTabBar(),
        ],
        body: TabBarView(
          controller: _tabs,
          children: [
            _ProductsTab(userId: uid),
            _ReviewsTab(userId: uid, userName: _user?.name ?? ''),
            _InfoTab(user: _user),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String uid) {
    final user = _user;
    return SliverAppBar(
      expandedHeight: 210,
      pinned: true,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          color: ZenitColors.primary,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 38,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        backgroundImage: user?.photoUrl != null ? CachedNetworkImageProvider(user!.photoUrl!) : null,
                        child: user?.photoUrl == null
                            ? Text(
                                user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : '?',
                                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800),
                              )
                            : null,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Expanded(
                                child: Text(user?.name ?? 'Usuario',
                                  style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800),
                                  overflow: TextOverflow.ellipsis),
                              ),
                              if (user?.isVerified == true) const Icon(Icons.verified_rounded, color: Colors.white, size: 18),
                            ]),
                            if (user?.location.isNotEmpty == true)
                              Row(children: [
                                const Icon(Icons.location_on_rounded, size: 13, color: Colors.white70),
                                const SizedBox(width: 3),
                                Text(user!.location, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                              ]),
                            const SizedBox(height: 6),
                            GestureDetector(
                              onTap: () => Navigator.push(context, MaterialPageRoute(
                                builder: (_) => ReviewsScreen(sellerId: uid, sellerName: user?.name ?? ''),
                              )),
                              child: Row(children: [
                                ...List.generate(5, (i) => Icon(
                                  i < (user?.rating ?? 0).round() ? Icons.star_rounded : Icons.star_outline_rounded,
                                  size: 15, color: ZenitColors.accent,
                                )),
                                const SizedBox(width: 5),
                                Text(
                                  '${user?.rating.toStringAsFixed(1) ?? '0.0'} (${user?.ratingCount ?? 0})',
                                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                              ]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatItem(value: '${user?.productCount ?? 0}', label: 'Productos'),
                      Container(width: 1, height: 30, color: Colors.white24),
                      _StatItem(value: '${user?.followerCount ?? 0}', label: 'Seguidores'),
                      Container(width: 1, height: 30, color: Colors.white24),
                      _StatItem(value: '${user?.salesCount ?? 0}', label: 'Ventas'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.inventory_2_outlined, color: Colors.white),
          tooltip: 'Mis productos',
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyProductsScreen())),
        ),
        IconButton(
          icon: const Icon(Icons.settings_rounded, color: Colors.white),
          tooltip: 'Ajustes',
          onPressed: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
            _load();
          },
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _TabBarDelegate(
        TabBar(
          controller: _tabs,
          labelColor: ZenitColors.primary,
          unselectedLabelColor: ZenitColors.textTertiary,
          indicatorColor: ZenitColors.primary,
          labelStyle: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700),
          tabs: const [Tab(text: 'Productos'), Tab(text: 'Reseñas'), Tab(text: 'Información')],
        ),
      ),
    );
  }
}

// ── Tabs ───────────────────────────────────────────────────

class _ProductsTab extends StatelessWidget {
  final String userId;
  const _ProductsTab({required this.userId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Product>>(
      stream: context.read<ProductService>().watchSellerProducts(userId),
      builder: (context, snapshot) {
        final products = snapshot.data ?? [];
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (products.isEmpty) {
          return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.storefront_outlined, size: 48, color: ZenitColors.textTertiary),
            const SizedBox(height: 12),
            const Text('Aún no has publicado productos'),
          ]));
        }
        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.72,
          ),
          itemCount: products.length,
          itemBuilder: (_, i) => ProductCard(
            product: products[i],
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: products[i]))),
          ),
        );
      },
    );
  }
}

class _ReviewsTab extends StatelessWidget {
  final String userId;
  final String userName;
  const _ReviewsTab({required this.userId, required this.userName});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: context.read<ReviewService>().watchSellerReviews(userId),
      builder: (context, snapshot) {
        final reviews = snapshot.data ?? [];
        if (reviews.isEmpty) {
          return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.star_outline_rounded, size: 48, color: ZenitColors.textTertiary),
            SizedBox(height: 12),
            Text('Sin reseñas todavía'),
          ]));
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => ReviewsScreen(sellerId: userId, sellerName: userName),
              )),
              icon: const Icon(Icons.open_in_new_rounded, size: 16),
              label: Text('Ver todas (${reviews.length})', style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            ...reviews.take(5).map((r) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ZenitColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ZenitColors.border),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(r.reviewerName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const Spacer(),
                  Row(children: List.generate(5, (i) => Icon(
                    i < r.rating.round() ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 13, color: ZenitColors.accent,
                  ))),
                ]),
                if (r.comment.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(r.comment, style: const TextStyle(color: ZenitColors.textSecondary, fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
              ]),
            )),
          ],
        );
      },
    );
  }
}

class _InfoTab extends StatelessWidget {
  final ZenitUser? user;
  const _InfoTab({this.user});

  @override
  Widget build(BuildContext context) {
    if (user == null) return const Center(child: Text('Sin información'));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (user!.bio?.isNotEmpty == true) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: ZenitColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: ZenitColors.border)),
            child: Text(user!.bio!, style: const TextStyle(color: ZenitColors.textSecondary, height: 1.6)),
          ),
          const SizedBox(height: 16),
        ],
        _InfoRow(icon: Icons.access_time_rounded, label: 'Tiempo de respuesta', value: user!.responseTime),
        _InfoRow(icon: Icons.calendar_today_rounded, label: 'Miembro desde', value: '${user!.createdAt.month}/${user!.createdAt.year}'),
        if (user!.isBusiness)
          const _InfoRow(icon: Icons.store_rounded, label: 'Tipo de cuenta', value: 'Negocio'),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        Icon(icon, color: ZenitColors.primary, size: 20),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(color: ZenitColors.textSecondary, fontSize: 14)),
        const Spacer(),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      ]),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value, label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
    Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
  ]);
}

class _NotLoggedIn extends StatelessWidget {
  const _NotLoggedIn();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.person_outline_rounded, size: 72, color: ZenitColors.textTertiary),
        const SizedBox(height: 16),
        const Text('Inicia sesión para ver tu perfil', style: TextStyle(fontSize: 16)),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
          child: const Text('Iniciar sesión'),
        ),
      ])),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _TabBarDelegate(this.tabBar);

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) =>
      Container(color: ZenitColors.surface, child: tabBar);

  @override double get maxExtent => 48;
  @override double get minExtent => 48;
  @override bool shouldRebuild(covariant SliverPersistentHeaderDelegate old) => false;
}
