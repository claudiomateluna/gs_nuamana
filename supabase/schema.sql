
-- ============================================================================
-- SEGURO SCOUT DE ACCIDENTES PERSONALES
-- ============================================================================

INSERT INTO public.configuracion_sitio (categoria, clave, valor, descripcion)
VALUES 
  ('seguro_scout', 'contacto_nacional', '{
    "nombre": "Betsabé Irigoyen",
    "cargo": "Encargada Nacional de Seguros AGSCh",
    "correo": "birigoyen@guiasyscoutschile.cl",
    "correo_secundario": "seguros@guiasyscoutschile.cl",
    "telefono": "",
    "plazo_dias_notificacion": 8,
    "aseguradora": "MAPFRE Seguros"
  }'::jsonb, 'Contacto oficial y parámetros del Seguro Scout de Accidentes Personales')
ON CONFLICT (categoria, clave) DO UPDATE SET valor = EXCLUDED.valor;

CREATE TABLE IF NOT EXISTS public.accidentes_seguro (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    perfil_id UUID NOT NULL REFERENCES public.perfiles(id) ON DELETE RESTRICT,
    apoderado_id UUID REFERENCES public.perfiles(id) ON DELETE SET NULL,
    actividad_id UUID REFERENCES public.actividades_programadas(id) ON DELETE SET NULL,
    responsable_id UUID REFERENCES public.perfiles(id) ON DELETE SET NULL,
    
    -- Datos del Siniestro
    fecha_accidente TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    lugar_accidente TEXT NOT NULL,
    descripcion_accidente TEXT NOT NULL,
    testigos TEXT,
    
    -- Atención Médica
    centro_asistencial TEXT,
    medico_tratante TEXT,
    diagnostico_inicial TEXT,
    
    -- Estado del Proceso
    estado TEXT NOT NULL DEFAULT 'atencion_inicial' CHECK (
        estado IN ('atencion_inicial', 'documentos_generados', 'notificado_agsch', 'ingresado_mapfre', 'reembolsado', 'cerrado')
    ),
    fecha_limite_notificacion DATE NOT NULL DEFAULT (CURRENT_DATE + 8),
    fecha_notificacion_agsch TIMESTAMP WITH TIME ZONE,
    correo_destinatario_notificacion TEXT DEFAULT 'birigoyen@guiasyscoutschile.cl',
    numero_siniestro_mapfre TEXT,
    monto_reclamado NUMERIC(12, 2) DEFAULT 0,
    monto_reembolsado NUMERIC(12, 2) DEFAULT 0,
    
    -- Archivos adjuntos y comprobantes
    constancia_agsch_url TEXT,
    formulario_mapfre_url TEXT,
    comprobantes JSONB DEFAULT '[]'::jsonb,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

ALTER TABLE public.accidentes_seguro ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS accidentes_seguro_read ON public.accidentes_seguro;
CREATE POLICY accidentes_seguro_read ON public.accidentes_seguro FOR SELECT
  USING (
    es_admin_sitio() 
    OR es_staff()
    OR perfil_id = auth.uid() 
    OR apoderado_id = auth.uid()
    OR es_apoderado_de(auth.uid(), perfil_id)
  );

DROP POLICY IF EXISTS accidentes_seguro_write ON public.accidentes_seguro;
CREATE POLICY accidentes_seguro_write ON public.accidentes_seguro FOR ALL
  USING (
    es_admin_sitio() 
    OR es_staff()
  )
  WITH CHECK (
    es_admin_sitio() 
    OR es_staff()
  );
