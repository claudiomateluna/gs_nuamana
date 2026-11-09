-- Migración: Soporte Multi-Unidad en Bitácoras / Tally / Mowha
-- Permite que dirigentes y guiadoras lean y creen entradas en todas sus unidades asignadas en perfiles_unidades

-- 1. Política de Lectura selectiva de bitácoras
DROP POLICY IF EXISTS "Lectura selectiva de bitácoras" ON public.bitacoras_unidad;

CREATE POLICY "Lectura selectiva de bitácoras" ON public.bitacoras_unidad
FOR SELECT USING (
  -- Administrador Maestro (rol 1)
  (EXISTS (
    SELECT 1 FROM public.perfiles 
    WHERE perfiles.id = auth.uid() AND perfiles.rol_id = 1
  ))
  OR
  -- Unidad principal del usuario
  (unidad_id = (SELECT perfiles.unidad_id FROM public.perfiles WHERE perfiles.id = auth.uid()))
  OR
  -- Unidades adicionales asignadas en perfiles_unidades (Dirigentes / Guiadoras)
  (EXISTS (
    SELECT 1 FROM public.perfiles_unidades pu
    WHERE pu.perfil_id = auth.uid() AND pu.unidad_id = bitacoras_unidad.unidad_id
  ))
  AND (
    (NOT excluir_dirigentes) 
    OR 
    (excluir_dirigentes AND ((SELECT rol_id FROM public.perfiles WHERE id = auth.uid()) > 8))
  )
);

-- 2. Política de Inserción (NNJ, Dirigentes asignados y Admins)
DROP POLICY IF EXISTS "NNJ y Admins pueden crear entradas" ON public.bitacoras_unidad;

CREATE POLICY "NNJ y Admins pueden crear entradas" ON public.bitacoras_unidad
FOR INSERT WITH CHECK (
  auth.uid() = autor_id 
  AND (
    -- Unidad principal
    (unidad_id = (SELECT perfiles.unidad_id FROM public.perfiles WHERE perfiles.id = auth.uid()))
    OR
    -- Unidades asignadas en perfiles_unidades
    (EXISTS (
      SELECT 1 FROM public.perfiles_unidades pu
      WHERE pu.perfil_id = auth.uid() AND pu.unidad_id = bitacoras_unidad.unidad_id
    ))
    OR
    -- Administrador
    (EXISTS (
      SELECT 1 FROM public.perfiles 
      WHERE perfiles.id = auth.uid() AND perfiles.rol_id = 1
    ))
  )
);
