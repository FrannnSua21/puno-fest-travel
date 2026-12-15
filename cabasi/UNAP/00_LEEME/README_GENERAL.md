# UNAP — Plan de contingencia de ciberseguridad y continuidad operativa

## Qué se rehizo

Este paquete reemplaza el expediente UNAP anterior. Se retiraron los documentos sanitarios ajenos al propósito. El plan nuevo está construido a partir del PDF original CABACI que proporcionaste, y usa la Resolución Rectoral N.° 0538-2024-R-UNA únicamente como evidencia institucional complementaria sobre el Comité de Gobierno Digital.

## Estado

Es una **propuesta académica de plan**, no un plan institucional oficial ni aprobado por la UNAP. No afirma que los controles, el SGSI, los canales, la estructura, contactos o aplicaciones internas estén implementados actualmente. La resolución rectoral acredita lo que estableció en 2024; la vigencia actual debe validarse.

## Archivos y carpetas

- `00_LEEME/`: este README y resumen ejecutivo PDF.
- `01_PLAN_DE_CONTINGENCIA/`: plan completo en PDF y Markdown editable.
- `02_ANEXOS_OPERATIVOS/`: ficha de servicio y continuidad, bitácora de incidente y ejercicio de mesa, cada uno en Markdown y compilados en un PDF.
- `03_FUENTES_UNAP/`: PDF CABACI original, Resolución Rectoral 0538-2024-R-UNA y enlaces de consulta.
- `04_MARCO_NORMATIVO/`: textos oficiales adjuntos del D. Leg. 1412 y Leyes 29733, 30096 y 30220; índice de referencias.
- `05_MATRICES_Y_FORMATOS/`: libro Excel con RACI, niveles de activación, escenarios, trazabilidad, ficha de servicios, bitácora y plantilla en blanco de contactos.
- `06_INVENTARIO/`: inventario de archivos y SHA-256 de PDFs.
- `07_AMENAZAS_Y_RIESGOS/`: identificación y matriz preliminar de riesgos, más dos alertas oficiales del CNSD/PCM en PDF.

## Cómo se fundamenta

El plan sigue los temas del original CABACI: prioridades y activos (pp. físicas 8–10), datos y medidas de protección (11–13), roles/canales/respuesta (14–16), arquitectura e inventario (18–24), escenarios de riesgo (25–30), proveedores (31–34) e implementación/mejora (35–36). `KIT_OPERATIVO.xlsx`, hoja `Trazabilidad`, hace la correspondencia detallada.

## Alcance de las fuentes

El PDF CABACI advierte que portal, Campus Virtual e Intranet son puntos visibles, no prueba de arquitectura, proveedor, controles o datos internos. También recomienda autorización para pruebas técnicas. Por eso este paquete no realiza ni describe pruebas intrusivas.

La R.R. 0538-2024-R-UNA es una fuente institucional pública complementaria que constituye un Comité de Gobierno Digital y le asigna funciones relativas a seguridad digital y SGSI. No demuestra el estado operativo actual del SGSI ni reemplaza las resoluciones posteriores.

Las alertas CNSD 221-2026 y 220-2026 aportan evidencia oficial de amenazas observadas en el entorno digital peruano. La carpeta `07_AMENAZAS_Y_RIESGOS/` identifica las amenazas y registra riesgos condicionales. No hay evidencia en estas fuentes de que la UNAP use los productos mencionados ni haya sufrido esos ataques: probabilidad y nivel de riesgo quedan pendientes de validación institucional.

## No inventado deliberadamente

- No se fija RTO/RPO o tiempos de notificación sin aprobación/evidencia.
- No se inventan teléfonos, correos, proveedores, infraestructura, copias, controles o niveles de servicio.
- No se asignan artículos de las leyes como si CABACI los citara; el PDF original no los especifica.
- Los roles y puntos de activación requieren validación por la UNAP.

Completar los campos de los anexos, confirmar autoridades/canales y aprobar el documento antes de utilizarlo en una contingencia. El canal público oficial para solicitar documentos faltantes está enlazado en `03_FUENTES_UNAP/FUENTES_Y_ENLACES.md`.
