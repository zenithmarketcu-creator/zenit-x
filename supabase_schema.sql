-- ═══════════════════════════════════════════════════════════════
--  ZENIT — Schema completo para Supabase
--  Ejecuta esto en: Supabase Dashboard → SQL Editor → New query
-- ═══════════════════════════════════════════════════════════════

-- ── EXTENSIONES ───────────────────────────────────────────────
create extension if not exists "uuid-ossp";

-- ── TABLA: users ─────────────────────────────────────────────
create table if not exists public.users (
  id              uuid primary key references auth.users(id) on delete cascade,
  name            text not null default '',
  photo_url       text,
  bio             text,
  location        text not null default '',
  rating          numeric(3,1) not null default 0,
  rating_count    int not null default 0,
  product_count   int not null default 0,
  follower_count  int not null default 0,
  sales_count     int not null default 0,
  response_time   text not null default 'Responde en minutos',
  is_verified     boolean not null default false,
  is_business     boolean not null default false,
  created_at      timestamptz not null default now()
);

-- ── TABLA: products ───────────────────────────────────────────
create table if not exists public.products (
  id              uuid primary key default uuid_generate_v4(),
  title           text not null,
  description     text not null default '',
  price           numeric(12,2) not null default 0,
  currency        text not null default 'CUP',
  category        text not null default '',
  image_urls      text[] not null default '{}',
  seller_id       uuid not null references public.users(id) on delete cascade,
  seller_name     text not null default '',
  seller_photo_url text,
  seller_rating   numeric(3,1) not null default 0,
  location        text not null default '',
  has_delivery    boolean not null default false,
  status          text not null default 'available'
                    check (status in ('available','reserved','sold')),
  condition       text not null default 'used'
                    check (condition in ('newItem','used')),
  views           int not null default 0,
  is_highlighted  boolean not null default false,
  created_at      timestamptz not null default now()
);

create index if not exists products_status_idx       on public.products(status);
create index if not exists products_seller_idx       on public.products(seller_id);
create index if not exists products_category_idx     on public.products(category);
create index if not exists products_location_idx     on public.products(location);
create index if not exists products_created_idx      on public.products(created_at desc);
create index if not exists products_title_search_idx on public.products using gin(to_tsvector('spanish', title));

-- ── TABLA: chats ──────────────────────────────────────────────
create table if not exists public.chats (
  id                uuid primary key default uuid_generate_v4(),
  product_id        uuid not null references public.products(id) on delete cascade,
  product_title     text not null default '',
  product_image_url text,
  product_price     numeric(12,2) not null default 0,
  currency          text not null default 'CUP',
  buyer_id          uuid not null references public.users(id) on delete cascade,
  buyer_name        text not null default '',
  buyer_photo_url   text,
  seller_id         uuid not null references public.users(id) on delete cascade,
  seller_name       text not null default '',
  seller_photo_url  text,
  last_message      text not null default '',
  last_message_at   timestamptz not null default now(),
  unread_count      int not null default 0,
  created_at        timestamptz not null default now(),
  unique (product_id, buyer_id)
);

create index if not exists chats_buyer_idx   on public.chats(buyer_id);
create index if not exists chats_seller_idx  on public.chats(seller_id);
create index if not exists chats_updated_idx on public.chats(last_message_at desc);

-- ── TABLA: messages ───────────────────────────────────────────
create table if not exists public.messages (
  id         uuid primary key default uuid_generate_v4(),
  chat_id    uuid not null references public.chats(id) on delete cascade,
  sender_id  uuid not null references public.users(id) on delete cascade,
  content    text not null,
  is_read    boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists messages_chat_idx    on public.messages(chat_id);
create index if not exists messages_created_idx on public.messages(created_at asc);

-- ── TABLA: reviews ────────────────────────────────────────────
create table if not exists public.reviews (
  id                 uuid primary key default uuid_generate_v4(),
  reviewer_id        uuid not null references public.users(id) on delete cascade,
  reviewer_name      text not null default '',
  reviewer_photo_url text,
  seller_id          uuid not null references public.users(id) on delete cascade,
  product_id         uuid references public.products(id) on delete set null,
  product_title      text,
  rating             numeric(2,1) not null check (rating >= 1 and rating <= 5),
  comment            text not null default '',
  created_at         timestamptz not null default now(),
  unique (reviewer_id, seller_id)  -- una reseña por vendedor
);

create index if not exists reviews_seller_idx on public.reviews(seller_id);

-- ── TABLA: favorites ──────────────────────────────────────────
create table if not exists public.favorites (
  id         uuid primary key default uuid_generate_v4(),
  user_id    uuid not null references public.users(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (user_id, product_id)
);

create index if not exists favorites_user_idx on public.favorites(user_id);

-- ═══════════════════════════════════════════════════════════════
--  ROW LEVEL SECURITY (RLS)
-- ═══════════════════════════════════════════════════════════════

alter table public.users     enable row level security;
alter table public.products  enable row level security;
alter table public.chats     enable row level security;
alter table public.messages  enable row level security;
alter table public.reviews   enable row level security;
alter table public.favorites enable row level security;

-- users
create policy "users_select_all"   on public.users for select using (true);
create policy "users_insert_own"   on public.users for insert with check (auth.uid() = id);
create policy "users_update_own"   on public.users for update using (auth.uid() = id);

-- products
create policy "products_select_all"  on public.products for select using (true);
create policy "products_insert_own"  on public.products for insert
  with check (auth.uid() = seller_id);
create policy "products_update_own"  on public.products for update
  using (auth.uid() = seller_id);
create policy "products_delete_own"  on public.products for delete
  using (auth.uid() = seller_id);

-- chats (solo participantes)
create policy "chats_select_participant" on public.chats for select
  using (auth.uid() = buyer_id or auth.uid() = seller_id);
create policy "chats_insert_buyer"  on public.chats for insert
  with check (auth.uid() = buyer_id);
create policy "chats_update_participant" on public.chats for update
  using (auth.uid() = buyer_id or auth.uid() = seller_id);

-- messages
create policy "messages_select_participant" on public.messages for select
  using (exists (
    select 1 from public.chats c
    where c.id = chat_id
      and (c.buyer_id = auth.uid() or c.seller_id = auth.uid())
  ));
create policy "messages_insert_sender" on public.messages for insert
  with check (
    auth.uid() = sender_id
    and exists (
      select 1 from public.chats c
      where c.id = chat_id
        and (c.buyer_id = auth.uid() or c.seller_id = auth.uid())
    )
  );

-- reviews
create policy "reviews_select_all"   on public.reviews for select using (true);
create policy "reviews_insert_auth"  on public.reviews for insert
  with check (auth.uid() = reviewer_id and auth.uid() != seller_id);

-- favorites
create policy "favorites_own" on public.favorites for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ═══════════════════════════════════════════════════════════════
--  FUNCIONES / RPC
-- ═══════════════════════════════════════════════════════════════

-- Incrementar vistas de producto
create or replace function increment_product_views(pid uuid)
returns void language sql security definer as $$
  update public.products set views = views + 1 where id = pid;
$$;

-- Incrementar product_count del vendedor
create or replace function increment_product_count(uid uuid)
returns void language sql security definer as $$
  update public.users set product_count = product_count + 1 where id = uid;
$$;

-- Decrementar product_count del vendedor
create or replace function decrement_product_count(uid uuid)
returns void language sql security definer as $$
  update public.users
  set product_count = greatest(0, product_count - 1)
  where id = uid;
$$;

-- Incrementar unread_count en chat
create or replace function increment_chat_unread(cid uuid)
returns void language sql security definer as $$
  update public.chats set unread_count = unread_count + 1 where id = cid;
$$;

-- Recalcular rating promedio del vendedor
create or replace function recalculate_seller_rating(sid uuid)
returns void language plpgsql security definer as $$
declare
  avg_rating numeric(3,1);
  total_reviews int;
begin
  select
    coalesce(round(avg(rating)::numeric, 1), 0),
    count(*)
  into avg_rating, total_reviews
  from public.reviews
  where seller_id = sid;

  update public.users
  set rating = avg_rating, rating_count = total_reviews
  where id = sid;
end;
$$;

-- ═══════════════════════════════════════════════════════════════
--  REALTIME — habilitar tablas para subscripciones en tiempo real
-- ═══════════════════════════════════════════════════════════════

alter publication supabase_realtime add table public.messages;
alter publication supabase_realtime add table public.chats;
alter publication supabase_realtime add table public.products;

-- ═══════════════════════════════════════════════════════════════
--  STORAGE BUCKETS
--  Ejecutar en: Supabase Dashboard → Storage → New bucket
--  O con el API:
-- ═══════════════════════════════════════════════════════════════

-- Bucket para imágenes de productos (público)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'products', 'products', true,
  5242880,  -- 5 MB
  array['image/jpeg','image/png','image/webp','image/gif']
) on conflict (id) do nothing;

-- Bucket para avatares de usuarios (público)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'avatars', 'avatars', true,
  2097152,  -- 2 MB
  array['image/jpeg','image/png','image/webp']
) on conflict (id) do nothing;

-- Storage RLS: products
create policy "products_storage_select" on storage.objects for select
  using (bucket_id = 'products');
create policy "products_storage_insert" on storage.objects for insert
  with check (bucket_id = 'products' and auth.uid() is not null);
create policy "products_storage_delete" on storage.objects for delete
  using (bucket_id = 'products' and (storage.foldername(name))[1] = auth.uid()::text);

-- Storage RLS: avatars
create policy "avatars_storage_select" on storage.objects for select
  using (bucket_id = 'avatars');
create policy "avatars_storage_insert" on storage.objects for insert
  with check (bucket_id = 'avatars' and auth.uid() is not null);
create policy "avatars_storage_update" on storage.objects for update
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);
