# 🛒 ZENIT — Marketplace Social (Supabase Edition)

> Stack: **Flutter + Supabase** · Auth Email/Password + Google · Storage Supabase · Realtime PostgreSQL

---

## ✅ Arquitectura

```
Flutter App
  ├── Supabase Auth    (email/password + Google OAuth)
  ├── Supabase DB      (PostgreSQL con RLS)
  ├── Supabase Storage (imágenes productos + avatares)
  └── Supabase Realtime (chat + feed en tiempo real)
```

---

## 🚀 Setup en 6 pasos

### 1. Crear proyecto en Supabase
1. Ve a https://supabase.com → New project
2. Nombre: `zenit-marketplace`
3. Región: más cercana (Miami o São Paulo)

### 2. Ejecutar el schema SQL
1. Dashboard → **SQL Editor** → **New query**
2. Pega el contenido de `supabase_schema.sql`
3. Click **Run** — crea tablas, RLS, funciones y buckets

### 3. Configurar autenticación

**Email/Password:** ya activo por defecto.
Puedes desactivar "Confirm email" en desarrollo: Authentication → Settings.

**Google OAuth:**
1. https://console.cloud.google.com → Credentials → OAuth 2.0 Client ID
2. Tipo: Web application
3. Redirect URI: `https://TU-ID.supabase.co/auth/v1/callback`
4. Supabase → Authentication → Providers → Google → pega Client ID y Secret
5. En `lib/services/auth_service.dart` reemplaza `TU_GOOGLE_WEB_CLIENT_ID`

### 4. Configurar credenciales
Dashboard → Settings → API → copia Project URL y anon key:

```dart
// lib/config/supabase_config.dart
class SupabaseConfig {
  static const String url     = 'https://XXXX.supabase.co';
  static const String anonKey = 'eyJhbGci...';
}
```

### 5. Instalar y correr
```bash
flutter pub get
flutter run
```

### 6. Android — Google Sign-In
Genera SHA-1 y agrégalo en Google Cloud Console:
```bash
cd android && ./gradlew signingReport
```
minSdkVersion debe ser 21 en `android/app/build.gradle`.

---

## 🗄️ Base de datos

| Tabla | Descripción |
|-------|-------------|
| `users` | Perfiles (extiende auth.users) |
| `products` | Publicaciones del marketplace |
| `chats` | Conversaciones |
| `messages` | Mensajes en tiempo real |
| `reviews` | Valoraciones con estrellas |
| `favorites` | Productos guardados |

### RPC Functions incluidas
| Función | Descripción |
|---------|-------------|
| `increment_product_views(pid)` | +1 vista |
| `increment_product_count(uid)` | +1 producto al vendedor |
| `decrement_product_count(uid)` | -1 producto al vendedor |
| `increment_chat_unread(cid)` | +1 no leído |
| `recalculate_seller_rating(sid)` | Recalcula rating promedio |

---

## 📦 Stack completo

```yaml
supabase_flutter: ^2.5.6   # Todo Supabase
google_sign_in: ^6.2.1     # Google OAuth
provider: ^6.1.1
cached_network_image: ^3.3.1
image_picker: ^1.0.7
timeago: ^3.6.0
uuid: ^4.3.3
path: ^1.9.0
```

---

## 🔑 Checklist antes de producción

- [ ] Reemplazar `TU_SUPABASE_URL` en `supabase_config.dart`
- [ ] Reemplazar `TU_SUPABASE_ANON_KEY` en `supabase_config.dart`
- [ ] Reemplazar `TU_GOOGLE_WEB_CLIENT_ID` en `auth_service.dart`
- [ ] Ejecutar `supabase_schema.sql` en Supabase SQL Editor
- [ ] Agregar SHA-1 de release en Google Cloud Console
- [ ] Desactivar debug banner (`debugShowCheckedModeBanner: false` ✓)

---

© Zenit 2025
