import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../theme/app_theme.dart';
import 'home/home_screen.dart';
import 'categories/categories_screen.dart';
import 'publish/publish_screen.dart';
import 'chats/chats_list_screen.dart';
import 'profile/profile_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _currentIndex = 0;

  void _onTap(int index) {
    if (index == 2) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const PublishScreen()));
      return;
    }
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUserId ?? '';

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex > 2 ? _currentIndex - 1 : _currentIndex,
        children: const [
          HomeScreen(),
          CategoriesScreen(),
          ChatsListScreen(),
          ProfileScreen(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PublishScreen())),
        backgroundColor: ZenitColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _BottomBar(
        currentIndex: _currentIndex,
        onTap: _onTap,
        userId: userId,
      ),
    );
  }
}

class _BottomBar extends StatefulWidget {
  final int currentIndex;
  final void Function(int) onTap;
  final String userId;

  const _BottomBar({required this.currentIndex, required this.onTap, required this.userId});

  @override
  State<_BottomBar> createState() => _BottomBarState();
}

class _BottomBarState extends State<_BottomBar> {
  int _unread = 0;

  @override
  void initState() {
    super.initState();
    _loadUnread();
    // Escuchar cambios en chats via Supabase Realtime
    Supabase.instance.client
        .from('chats')
        .stream(primaryKey: ['id'])
        .listen((_) => _loadUnread());
  }

  Future<void> _loadUnread() async {
    if (widget.userId.isEmpty) return;
    final count = await context.read<ChatService>().getTotalUnread(widget.userId);
    if (mounted) setState(() => _unread = count);
  }

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      color: ZenitColors.surface,
      elevation: 12,
      child: SizedBox(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(icon: Icons.home_rounded, label: 'Inicio', index: 0, current: widget.currentIndex, onTap: widget.onTap),
            _NavItem(icon: Icons.grid_view_rounded, label: 'Categorías', index: 1, current: widget.currentIndex, onTap: widget.onTap),
            const SizedBox(width: 56),
            _NavItem(
              icon: Icons.chat_bubble_rounded,
              label: 'Chats',
              index: 3,
              current: widget.currentIndex,
              onTap: widget.onTap,
              badge: _unread > 0 ? _unread : null,
            ),
            _NavItem(icon: Icons.person_rounded, label: 'Cuenta', index: 4, current: widget.currentIndex, onTap: widget.onTap),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int current;
  final void Function(int) onTap;
  final int? badge;

  const _NavItem({
    required this.icon, required this.label, required this.index,
    required this.current, required this.onTap, this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = current == index;
    return InkWell(
      onTap: () => onTap(index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, color: isSelected ? ZenitColors.primary : ZenitColors.textTertiary, size: 24),
                if (badge != null)
                  Positioned(
                    top: -4, right: -6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(color: ZenitColors.error, shape: BoxShape.circle),
                      child: Text('$badge', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected ? ZenitColors.primary : ZenitColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
