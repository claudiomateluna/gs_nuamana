-- Migration: Corregir caracteres corruptos por codificación en perfiles
UPDATE public.perfiles
SET religion = 'Católica'
WHERE religion LIKE 'Cat%lica' OR religion LIKE '%??%';

UPDATE public.perfiles
SET nombres = REPLACE(nombres, '??', 'í')
WHERE nombres LIKE '%??%';

UPDATE public.perfiles
SET apellidos = REPLACE(apellidos, '??', 'í')
WHERE apellidos LIKE '%??%';
