# Expediente documental — Primera etapa de la metodología CABACI - UNAP

**Documento base:** `01_DOCUMENTO_ORIGINAL/documento_original.pdf` (36 páginas físicas; fechado 6 de octubre de 2026).
**Fecha de recopilación:** 9 de noviembre de 2026.
**Alcance:** análisis página por página, rastreo de referencias nombradas, adquisición de fuentes oficiales descargables y documentación explícita de lo que no se pudo localizar/verificar.

## Hallazgos principales y límites

- El PDF no contiene una bibliografía final con URLs bibliográficas, ni cita artículos/incisos/numerales específicos de las leyes. Nombra siete normas peruanas; las páginas de uso y detalles están en las fichas y la matriz.
- Se descargaron cinco documentos PDF del repositorio oficial del Congreso: Leyes 27658, 29733, 30096 y 30220, y D. Leg. 1412. Son documentos oficiales de origen; el texto extraído no permitió leer artículos por ser escaneos. No son consolidaciones de modificatorias.
- No se descargó el texto oficial directo de los D.S. 029-2021-PCM ni 016-2024-JUS. Se indica el portal oficial de El Peruano y los portales ministeriales para localizarlos.
- No se atribuyen artículos como usados: el PDF no menciona números de artículos, incisos o disposiciones. Tampoco se declara vigencia consolidada: se requiere comprobar modificatorias y texto vigente con asesoría jurídica.
- El PDF no proporciona evidencia institucional de controles, proveedores, arquitectura, activos, pólizas o canales de respuesta. Los casos y las tablas son expresamente propuestas/ilustraciones.
- Se identificaron 14 tablas y una figura conceptual; no se encontraron datasets estadísticos ni anexos independientes.

## Contenido de cada carpeta

- `00_LEEME/`: esta guía en Markdown y PDF.
- `01_DOCUMENTO_ORIGINAL/`: el PDF recibido y el prompt que describe la tarea.
- `02_LEYES_Y_NORMATIVAS/`: índice de siete normas, siete fichas individuales y cinco PDFs oficiales descargados. Las fichas de reglamentos explican cómo consultar los textos no descargados.
- `03_REGLAMENTOS_Y_DIRECTIVAS/`: reglamentos citados y límites de localización; constancia de que no se identifican resoluciones/directivas internas concretas.
- `04_FUENTES_BIBLIOGRAFICAS/`: referencias técnicas, URLs, ediciones conocidas, reemplazos/estado editorial y PDFs NIST relacionados. No se incluye ISO con copyright comercial.
- `05_INSTITUCIONES_Y_FUENTES_OFICIALES/`: instituciones y páginas públicas nombradas, resultado de consulta y límite de lo que una portada pública permite concluir.
- `06_DATOS_TABLAS_Y_ANEXOS/`: inventario de tablas/figura y nota sobre datos/anexos.
- `07_REFERENCIAS_Y_ENLACES/`: lista de enlaces, estado de comprobación, bibliografía reconstruida con cautela y matriz de trazabilidad de las 36 páginas físicas.
- `08_INVENTARIO_GENERAL/`: índice de archivos incluido y huellas SHA-256 de PDFs.

## Cómo leer la matriz

`07_REFERENCIAS_Y_ENLACES/MATRIZ_DE_TRAZABILIDAD.xlsx` tiene una fila por página física. `Página impresa` refleja la paginación del documento (página física menos seis desde el inicio del cuerpo); páginas preliminares se identifican como tales. La columna de artículos dice `No indicado en el PDF` cuando la fuente se menciona pero no se cita una disposición específica. Las filas sin fuente externa identificada se señalan así; no se rellenan con documentos relacionados como si fueran fuentes usadas.

## Archivos normativos y fechas

Las fechas de publicación indicadas en el índice corresponden a los actos citados. El repositorio del Congreso respondió con PDF para las cinco normas descargadas. Para los dos decretos supremos se proporciona búsqueda oficial, no una copia no verificada. La copia de una ley original no acredita por sí sola el estado jurídico consolidado en 2026.

## Verificación de enlaces

El reporte `ENLACES_OFICIALES.md` distingue respuestas exitosas, redirecciones, páginas de autenticación y fallos de transporte. La comprobación de disponibilidad es puntual (9-11-2026); no garantiza permanencia futura. Las URL originales completas de las claves bibliográficas no están impresas en el PDF y, por tanto, la reconstrucción es explícita.

## Elementos no conseguidos o no verificables

1. PDF directo oficial de ambos reglamentos (D.S. 029-2021-PCM y D.S. 016-2024-JUS): consultar El Peruano por número/año.
2. Resoluciones/directivas internas de UNA Puno: no se identifican por número/título y no se presume que existan.
3. Artículos, incisos y numerales legales usados: el PDF no los cita.
4. Bibliografía y URLs originales: ausentes del PDF; se reconstruyeron títulos a partir de claves internas.
5. Vigencia consolidada y modificatorias de las leyes: no determinadas.
6. Página principal UNA Puno y OCS Inventory: no se pudieron verificar desde esta sesión; se conservan como referencias citadas y se anota el fallo.
7. Contratos, proveedores, datos estadísticos, anexos, arquitectura, inventario real, contactos confirmados y póliza de ciberseguro: no localizados y el PDF no los presenta como hechos comprobados.

## Integridad

El inventario interno incluye el hash SHA-256 de cada PDF. El ZIP se entrega en la carpeta `cabasi` como archivo hermano de esta carpeta y no se incluye a sí mismo dentro del inventario.
