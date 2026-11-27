-- Ejecutar después de carga_ventas.ktr. Resultados de referencia: guía p.3.
SELECT * FROM public.cubo_ventas_olap ORDER BY trimestre, ciudad, categoria;
-- A. Slice: Quito, 162000.
SELECT ciudad, SUM(ventas) AS ventas_totales FROM public.ventas_simulacion_olap
WHERE ciudad='Quito' GROUP BY ciudad;
-- B. Dice: Smartphones Q1, 70000.
SELECT trimestre, categoria, SUM(ventas) AS ventas_totales FROM public.ventas_simulacion_olap
WHERE trimestre='Q1' AND categoria='Smartphones' GROUP BY trimestre,categoria;
-- C. Drill-down: año -> mes. No hay fechas individuales en la guía.
SELECT t.anio, SUM(f.monto_total) FROM public.fact_ventas f JOIN public.dim_tiempo t USING(sk_tiempo) GROUP BY t.anio ORDER BY t.anio;
SELECT t.anio, t.mes, SUM(f.monto_total) FROM public.fact_ventas f JOIN public.dim_tiempo t USING(sk_tiempo) GROUP BY t.anio,t.mes ORDER BY t.anio,t.mes;
-- D. Pivot.
SELECT ciudad, SUM(ventas) FILTER(WHERE trimestre='Q1') AS ventas_q1,
SUM(ventas) FILTER(WHERE trimestre='Q2') AS ventas_q2, SUM(ventas) AS total
FROM public.ventas_simulacion_olap GROUP BY ciudad ORDER BY ciudad;
-- Roll-up: 7 filas; gran total 360000.
SELECT trimestre, ciudad, SUM(ventas) AS ventas_totales FROM public.ventas_simulacion_olap GROUP BY ROLLUP(trimestre, ciudad) ORDER BY trimestre, ciudad;
-- Controles: 8 registros / 360000.00, 27 filas de cubo.
SELECT COUNT(*) AS registros, SUM(ventas) AS ventas_totales FROM public.ventas_simulacion_olap;
SELECT COUNT(*) AS filas_cubo FROM public.cubo_ventas_olap;
