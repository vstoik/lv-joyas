-- LV Joyas · configuración de Supabase
-- Pegar en Supabase → SQL Editor → Run. Se puede ejecutar más de una vez sin problema.

create table if not exists public.productos (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  precio numeric not null,
  categoria text default 'Otros',
  imagen_url text,
  agotado boolean not null default false,
  created_at timestamptz not null default now()
);
alter table public.productos add column if not exists agotado boolean not null default false;

alter table public.productos add column if not exists descripcion text;
alter table public.productos add column if not exists fotos text[] not null default '{}';

-- Seguridad: todos pueden VER la tienda; solo quien inició sesión puede modificar
alter table public.productos enable row level security;
drop policy if exists "ver productos" on public.productos;
create policy "ver productos" on public.productos for select using (true);
drop policy if exists "admin escribe" on public.productos;
create policy "admin escribe" on public.productos for all to authenticated using (true) with check (true);

-- Fotos
insert into storage.buckets (id, name, public) values ('joyas', 'joyas', true) on conflict (id) do nothing;
drop policy if exists "fotos publicas" on storage.objects;
create policy "fotos publicas" on storage.objects for select using (bucket_id = 'joyas');
drop policy if exists "admin sube fotos" on storage.objects;
create policy "admin sube fotos" on storage.objects for insert to authenticated with check (bucket_id = 'joyas');
drop policy if exists "admin borra fotos" on storage.objects;
create policy "admin borra fotos" on storage.objects for delete to authenticated using (bucket_id = 'joyas');

-- Promociones del inicio (carrusel)
create table if not exists public.banners (
  id uuid primary key default gen_random_uuid(),
  titulo text not null,
  subtitulo text,
  imagen_url text,
  categoria text,
  activo boolean not null default true,
  created_at timestamptz not null default now()
);
alter table public.banners enable row level security;
drop policy if exists "ver banners" on public.banners;
create policy "ver banners" on public.banners for select using (true);
drop policy if exists "admin banners" on public.banners;
create policy "admin banners" on public.banners for all to authenticated using (true) with check (true);
