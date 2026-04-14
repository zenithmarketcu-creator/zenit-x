import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';

import 'config/supabase_config.dart';
import 'theme/app_theme.dart';
import 'services/auth_service.dart';
import 'services/product_service.dart';
import 'services/chat_service.dart';
import 'services/review_service.dart';
import 'services/favorites_service.dart';
import 'services/storage_service.dart';
import 'screens/root_screen.dart';
import 'screens/auth/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
    // Habilita Realtime para mensajes y feed en tiempo real
    realtimeClientOptions: const RealtimeClientOptions(
      logLevel: RealtimeLogLevel.info,
    ),
  );

  runApp(const ZenitApp());
}

class ZenitApp extends StatelessWidget {
  const ZenitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => AuthService()),
        Provider(create: (_) => ProductService()),
        Provider(create: (_) => ChatService()),
        Provider(create: (_) => ReviewService()),
        Provider(create: (_) => FavoritesService()),
        Provider(create: (_) => StorageService()),
      ],
      child: MaterialApp(
        title: 'Zenit',
        theme: ZenitTheme.light,
        debugShowCheckedModeBanner: false,
        home: const _SplashEntry(),
      ),
    );
  }
}

class _SplashEntry extends StatelessWidget {
  const _SplashEntry();

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    return StreamBuilder<AuthState>(
      stream: auth.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _Splash();
        }
        final session = snapshot.data?.session;
        if (session != null) return const RootScreen();
        return const LoginScreen();
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: ZenitColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Z',
              style: TextStyle(
                color: Colors.white,
                fontSize: 72,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'ZENIT',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 18,
                letterSpacing: 5,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 48),
            CircularProgressIndicator(color: Colors.white54, strokeWidth: 2),
          ],
        ),
      ),
    );
  }
}
