import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../models/user.dart';
import '../../services/auth_service.dart';
import '../../services/chat_service.dart';
import '../../theme/app_theme.dart';
import 'chat_screen.dart';
import 'package:timeago/timeago.dart' as timeago;

class ChatsListScreen extends StatelessWidget {
  const ChatsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    final userId = auth.currentUser?.id ?? '';

    return Scaffold(
      backgroundColor: ZenitColors.background,
      appBar: AppBar(
        title: const Text('Mensajes'),
        automaticallyImplyLeading: false,
      ),
      body: StreamBuilder<List<Chat>>(
        stream: context.read<ChatService>().watchUserChats(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final chats = snapshot.data ?? [];
          if (chats.isEmpty) {
            return const _EmptyChats();
          }
          return ListView.separated(
            itemCount: chats.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, color: ZenitColors.border, indent: 76),
            itemBuilder: (_, i) => _ChatTile(chat: chats[i], userId: userId),
          );
        },
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  final Chat chat;
  final String userId;

  const _ChatTile({required this.chat, required this.userId});

  @override
  Widget build(BuildContext context) {
    final isMe = chat.buyerId == userId;
    final otherName = isMe ? chat.sellerName : chat.buyerName;
    final otherPhoto = isMe ? chat.sellerPhotoUrl : chat.buyerPhotoUrl;
    final hasUnread = chat.unreadCount > 0 && !isMe;

    return ListTile(
      tileColor: ZenitColors.surface,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            chatId: chat.id,
            otherUserName: otherName,
            otherUserPhotoUrl: otherPhoto,
            productTitle: chat.productTitle,
            productPrice:
                '${chat.productPrice.toStringAsFixed(0)} ${chat.currency}',
            productImageUrl: chat.productImageUrl,
          ),
        ),
      ),
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: ZenitColors.primary.withOpacity(0.15),
            backgroundImage: otherPhoto != null
                ? CachedNetworkImageProvider(otherPhoto)
                : null,
            child: otherPhoto == null
                ? Text(
                    otherName.isNotEmpty ? otherName[0].toUpperCase() : '?',
                    style: const TextStyle(
                        color: ZenitColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 18),
                  )
                : null,
          ),
          if (hasUnread)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                    color: ZenitColors.primary, shape: BoxShape.circle),
              ),
            ),
        ],
      ),
      title: Text(otherName,
          style: TextStyle(
              fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w600,
              fontSize: 15)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            chat.productTitle,
            style: const TextStyle(
                color: ZenitColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            chat.lastMessage,
            style: TextStyle(
              color: hasUnread
                  ? ZenitColors.onBackground
                  : ZenitColors.textSecondary,
              fontWeight: hasUnread ? FontWeight.w600 : FontWeight.w400,
              fontSize: 13,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            timeago.format(chat.lastMessageAt, locale: 'es'),
            style: TextStyle(
              fontSize: 11,
              color: hasUnread ? ZenitColors.primary : ZenitColors.textTertiary,
              fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
          if (hasUnread) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                  color: ZenitColors.primary,
                  borderRadius: BorderRadius.circular(10)),
              child: Text('${chat.unreadCount}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700)),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyChats extends StatelessWidget {
  const _EmptyChats();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.chat_bubble_outline_rounded,
              size: 64, color: ZenitColors.textTertiary),
          const SizedBox(height: 16),
          const Text('Ningún mensaje aún',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text('Habla con vendedores desde cualquier producto',
              textAlign: TextAlign.center,
              style: TextStyle(color: ZenitColors.textSecondary)),
        ],
      ),
    );
  }
}
