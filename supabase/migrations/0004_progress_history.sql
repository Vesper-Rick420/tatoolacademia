-- ============================================================================
-- TATOOL · MIGRATION 0004 · Progress, view history, download history
-- ============================================================================

-- Progreso de lecciones por usuario
create table public.lesson_progress (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  lesson_id uuid not null references public.lessons(id) on delete cascade,
  completed boolean not null default false,
  watched_seconds int not null default 0,
  first_viewed_at timestamptz not null default now(),
  last_viewed_at timestamptz not null default now(),
  completed_at timestamptz,
  unique (user_id, lesson_id)
);

create index lesson_progress_user_idx on public.lesson_progress(user_id);
create index lesson_progress_lesson_idx on public.lesson_progress(lesson_id);
create index lesson_progress_completed_idx on public.lesson_progress(completed);

-- Historial de visualizaciones (un registro por sesión de visualización)
create table public.view_history (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  lesson_id uuid not null references public.lessons(id) on delete cascade,
  viewed_at timestamptz not null default now(),
  duration_seconds int default 0,
  ip_address inet,
  user_agent text
);

create index view_history_user_idx on public.view_history(user_id);
create index view_history_lesson_idx on public.view_history(lesson_id);
create index view_history_viewed_idx on public.view_history(viewed_at desc);

-- Historial de descargas (auditoría + marca de agua)
create table public.download_history (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  lesson_id uuid references public.lessons(id) on delete set null,
  resource_id uuid references public.resources(id) on delete set null,
  downloaded_at timestamptz not null default now(),
  ip_address inet,
  watermark_metadata jsonb default '{}'::jsonb
);

create index download_history_user_idx on public.download_history(user_id);
create index download_history_downloaded_idx on public.download_history(downloaded_at desc);