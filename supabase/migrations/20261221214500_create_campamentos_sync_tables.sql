-- Tablas sincronizadas en Supabase para el módulo de Planificación de Campamentos
-- Permite compartir campamentos, menús, recetas, plantillas y lugares históricos entre todos los dispositivos del grupo.

CREATE TABLE IF NOT EXISTS public.campamento_preparaciones (
  id TEXT PRIMARY KEY,
  nombre TEXT NOT NULL,
  fecha_inicio TEXT,
  data JSONB NOT NULL,
  created_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.campamento_menus (
  id TEXT PRIMARY KEY,
  actividad_id TEXT,
  data JSONB NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.campamento_recetas (
  id TEXT PRIMARY KEY,
  nombre TEXT,
  categoria TEXT,
  data JSONB NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.campamento_plantillas (
  id TEXT PRIMARY KEY,
  nombre TEXT,
  data JSONB NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.campamento_lugares_historico (
  id TEXT PRIMARY KEY,
  nombre TEXT,
  data JSONB NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_campamento_preparaciones_updated_at ON public.campamento_preparaciones (updated_at DESC);
CREATE INDEX IF NOT EXISTS idx_campamento_menus_actividad_id ON public.campamento_menus (actividad_id);

-- Habilitar RLS
ALTER TABLE public.campamento_preparaciones ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.campamento_menus ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.campamento_recetas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.campamento_plantillas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.campamento_lugares_historico ENABLE ROW LEVEL SECURITY;

-- Políticas para campamento_preparaciones
DROP POLICY IF EXISTS "campamento_preparaciones_select" ON public.campamento_preparaciones;
DROP POLICY IF EXISTS "campamento_preparaciones_insert" ON public.campamento_preparaciones;
DROP POLICY IF EXISTS "campamento_preparaciones_update" ON public.campamento_preparaciones;
DROP POLICY IF EXISTS "campamento_preparaciones_delete" ON public.campamento_preparaciones;

CREATE POLICY "campamento_preparaciones_select" ON public.campamento_preparaciones
FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "campamento_preparaciones_insert" ON public.campamento_preparaciones
FOR INSERT WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6)
  )
);

CREATE POLICY "campamento_preparaciones_update" ON public.campamento_preparaciones
FOR UPDATE USING (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6)
  )
);

CREATE POLICY "campamento_preparaciones_delete" ON public.campamento_preparaciones
FOR DELETE USING (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id = 1
  )
);

-- Políticas para campamento_menus
DROP POLICY IF EXISTS "campamento_menus_select" ON public.campamento_menus;
DROP POLICY IF EXISTS "campamento_menus_insert" ON public.campamento_menus;
DROP POLICY IF EXISTS "campamento_menus_update" ON public.campamento_menus;
DROP POLICY IF EXISTS "campamento_menus_delete" ON public.campamento_menus;

CREATE POLICY "campamento_menus_select" ON public.campamento_menus
FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "campamento_menus_insert" ON public.campamento_menus
FOR INSERT WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6)
  )
);

CREATE POLICY "campamento_menus_update" ON public.campamento_menus
FOR UPDATE USING (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6)
  )
);

CREATE POLICY "campamento_menus_delete" ON public.campamento_menus
FOR DELETE USING (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3)
  )
);

-- Políticas para campamento_recetas
DROP POLICY IF EXISTS "campamento_recetas_select" ON public.campamento_recetas;
DROP POLICY IF EXISTS "campamento_recetas_insert" ON public.campamento_recetas;
DROP POLICY IF EXISTS "campamento_recetas_update" ON public.campamento_recetas;
DROP POLICY IF EXISTS "campamento_recetas_delete" ON public.campamento_recetas;

CREATE POLICY "campamento_recetas_select" ON public.campamento_recetas
FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "campamento_recetas_insert" ON public.campamento_recetas
FOR INSERT WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6)
  )
);

CREATE POLICY "campamento_recetas_update" ON public.campamento_recetas
FOR UPDATE USING (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6)
  )
);

CREATE POLICY "campamento_recetas_delete" ON public.campamento_recetas
FOR DELETE USING (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3)
  )
);

-- Políticas para campamento_plantillas
DROP POLICY IF EXISTS "campamento_plantillas_select" ON public.campamento_plantillas;
DROP POLICY IF EXISTS "campamento_plantillas_insert" ON public.campamento_plantillas;
DROP POLICY IF EXISTS "campamento_plantillas_update" ON public.campamento_plantillas;
DROP POLICY IF EXISTS "campamento_plantillas_delete" ON public.campamento_plantillas;

CREATE POLICY "campamento_plantillas_select" ON public.campamento_plantillas
FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "campamento_plantillas_insert" ON public.campamento_plantillas
FOR INSERT WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6)
  )
);

CREATE POLICY "campamento_plantillas_update" ON public.campamento_plantillas
FOR UPDATE USING (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6)
  )
);

CREATE POLICY "campamento_plantillas_delete" ON public.campamento_plantillas
FOR DELETE USING (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3)
  )
);

-- Políticas para campamento_lugares_historico
DROP POLICY IF EXISTS "campamento_lugares_historico_select" ON public.campamento_lugares_historico;
DROP POLICY IF EXISTS "campamento_lugares_historico_insert" ON public.campamento_lugares_historico;
DROP POLICY IF EXISTS "campamento_lugares_historico_update" ON public.campamento_lugares_historico;
DROP POLICY IF EXISTS "campamento_lugares_historico_delete" ON public.campamento_lugares_historico;

CREATE POLICY "campamento_lugares_historico_select" ON public.campamento_lugares_historico
FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "campamento_lugares_historico_insert" ON public.campamento_lugares_historico
FOR INSERT WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6)
  )
);

CREATE POLICY "campamento_lugares_historico_update" ON public.campamento_lugares_historico
FOR UPDATE USING (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6)
  )
);

CREATE POLICY "campamento_lugares_historico_delete" ON public.campamento_lugares_historico
FOR DELETE USING (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3)
  )
);

-- Otorgar permisos a los roles estándar de PostgREST / Supabase
GRANT SELECT, INSERT, UPDATE, DELETE ON public.campamento_preparaciones TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.campamento_menus TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.campamento_recetas TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.campamento_plantillas TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.campamento_lugares_historico TO authenticated;
