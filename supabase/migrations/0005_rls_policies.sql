-- ============================================================================
-- TATOOL · MIGRATION 0005 · Row Level Security
-- ============================================================================

-- Helper: ¿el usuario autenticado es admin?
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

-- Helper: ¿el usuario tiene acceso a un level concreto?
create or replace function public.has_level_access(p_level_id uuid)
returns boolean
language sql
stable
security definer set search_path = public
as $$
  select exists (
    select 1 from public.user_level_access
    where user_id = auth.uid() and level_id = p_level_id
  ) or public.is_admin();
$$;

-- =============================
-- Activar RLS en todas las tablas
-- =============================
alter table public.profiles            enable row level security;
alter table public.levels              enable row level security;
alter table public.categories          enable row level security;
alter table public.user_level_access   enable row level security;
alter table public.courses             enable row level security;
alter table public.modules             enable row level security;
alter table public.lessons             enable row level security;
alter table public.resources           enable row level security;
alter table public.lesson_progress     enable row level security;
alter table public.view_history        enable row level security;
alter table public.download_history    enable row level security;

-- =============================
-- profiles
-- =============================
create policy "users read own profile"
on public.profiles for select
using (auth.uid() = id or public.is_admin());

create policy "users update own profile"
on public.profiles for update
using (auth.uid() = id)
with check (auth.uid() = id and role = (select role from public.profiles where id = auth.uid()));
-- ↑ el usuario NO puede cambiarse a sí mismo el rol

create policy "admins manage profiles"
on public.profiles for all
using (public.is_admin())
with check (public.is_admin());

-- =============================
-- levels
-- =============================
create policy "anyone authenticated reads levels"
on public.levels for select
to authenticated
using (true);

create policy "admins manage levels"
on public.levels for all
using (public.is_admin())
with check (public.is_admin());

-- =============================
-- categories
-- =============================
create policy "anyone authenticated reads categories"
on public.categories for select
to authenticated
using (true);

create policy "admins manage categories"
on public.categories for all
using (public.is_admin())
with check (public.is_admin());

-- =============================
-- user_level_access
-- =============================
create policy "users read own access"
on public.user_level_access for select
using (user_id = auth.uid() or public.is_admin());

create policy "admins manage access"
on public.user_level_access for all
using (public.is_admin())
with check (public.is_admin());

-- =============================
-- courses
-- =============================
create policy "students see published at their level"
on public.courses for select
using (
  is_published = true and public.has_level_access(level_id)
);

create policy "admins manage courses"
on public.courses for all
using (public.is_admin())
with check (public.is_admin());

-- =============================
-- modules
-- =============================
create policy "students see modules of allowed courses"
on public.modules for select
using (
  exists (
    select 1 from public.courses c
    where c.id = course_id
      and c.is_published = true
      and public.has_level_access(c.level_id)
  )
);

create policy "admins manage modules"
on public.modules for all
using (public.is_admin())
with check (public.is_admin());

-- =============================
-- lessons
-- =============================
create policy "students see lessons of allowed courses"
on public.lessons for select
using (
  exists (
    select 1 from public.courses c
    where c.id = course_id
      and c.is_published = true
      and public.has_level_access(c.level_id)
  )
);

create policy "admins manage lessons"
on public.lessons for all
using (public.is_admin())
with check (public.is_admin());

-- =============================
-- resources
-- =============================
create policy "students see resources of allowed lessons"
on public.resources for select
using (
  exists (
    select 1 from public.lessons l
    join public.courses c on c.id = l.course_id
    where l.id = lesson_id
      and c.is_published = true
      and public.has_level_access(c.level_id)
  )
);

create policy "admins manage resources"
on public.resources for all
using (public.is_admin())
with check (public.is_admin());

-- =============================
-- lesson_progress
-- =============================
create policy "users manage own progress"
on public.lesson_progress for all
using (user_id = auth.uid())
with check (user_id = auth.uid());

create policy "admins read all progress"
on public.lesson_progress for select
using (public.is_admin());

-- =============================
-- view_history
-- =============================
create policy "users insert own views"
on public.view_history for insert
with check (user_id = auth.uid());

create policy "users read own views"
on public.view_history for select
using (user_id = auth.uid() or public.is_admin());

-- =============================
-- download_history
-- =============================
create policy "users insert own downloads"
on public.download_history for insert
with check (user_id = auth.uid());

create policy "users read own downloads"
on public.download_history for select
using (user_id = auth.uid() or public.is_admin());