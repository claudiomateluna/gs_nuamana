-- Migración incremental: agrega tabla campamento_archivos (fotos de terrenos y PDFs de buses)
-- y amplía las políticas INSERT/UPDATE a roles 1..8 (incluye Directiva de Padres y Apoderados que aportan cotizaciones).

CREATE TABLE IF NOT EXISTS public.campamento_archivos (
  id TEXT PRIMARY KEY,
  nombre TEXT NOT NULL,
  tipo_mime TEXT NOT NULL,
  tamano_bytes BIGINT NOT NULL DEFAULT 0,
  data_url TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.campamento_archivos ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "campamento_archivos_select" ON public.campamento_archivos;
DROP POLICY IF EXISTS "campamento_archivos_insert" ON public.campamento_archivos;
DROP POLICY IF EXISTS "campamento_archivos_update" ON public.campamento_archivos;
DROP POLICY IF EXISTS "campamento_archivos_delete" ON public.campamento_archivos;

CREATE POLICY "campamento_archivos_select" ON public.campamento_archivos
FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "campamento_archivos_insert" ON public.campamento_archivos
FOR INSERT WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6, 7, 8)
  )
);

CREATE POLICY "campamento_archivos_update" ON public.campamento_archivos
FOR UPDATE USING (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6, 7, 8)
  )
);

CREATE POLICY "campamento_archivos_delete" ON public.campamento_archivos
FOR DELETE USING (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3)
  )
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.campamento_archivos TO authenticated;

-- Ampliar INSERT/UPDATE en las 5 tablas existentes a roles 1..8 (Directiva de Padres y Apoderados)
DROP POLICY IF EXISTS "campamento_preparaciones_insert" ON public.campamento_preparaciones;
DROP POLICY IF EXISTS "campamento_preparaciones_update" ON public.campamento_preparaciones;
CREATE POLICY "campamento_preparaciones_insert" ON public.campamento_preparaciones
FOR INSERT WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6, 7, 8)
  )
);
CREATE POLICY "campamento_preparaciones_update" ON public.campamento_preparaciones
FOR UPDATE USING (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6, 7, 8)
  )
);

DROP POLICY IF EXISTS "campamento_menus_insert" ON public.campamento_menus;
DROP POLICY IF EXISTS "campamento_menus_update" ON public.campamento_menus;
CREATE POLICY "campamento_menus_insert" ON public.campamento_menus
FOR INSERT WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6, 7, 8)
  )
);
CREATE POLICY "campamento_menus_update" ON public.campamento_menus
FOR UPDATE USING (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6, 7, 8)
  )
);

DROP POLICY IF EXISTS "campamento_recetas_insert" ON public.campamento_recetas;
DROP POLICY IF EXISTS "campamento_recetas_update" ON public.campamento_recetas;
CREATE POLICY "campamento_recetas_insert" ON public.campamento_recetas
FOR INSERT WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6, 7, 8)
  )
);
CREATE POLICY "campamento_recetas_update" ON public.campamento_recetas
FOR UPDATE USING (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6, 7, 8)
  )
);

DROP POLICY IF EXISTS "campamento_plantillas_insert" ON public.campamento_plantillas;
DROP POLICY IF EXISTS "campamento_plantillas_update" ON public.campamento_plantillas;
CREATE POLICY "campamento_plantillas_insert" ON public.campamento_plantillas
FOR INSERT WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6, 7, 8)
  )
);
CREATE POLICY "campamento_plantillas_update" ON public.campamento_plantillas
FOR UPDATE USING (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6, 7, 8)
  )
);

DROP POLICY IF EXISTS "campamento_lugares_historico_insert" ON public.campamento_lugares_historico;
DROP POLICY IF EXISTS "campamento_lugares_historico_update" ON public.campamento_lugares_historico;
CREATE POLICY "campamento_lugares_historico_insert" ON public.campamento_lugares_historico
FOR INSERT WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6, 7, 8)
  )
);
CREATE POLICY "campamento_lugares_historico_update" ON public.campamento_lugares_historico
FOR UPDATE USING (
  EXISTS (
    SELECT 1 FROM public.perfiles
    WHERE perfiles.id = auth.uid()
    AND perfiles.rol_id IN (1, 2, 3, 4, 5, 6, 7, 8)
  )
);
