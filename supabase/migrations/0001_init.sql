-- ============================================================================
-- TATOOL · MIGRATION 0001 · Init schema
-- Extensiones, ENUMs, profiles y trigger de creación automática
-- ============================================================================

-- Extensiones necesarias
create extension if not exists "uuid-ossp";
create extension if not exists "pgcrypto";

-- ENUMs
create type user_role as enum ('admin', 'student');
create type user_status as enum ('active', 'blocked');
create type resource_type as enum ('pdf', 'zip', 'image', 'video', 'other');

-- Tabla profiles: extiende auth.users con metadatos de la app
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text unique not null,
  full_name text,
  avatar_url text,
  role user_role not null default 'student',
  status user_status not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Índices
create index profiles_role_idx on public.profiles(role);
create index profiles_status_idx on public.profiles(status);

-- Función updated_at reutilizable
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

-- Trigger: cuando se crea un usuario en auth.users, crea su profile
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, email, full_name)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'full_name', '')
  );
  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();