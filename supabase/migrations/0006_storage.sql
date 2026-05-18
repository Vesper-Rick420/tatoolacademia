-- ============================================================================
-- TATOOL · MIGRATION 0006 · Storage buckets + policies
-- ============================================================================

-- Buckets:
--   videos    → privado, solo via signed URL desde backend con marca de agua
--   resources → privado, descarga registrada y firmada
--   images    → público (thumbnails de cursos, avatars)

insert into storage.buckets (id, name, public)
values
  ('videos', 'videos', false),
  ('resources', 'resources', false),
  ('images', 'images', true)
on conflict (id) do nothing;

-- Policies para storage.objects
-- (las imágenes públicas no necesitan policy de lectura)

-- Cualquier admin sube/borra en cualquier bucket
create policy "admins manage all storage"
on storage.objects for all
to authenticated
using (public.is_admin())
with check (public.is_admin());

-- Estudiantes autenticados pueden LEER videos/resources
-- (la autorización real la hace el backend que sirve la signed URL,
--  estas policies son la última línea de defensa)
create policy "authenticated read videos"
on storage.objects for select
to authenticated
using (bucket_id = 'videos');

create policy "authenticated read resources"
on storage.objects for select
to authenticated
using (bucket_id = 'resources');