-- =====================================================================
-- Daoudy Telecom — Schéma Supabase complet
-- À exécuter dans : Supabase Dashboard → SQL Editor → New query → Run
-- Idempotent : peut être ré-exécuté sans risque.
-- =====================================================================

-- Extensions
create extension if not exists "pgcrypto";

-- =====================================================================
-- Types ENUM
-- =====================================================================
do $$
begin
  if not exists (select 1 from pg_type where typname = 'contact_kind') then
    create type contact_kind as enum ('customer', 'supplier');
  end if;
  if not exists (select 1 from pg_type where typname = 'transaction_kind') then
    create type transaction_kind as enum ('sale', 'purchase', 'invoice');
  end if;
  if not exists (select 1 from pg_type where typname = 'transaction_status') then
    create type transaction_status as enum (
      'paid','pending','overdue','refunded','received','cancelled'
    );
  end if;
  if not exists (select 1 from pg_type where typname = 'savings_direction') then
    create type savings_direction as enum ('deposit', 'withdrawal');
  end if;
end $$;

-- =====================================================================
-- Profils
-- =====================================================================
create table if not exists profiles (
  id uuid primary key references auth.users on delete cascade,
  full_name text,
  avatar_url text,
  created_at timestamptz default now()
);

-- =====================================================================
-- Catégories (avec sous-catégories)
-- =====================================================================
create table if not exists categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  parent_id uuid references categories on delete cascade,
  name text not null,
  description text default '',
  created_at timestamptz default now()
);
create index if not exists categories_user_idx on categories(user_id, created_at desc);
create index if not exists categories_parent_idx on categories(parent_id);

-- =====================================================================
-- Marques
-- =====================================================================
create table if not exists brands (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  name text not null,
  description text default '',
  created_at timestamptz default now()
);
create index if not exists brands_user_idx on brands(user_id, created_at desc);

-- =====================================================================
-- Produits
-- =====================================================================
create table if not exists products (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  name text not null,
  sku text not null,
  category_id uuid references categories on delete set null,
  brand_id uuid references brands on delete set null,
  price numeric not null default 0,
  cost numeric not null default 0,
  stock integer not null default 0,
  description text default '',
  image_url text,
  created_at timestamptz default now()
);
create index if not exists products_user_idx on products(user_id, created_at desc);
create index if not exists products_category_idx on products(category_id);
create index if not exists products_brand_idx on products(brand_id);

-- =====================================================================
-- Contacts
-- =====================================================================
create table if not exists contacts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  kind contact_kind not null,
  name text not null,
  email text,
  phone text,
  company text,
  city text,
  country text,
  created_at timestamptz default now()
);
create index if not exists contacts_user_kind_idx on contacts(user_id, kind, created_at desc);

-- =====================================================================
-- Transactions
-- =====================================================================
create table if not exists transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  kind transaction_kind not null,
  reference text not null,
  contact_id uuid references contacts on delete set null,
  contact_name text not null default '',
  date date not null default current_date,
  tax numeric default 0,
  total numeric not null default 0,
  item_count integer not null default 0,
  status transaction_status not null default 'pending',
  payment_method text,
  notes text default '',
  created_at timestamptz default now()
);

-- Migration : si ces colonnes manquent (schéma précédent), on les ajoute.
alter table transactions add column if not exists contact_name text not null default '';
alter table transactions add column if not exists total numeric not null default 0;
alter table transactions add column if not exists item_count integer not null default 0;
alter table transactions add column if not exists notes text default '';

create index if not exists transactions_user_kind_idx on transactions(user_id, kind, date desc);

create table if not exists transaction_lines (
  id uuid primary key default gen_random_uuid(),
  transaction_id uuid not null references transactions on delete cascade,
  product_id uuid references products on delete set null,
  product_name text not null,
  quantity integer not null,
  unit_price numeric not null
);
create index if not exists transaction_lines_tx_idx on transaction_lines(transaction_id);

-- =====================================================================
-- 🆕 Dépenses (comptabilité)
-- =====================================================================
create table if not exists expenses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  category text not null,
  description text not null,
  amount numeric not null check (amount >= 0),
  date date not null default current_date,
  payment_method text default 'Espèces',
  receipt_url text,
  notes text default '',
  created_at timestamptz default now()
);
create index if not exists expenses_user_date_idx on expenses(user_id, date desc);
create index if not exists expenses_category_idx on expenses(user_id, category);

-- =====================================================================
-- 🆕 Mouvements du coffre d'épargne
-- =====================================================================
create table if not exists savings_movements (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  direction savings_direction not null,
  amount numeric not null check (amount > 0),
  note text default '',
  date date not null default current_date,
  created_at timestamptz default now()
);
create index if not exists savings_movements_user_date_idx
  on savings_movements(user_id, date desc);

-- =====================================================================
-- Row Level Security
-- =====================================================================
alter table profiles          enable row level security;
alter table categories        enable row level security;
alter table brands            enable row level security;
alter table products          enable row level security;
alter table contacts          enable row level security;
alter table transactions      enable row level security;
alter table transaction_lines enable row level security;
alter table expenses          enable row level security;
alter table savings_movements enable row level security;

-- Drop existing (idempotent)
drop policy if exists "own profile"           on profiles;
drop policy if exists "own categories"        on categories;
drop policy if exists "own brands"            on brands;
drop policy if exists "own products"          on products;
drop policy if exists "own contacts"          on contacts;
drop policy if exists "own transactions"      on transactions;
drop policy if exists "own transaction lines" on transaction_lines;
drop policy if exists "own expenses"          on expenses;
drop policy if exists "own savings"           on savings_movements;

create policy "own profile"      on profiles
  for all using (auth.uid() = id) with check (auth.uid() = id);
create policy "own categories"   on categories
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own brands"       on brands
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own products"     on products
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own contacts"     on contacts
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own transactions" on transactions
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own transaction lines" on transaction_lines
  for all using (
    exists (select 1 from transactions t
            where t.id = transaction_id and t.user_id = auth.uid())
  ) with check (
    exists (select 1 from transactions t
            where t.id = transaction_id and t.user_id = auth.uid())
  );
create policy "own expenses"     on expenses
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own savings"      on savings_movements
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- =====================================================================
-- Trigger : création d'un profile à l'inscription
-- =====================================================================
create or replace function handle_new_user()
returns trigger language plpgsql security definer
set search_path = public as $$
begin
  insert into profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name', ''));
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function handle_new_user();

-- =====================================================================
-- 🔴 REALTIME — Ajoute les tables à la publication supabase_realtime
--    (sans ça, Supabase.from(...).stream() ne recevra aucun évènement)
-- =====================================================================
do $$
declare
  tbl text;
begin
  foreach tbl in array array[
    'categories','brands','products','contacts',
    'transactions','transaction_lines',
    'expenses','savings_movements'
  ] loop
    begin
      execute format('alter publication supabase_realtime add table %I', tbl);
    exception
      when duplicate_object then null;  -- déjà ajoutée : on ignore
      when undefined_object then null;  -- publication pas encore créée : on ignore
    end;
  end loop;
end $$;

-- =====================================================================
-- 🪣 Storage buckets (idempotent)
-- =====================================================================
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'product-images', 'product-images', true,
  5242880,  -- 5 MB
  array['image/jpeg','image/png','image/webp','image/gif']
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'avatars', 'avatars', true,
  2097152,  -- 2 MB
  array['image/jpeg','image/png','image/webp']
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- =====================================================================
-- 🛡️ Storage policies
--   Chaque utilisateur écrit dans son propre dossier <uid>/...
--   Les images sont lisibles publiquement (bucket public).
-- =====================================================================
drop policy if exists "product-images public read"      on storage.objects;
drop policy if exists "product-images owner insert"     on storage.objects;
drop policy if exists "product-images owner update"     on storage.objects;
drop policy if exists "product-images owner delete"     on storage.objects;
drop policy if exists "avatars public read"             on storage.objects;
drop policy if exists "avatars owner insert"            on storage.objects;
drop policy if exists "avatars owner update"            on storage.objects;
drop policy if exists "avatars owner delete"            on storage.objects;

create policy "product-images public read"
  on storage.objects for select
  using (bucket_id = 'product-images');

create policy "product-images owner insert"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'product-images'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "product-images owner update"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'product-images'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "product-images owner delete"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'product-images'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "avatars public read"
  on storage.objects for select
  using (bucket_id = 'avatars');

create policy "avatars owner insert"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "avatars owner update"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "avatars owner delete"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- =====================================================================
-- ✅ Schéma prêt.
-- =====================================================================
