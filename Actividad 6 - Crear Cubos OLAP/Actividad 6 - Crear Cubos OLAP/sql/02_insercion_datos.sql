-- Alternativa SQL a Spoon: NO es necesario si se ejecuta carga_ventas.ktr.
BEGIN;
INSERT INTO public.ventas_simulacion_olap (trimestre, ciudad, categoria, ventas) VALUES
  ('Q1','Quito','Laptops',45000),
  ('Q1','Quito','Smartphones',30000),
  ('Q1','Guayaquil','Laptops',50000),
  ('Q1','Guayaquil','Smartphones',40000),
  ('Q2','Quito','Laptops',52000),
  ('Q2','Quito','Smartphones',35000),
  ('Q2','Guayaquil','Laptops',60000),
  ('Q2','Guayaquil','Smartphones',48000)
ON CONFLICT (trimestre, ciudad, categoria) DO UPDATE SET ventas=EXCLUDED.ventas;
COMMIT;
