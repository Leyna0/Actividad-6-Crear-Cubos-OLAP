# Actividad 6 - Crear Cubos OLAP

**ElectroIndoamérica | PostgreSQL 15+ y Pentaho PDI 11 (Spoon)**

Proyecto práctico de preparación, carga y análisis multidimensional de los datos de la Guía Práctica de Construcción de Cubos OLAP y Lógica de Negocio (UTI), página 3. Se utilizan los ocho registros reales de la matriz del ejercicio, sin generar ventas ficticias.

## 1. Archivos

- `pentaho/validar_datos.ktr`: CSV File Input → Group By → Text File Output. Control independiente del origen, sin conexión a PostgreSQL. Genera `resultados/control_ventas.csv` (8 registros y 360000.00).
- `pentaho/carga_ventas.ktr`: CSV File Input → Insert/Update. Carga repetible, con clave compuesta trimestre, ciudad, categoría. Inserta si no existe y actualiza la venta si cambió. No borra otras filas.
- `pentaho/agregaciones_olap.ktr`: Table Input → Text File Output. Extrae la vista relacional de agregaciones `cubo_ventas_olap` y genera `resultados/cubo_ventas.csv` (27 filas esperadas).
- `datos/ventas.csv`: matriz original de ventas, UTF-8.
- `sql/01_creacion_tablas.sql`: esquema en estrella detallado, tabla de simulación agregada y vista `GROUP BY CUBE`.
- `sql/02_insercion_datos.sql`: alternativa SQL a la carga de Spoon; no hace falta ejecutarlo si se utiliza PDI.
- `sql/03_consultas_olap.sql`: Slice, Dice, Drill-down, Pivot, Roll-up y controles.
- `sql/04_indicadores_kpi.sql`: fórmulas SQL de los tres KPI; requieren datos detallados.
- `mondrian/ElectroIndoamerica.xml`: esquema ROLAP Mondrian, con cubo `Ventas`, tres dimensiones y una medida aditiva. Se incluye para un entorno OLAP compatible; no es una transformación de Spoon ni está publicado en un servidor BI.
- `mondrian/consultas.mdx`: consultas de ejemplo para un cliente MDX compatible.
- `auditoria/AUDITORIA.md`: pruebas, resultados, incidencias y límites de verificación.

## 2. Ejecutar en la computadora local

1. Extraer **todo** el ZIP, conservando la estructura de carpetas. Colocar la carpeta `Actividad 6 - Crear Cubos OLAP` en la ubicación local deseada. Si ya existe una carpeta con ese nombre, integrar los archivos sin sobrescribir trabajo propio que se desee conservar.
2. Abrir pgAdmin y crear la base `actividad6_olap` en PostgreSQL 15 o superior (si ya existe, utilizarla si tiene el esquema compatible). Abrir Query Tool conectado a esa base y ejecutar `sql/01_creacion_tablas.sql`. No se elimina ninguna tabla existente. Si ya hay datos adicionales en la tabla de simulación, los totales pueden diferir; para reproducir el ejercicio se debe usar una base limpia o verificar que contiene solamente los ocho registros de la guía.
3. Abrir Spoon de la distribución `pdi-ce-11.0.0.2-294.zip` previamente proporcionada. En Linux, desde su carpeta extraída `data-integration`, ejecutar `sh spoon.sh`. El archivo ZIP de la aplicación incluye `lib/postgresql-42.7.11.jar`; no es necesario descargar un JDBC adicional para esa versión.
4. En Spoon, File → Open, abrir `pentaho/validar_datos.ktr`. Ejecutar con Run (F8). Revisar los indicadores: 8 filas leídas y sin errores. El archivo de control queda en `resultados/control_ventas.csv`. Este control ya fue ejecutado durante la auditoría y se incluye el archivo resultante.
5. Abrir `pentaho/carga_ventas.ktr`. Ejecutar con Run (F8), seleccionar ejecución local e introducir los parámetros de conexión en la ventana de ejecución, según las propiedades del servidor de pgAdmin:

| Parámetro | Valor predeterminado | Ajuste local |
|---|---|---|
| PG_HOST | localhost | Host accesible desde Spoon |
| PG_PORT | 5432 | Cambiar a 5433 si ese es el puerto publicado por Docker |
| PG_DATABASE | actividad6_olap | Nombre de la base |
| PG_USER | postgres | Usuario real con permisos |
| PG_PASSWORD | vacío | Introducir contraseña local |

No guardar contraseñas en los archivos ni en GitHub. La conexión `PostgreSQL_OLAP` está incorporada en las dos transformaciones que requieren base de datos. Si se utiliza un nombre de servidor de Docker interno en pgAdmin, Spoon ejecutado fuera del contenedor necesita el host y puerto accesibles desde Ubuntu. La prueba de conexión en el editor puede requerir establecer primero los parámetros; ejecutar la transformación con los valores reales.

6. En pgAdmin verificar `SELECT COUNT(*), SUM(ventas) FROM public.ventas_simulacion_olap;` (8 y 360000.00). Ejecutar nuevamente `carga_ventas.ktr` para comprobar que no duplica filas.
7. Abrir `pentaho/agregaciones_olap.ktr` en Spoon y ejecutar con los mismos cinco parámetros. El CSV de resultados se escribe en `resultados/cubo_ventas.csv`. Los rótulos TODOS/TODAS identifican subtotales y el total general. No sumar toda la salida del cubo, porque contiene agregaciones de distintos niveles superpuestas.
8. Ejecutar `sql/03_consultas_olap.sql` y `sql/04_indicadores_kpi.sql` en pgAdmin. La tabla `fact_ventas` detallada se deja vacía por falta de datos individuales. No es un error que los KPI y el drill-down mensual no produzcan valores numéricos.
9. Si el laboratorio exige un cubo navegable MDX, importar `mondrian/ElectroIndoamerica.xml` en un entorno Mondrian compatible, crear una fuente JDBC con los mismos datos de conexión y ejecutar cada consulta de `consultas.mdx`. Spoon prepara datos y realiza agregaciones, pero no publica por sí solo un cubo BI. La publicación en Pentaho BI Server/Schema Workbench debe hacerse en el entorno del laboratorio; no se incluye dicho servidor.
10. Para el informe Word solicitado en Canvas, capturar las ejecuciones reales de Spoon y pgAdmin de la computadora local. No utilizar los logs de la auditoría como si fueran capturas del equipo del estudiante. Se puede versionar la carpeta con Git en el repositorio de Leyna0; la publicación no se ha realizado desde aquí.

## 3. Modelo y resultados

El diseño detallado solicitado tiene `fact_ventas` y las dimensiones `dim_tiempo`, `dim_ubicacion`, `dim_producto` y `dim_vendedor`, relacionadas por claves sustitutas. Granularidad propuesta: detalle de venta de un producto en una fecha, sucursal y vendedor. Las jerarquías son año → trimestre → mes → día; provincia → ciudad → sucursal; categoría → subcategoría → producto. No se han inventado fechas, sucursales, vendedores, cantidades, descuentos ni costos.

El cubo ejecutable de esta práctica utiliza exclusivamente la matriz agregada en `ventas_simulacion_olap` (trimestre, ciudad y categoría; medida SUM de ventas). Es un cubo relacional de grano agregado, independiente del modelo estrella detallado. El modelo Mondrian utiliza dimensiones degeneradas de esa tabla. La vista SQL obtiene las ocho combinaciones de conjuntos de agrupación y 27 filas a partir de los ocho datos de la guía. Se utiliza ROLAP, no MOLAP. No es posible hacer drill-down de año a mes con los registros disponibles; el script contiene las consultas conceptuales para cuando existan fechas individuales.

| Resultado esperado | USD |
|---|---:|
| Total general | 360000.00 |
| Slice Quito | 162000.00 |
| Dice Q1 Smartphones | 70000.00 |
| Pivot Guayaquil Q1 / Q2 | 90000.00 / 108000.00 |
| Pivot Quito Q1 / Q2 | 75000.00 / 87000.00 |

El cálculo de ventas netas supone monto bruto y descuento porcentual; la guía no define explícitamente estas condiciones. Los KPI requieren información no proporcionada. Para el caso de debate de la guía, MOLAP puede favorecer la velocidad mediante agregaciones precalculadas, con costos de almacenamiento y actualización; el proyecto utiliza ROLAP por su implementación en PostgreSQL.

**Estado:** archivos preparados y auditados. Falta la ejecución contra PostgreSQL local y la publicación en BI Server, si el docente la exige. Véase la auditoría incluida.
