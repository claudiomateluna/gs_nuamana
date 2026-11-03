-- CLONACIÓN AUTOMÁTICA DE PROGRESIÓN PARA NUEVAS UNIDADES
CREATE OR REPLACE FUNCTION public.clonar_progresion_nueva_unidad()
RETURNS TRIGGER AS $$
DECLARE
  v_base_unidad_id integer;
BEGIN
  SELECT id INTO v_base_unidad_id
  FROM public.unidades
  WHERE rama = NEW.rama AND id <= 6
  ORDER BY id ASC
  LIMIT 1;

  IF v_base_unidad_id IS NOT NULL AND NEW.id != v_base_unidad_id THEN
    INSERT INTO public.progresion_etapas (unidad_id, nombre, orden, rango_edad, color_etapa, descripcion, imagen_url)
    SELECT NEW.id, nombre, orden, rango_edad, color_etapa, descripcion, imagen_url
    FROM public.progresion_etapas
    WHERE unidad_id = v_base_unidad_id
    ON CONFLICT (unidad_id, nombre) DO NOTHING;

    INSERT INTO public.progresion_objetivos (area_id, unidad_id, etapa_id, rango_edad, texto_infantil, texto_terminal)
    SELECT area_id, NEW.id, NULL, rango_edad, texto_infantil, texto_terminal
    FROM public.progresion_objetivos
    WHERE unidad_id = v_base_unidad_id;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_clonar_progresion_nueva_unidad ON public.unidades;
CREATE TRIGGER trg_clonar_progresion_nueva_unidad
AFTER INSERT ON public.unidades
FOR EACH ROW
EXECUTE FUNCTION public.clonar_progresion_nueva_unidad();
