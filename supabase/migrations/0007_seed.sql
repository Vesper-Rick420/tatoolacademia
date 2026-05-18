-- ============================================================================
-- TATOOL · MIGRATION 0007 · Seed de niveles y categorías base
-- ============================================================================

insert into public.levels (name, slug, description, display_order) values
  ('Básico',     'basico',     'Conceptos fundamentales',  1),
  ('Intermedio', 'intermedio', 'Profundización de temas',  2),
  ('Avanzado',   'avanzado',   'Nivel experto',            3)
on conflict (slug) do nothing;

insert into public.categories (name, slug, description) values
  ('General',     'general',     'Cursos generales'),
  ('Desarrollo',  'desarrollo',  'Programación y desarrollo'),
  ('Diseño',      'diseno',      'Diseño gráfico y UX')
on conflict (slug) do nothing;