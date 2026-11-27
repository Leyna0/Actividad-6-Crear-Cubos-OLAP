-- Ejecutar en actividad6_olap (PostgreSQL 15+). No elimina tablas ni registros.
BEGIN;
CREATE TABLE IF NOT EXISTS public.dim_tiempo (
  sk_tiempo integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  fecha date NOT NULL UNIQUE,
  anio integer GENERATED ALWAYS AS (EXTRACT(YEAR FROM fecha)::integer) STORED,
  trimestre integer GENERATED ALWAYS AS (EXTRACT(QUARTER FROM fecha)::integer) STORED,
  mes integer GENERATED ALWAYS AS (EXTRACT(MONTH FROM fecha)::integer) STORED
);
CREATE TABLE IF NOT EXISTS public.dim_ubicacion (
  sk_ubicacion integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_sucursal integer NOT NULL UNIQUE, nombre_sucursal varchar(100) NOT NULL,
  ciudad varchar(60) NOT NULL, provincia varchar(60) NOT NULL
);
CREATE TABLE IF NOT EXISTS public.dim_producto (
  sk_producto integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_producto integer NOT NULL UNIQUE, nombre_producto varchar(100) NOT NULL,
  categoria_producto varchar(100) NOT NULL, subcategoria varchar(100)
);
CREATE TABLE IF NOT EXISTS public.dim_vendedor (
  sk_vendedor integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_vendedor integer NOT NULL UNIQUE, nombre_vendedor varchar(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS public.fact_ventas (
  id_venta bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  sk_tiempo integer NOT NULL REFERENCES public.dim_tiempo(sk_tiempo),
  sk_ubicacion integer NOT NULL REFERENCES public.dim_ubicacion(sk_ubicacion),
  sk_producto integer NOT NULL REFERENCES public.dim_producto(sk_producto),
  sk_vendedor integer NOT NULL REFERENCES public.dim_vendedor(sk_vendedor),
  monto_total numeric(12,2) NOT NULL CHECK (monto_total >= 0),
  cantidad_vendida integer NOT NULL CHECK (cantidad_vendida > 0),
  costo_unitario numeric(12,2) NOT NULL CHECK (costo_unitario >= 0),
  descuento_aplicado numeric(5,2) NOT NULL CHECK (descuento_aplicado BETWEEN 0 AND 100)
);
CREATE INDEX IF NOT EXISTS idx_ventas_tiempo ON public.fact_ventas(sk_tiempo);
CREATE INDEX IF NOT EXISTS idx_ventas_ubicacion ON public.fact_ventas(sk_ubicacion);
CREATE INDEX IF NOT EXISTS idx_ventas_producto ON public.fact_ventas(sk_producto);
CREATE INDEX IF NOT EXISTS idx_ventas_vendedor ON public.fact_ventas(sk_vendedor);
-- Grano agregado de la matriz de la página 3: trimestre, ciudad, categoría.
CREATE TABLE IF NOT EXISTS public.ventas_simulacion_olap (
  trimestre varchar(2) NOT NULL,
  ciudad varchar(60) NOT NULL,
  categoria varchar(100) NOT NULL,
  ventas numeric(12,2) NOT NULL CHECK (ventas >= 0),
  PRIMARY KEY (trimestre, ciudad, categoria)
);
CREATE OR REPLACE VIEW public.cubo_ventas_olap AS
SELECT trimestre, ciudad, categoria, SUM(ventas) AS ventas_totales
FROM public.ventas_simulacion_olap
GROUP BY CUBE (trimestre, ciudad, categoria);
COMMIT;
