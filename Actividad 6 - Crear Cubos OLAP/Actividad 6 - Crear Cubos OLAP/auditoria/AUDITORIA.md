# Auditoría técnica del proyecto Pentaho

## Alcance y fuentes

Se contrastó la estructura con las instrucciones de Canvas aportadas en el chat y con la matriz de la página 3 de la guía UTI. Se utilizó el motor Pan de la distribución adjunta `pdi-ce-11.0.0.2-294.zip` (versión 11.0.0.2-294), Java 21 y el controlador PostgreSQL 42.7.11 incluido. La prueba de conexión a una base local del usuario no se ha realizado, porque no se dispone del servidor ni sus credenciales. En su lugar se realizó una prueba de integración controlada con HSQLDB 2.3.2 y una copia de las transformaciones adaptada solo para esa base. Los archivos entregados conservan la conexión PostgreSQL. Los logs registran el entorno de auditoría, no el laboratorio del estudiante.

## Resultados de la revisión

| Control | Resultado | Evidencia |
|---|---|---|
| Fidelidad a los datos originales | Conforme: 8 combinaciones únicas y total 360000 | `datos/ventas.csv`, `resultados/control_ventas.csv` |
| Formato y lectura de las 3 transformaciones KTR | Conforme: cargadas mediante API de PDI 11; pasos y enlaces resueltos | `06_metadatos_pdi.log` |
| Resolución de conexión PostgreSQL y JDBC | Conforme en metadatos: `jdbc:postgresql://localhost:5432/actividad6_olap`, `org.postgresql.Driver` cargable; servidor no probado | `06_metadatos_pdi.log` |
| Ejecución real del flujo CSV → Group By → CSV, sin base | Conforme: Pan código de salida 0, 8 registros, 360000.00, 0 errores | `01_control_pan.log` |
| Carga CSV → Insert/Update y recarga | Conforme en copia de prueba HSQLDB: 8 inserciones; segunda ejecución 0 nuevas inserciones; 8 filas en total, sin errores | `02_carga_prueba_hsqldb.log`, `03_recarga_prueba_hsqldb.log` |
| Exportación de agregaciones | Conforme en copia HSQLDB con vista equivalente mediante UNION ALL: Pan 27 filas, 0 errores. Comparación independiente de las 27 celdas y subtotales contra el CSV original: coincidencia exacta | `04_cubo_prueba_hsqldb.log`, `cubo_ventas_prueba_hsqldb.csv` |
| Esquema Mondrian XML | Conforme: parser Mondrian de la distribución reconoce un cubo, 3 dimensiones y 1 medida | `mondrian/ElectroIndoamerica.xml` |
| Consultas MDX | Conforme en Mondrian conectado a HSQLDB de prueba; se ajustaron únicamente mayúsculas de identificadores físicos para HSQLDB. Total 360000, Slice 162000, Dice 70000 y Pivot correcto | `05_mdx_prueba_hsqldb.log` |
| Contraseñas y rutas | Sin credenciales reales; parámetros de conexión y rutas relativas a la transformación. Ruta del proyecto con espacios validada en la ejecución del control | Archivos KTR |
| SQL PostgreSQL DDL/DML y CUBE | Revisión estática y contraste matemático; ejecución nativa pendiente, ya que no existe un servidor PostgreSQL accesible en el entorno de auditoría | `sql/` |
| Publicación BI Server | No ejecutada; se entrega esquema MDX/Mondrian preparado, no una instalación BI Server | `mondrian/` |

## Incidencias detectadas y correcciones

1. La salida CSV del primer ensayo rellenaba campos de texto hasta una longitud fija. Se eliminaron las longitudes de salida de los campos de texto; el ensayo posterior produjo etiquetas sin espacios de relleno y se verificaron las 27 filas.
2. En el primer ensayo de integración, HSQLDB 2.3.2 no aceptó la sintaxis PostgreSQL `GROUP BY CUBE`. Se sustituyó **solo en la base de prueba** por ocho agrupaciones equivalentes mediante UNION ALL. Se mantuvo `CUBE` en el SQL PostgreSQL entregado. Por ello la prueba no valida la ejecución SQL nativa de PostgreSQL.
3. Una copia temporal de prueba generó una declaración XML `utf8` que Pan rechazó; se corrigió a `utf-8`. Los KTR definitivos utilizan `utf-8` válido y fueron cargados por la API de PDI.
4. Los datos de la guía están agregados por trimestre, ciudad y categoría. No existen filas detalladas con fecha, sucursal, producto, vendedor, costos, cantidades o descuentos. Para evitar falsificar datos, se implementó una tabla agregada separada del modelo estrella detallado. El drill-down mensual y los KPI no producen valores numéricos hasta que se carguen datos detallados. El cálculo de ventas netas supone que el monto está antes del descuento y el descuento es porcentual.
5. La distribución de PDI incluye Mondrian, pero no se ha confirmado una instancia de Pentaho BI Server instalada en el laboratorio. Se incluye el esquema del cubo y consultas MDX verificadas con un motor de prueba, sin afirmar que se han publicado.

## Correspondencia con la asignación

- Configuración de entorno Pentaho: transformaciones compatibles con la versión adjunta, conexión parametrizada y controlador identificado. La configuración del laboratorio requiere introducir credenciales reales.
- Creación de fuentes analíticas: fuente CSV, carga a PostgreSQL, vista CUBE y esquema Mondrian.
- Ejercicios 1 y 2: modelo estrella detallado y jerarquías, sin datos de detalle inventados.
- Ejercicio 3: Slice, Dice, Pivot, Roll-up y CUBE reproducibles; Drill-down de año a mes resuelto conceptualmente y con SQL, sin resultado numérico por falta de datos.
- Ejercicio 4: tres consultas KPI con limitaciones expresas.
- Ejercicio 5: diferenciación ROLAP/MOLAP explicada en README.
- Informe Word de Canvas: no se incluye el informe final de entrega en este paquete, porque se solicitó exclusivamente el proyecto de Pentaho. Se deben añadir evidencias de la ejecución local al informe individual.

**Dictamen:** conforme con la preparación técnica de los archivos y con las pruebas de PDI y Mondrian realizadas. No se detectaron errores pendientes en la estructura de las transformaciones ni discrepancias numéricas en los datos probados. Validación condicionada a la conexión real con PostgreSQL 15+, permisos locales y eventual publicación de cubos en Pentaho BI Server. No se ha subido el proyecto a GitHub ni a Canvas.
