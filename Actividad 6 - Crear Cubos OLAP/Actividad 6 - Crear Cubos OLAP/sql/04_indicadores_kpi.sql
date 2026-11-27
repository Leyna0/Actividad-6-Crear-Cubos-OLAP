-- No constan cantidades, costos ni descuentos por venta en la guía.
-- Los resultados serán NULL o sin filas hasta disponer de datos detallados.
-- Monto total se interpreta como importe bruto y descuento como porcentaje.
SELECT SUM(monto_total - cantidad_vendida * costo_unitario) AS margen_utilidad_bruta FROM public.fact_ventas;
SELECT p.categoria_producto, ROUND(AVG(f.descuento_aplicado),2) AS descuento_promedio FROM public.fact_ventas f JOIN public.dim_producto p USING(sk_producto) GROUP BY p.categoria_producto;
SELECT ROUND(SUM(monto_total*(1-descuento_aplicado/100)),2) AS ventas_netas FROM public.fact_ventas;
