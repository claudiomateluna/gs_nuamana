-- Migration: Asignación Multi-Unidad para Dirigentes y Guiadoras
-- Permite que los roles Dirigente (2), Guiadora (3) y Admin (1) puedan tener múltiples unidades a cargo.

CREATE TABLE IF NOT EXISTS public.perfiles_unidades (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    perfil_id UUID NOT NULL REFERENCES public.perfiles(id) ON DELETE CASCADE,
    unidad_id INTEGER NOT NULL REFERENCES public.unidades(id) ON DELETE CASCADE,
    es_principal BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT now(),
    CONSTRAINT perfiles_unidades_perfil_unidad_key UNIQUE (perfil_id, unidad_id)
);

-- Índices para búsquedas eficientes
CREATE INDEX IF NOT EXISTS idx_perfiles_unidades_perfil_id ON public.perfiles_unidades(perfil_id);
CREATE INDEX IF NOT EXISTS idx_perfiles_unidades_unidad_id ON public.perfiles_unidades(unidad_id);

-- Poblar perfiles_unidades a partir de la unidad principal actual de cada usuario
INSERT INTO public.perfiles_unidades (perfil_id, unidad_id, es_principal)
SELECT id, unidad_id, true
FROM public.perfiles
WHERE unidad_id IS NOT NULL
ON CONFLICT (perfil_id, unidad_id) DO UPDATE SET es_principal = true;

-- Habilitar RLS
ALTER TABLE public.perfiles_unidades ENABLE ROW LEVEL SECURITY;

-- Políticas RLS
DROP POLICY IF EXISTS "perfiles_unidades_select" ON public.perfiles_unidades;
CREATE POLICY "perfiles_unidades_select"
    ON public.perfiles_unidades
    FOR SELECT
    TO authenticated
    USING (true);

DROP POLICY IF EXISTS "perfiles_unidades_write" ON public.perfiles_unidades;
CREATE POLICY "perfiles_unidades_write"
    ON public.perfiles_unidades
    FOR ALL
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.perfiles p
            WHERE p.id = auth.uid()
            AND p.rol_id IN (1, 2, 3)
        )
    )
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.perfiles p
            WHERE p.id = auth.uid()
            AND p.rol_id IN (1, 2, 3)
        )
    );

-- Otorgar permisos
GRANT ALL ON TABLE public.perfiles_unidades TO authenticated;
GRANT ALL ON TABLE public.perfiles_unidades TO service_role;
