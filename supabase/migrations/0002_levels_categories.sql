-- ============================================================================
-- TATOOL · MIGRATION 0002 · Levels, categories, user access
-- ============================================================================

create table public.levels (
  id uuid primary key default uuid_generate_v4(),
  name text not null unique,
  slug text not null unique,
  description text,
  display_order int not null default 0,
  created_at timestamptz not null default now()
);

create table public.categories (
  id uuid primary key default uuid_generate_v4(),
  name text not null unique,
  slug text not null unique,
  description text,
  created_at timestamptz not null default now()
);

-- Qué niveles puede ver cada estudiante (N:M)
create table public.user_level_access (
  user_id uuid not null references public.profiles(id) on delete cascade,
  level_id uuid not null references public.levels(id) on delete cascade,
  granted_by uuid references public.profiles(id) on delete set null,
  granted_at timestamptz not null default now(),
  primary key (user_id, level_id)
);

create index user_level_access_user_idx on public.user_level_access(user_id);
create index user_level_access_level_idx on public.user_level_access(level_id);