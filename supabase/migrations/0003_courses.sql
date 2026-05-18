-- ============================================================================
-- TATOOL · MIGRATION 0003 · Courses, modules, lessons, resources
-- ============================================================================

create table public.courses (
  id uuid primary key default uuid_generate_v4(),
  title text not null,
  slug text not null unique,
  description text,
  thumbnail_url text,
  category_id uuid references public.categories(id) on delete set null,
  level_id uuid not null references public.levels(id) on delete restrict,
  is_published boolean not null default false,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index courses_level_idx on public.courses(level_id);
create index courses_category_idx on public.courses(category_id);
create index courses_published_idx on public.courses(is_published);

create trigger courses_set_updated_at
before update on public.courses
for each row execute function public.set_updated_at();

-- Módulos (secciones dentro de un curso)
create table public.modules (
  id uuid primary key default uuid_generate_v4(),
  course_id uuid not null references public.courses(id) on delete cascade,
  title text not null,
  display_order int not null default 0,
  created_at timestamptz not null default now()
);

create index modules_course_idx on public.modules(course_id);

-- Lecciones
create table public.lessons (
  id uuid primary key default uuid_generate_v4(),
  course_id uuid not null references public.courses(id) on delete cascade,
  module_id uuid references public.modules(id) on delete set null,
  title text not null,
  description text,
  video_url text,                    -- path en Supabase Storage (bucket "videos")
  duration_seconds int default 0,
  display_order int not null default 0,
  is_free_preview boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index lessons_course_idx on public.lessons(course_id);
create index lessons_module_idx on public.lessons(module_id);

create trigger lessons_set_updated_at
before update on public.lessons
for each row execute function public.set_updated_at();

-- Recursos descargables (PDFs, ZIPs, imágenes asociadas a la lección)
create table public.resources (
  id uuid primary key default uuid_generate_v4(),
  lesson_id uuid not null references public.lessons(id) on delete cascade,
  title text not null,
  file_url text not null,           -- path en Supabase Storage (bucket "resources")
  type resource_type not null default 'other',
  size_bytes bigint default 0,
  created_at timestamptz not null default now()
);

create index resources_lesson_idx on public.resources(lesson_id);