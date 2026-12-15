from __future__ import annotations

import hashlib
import shutil
import textwrap
import zipfile
from pathlib import Path

from build_cabaci_expediente import make_xlsx


ROOT = Path(r"C:\CODIGOS\Flutter Apps\aplicativo\apk\cabasi")
PACKAGE = ROOT / "UNAP"
ZIP_PATH = ROOT / "UNAP.zip"
SOURCES = Path(
    r"C:\Users\franc\.copilot\session-state\45342ae9-065a-47b6-b997-d0f39d45cd94\unap-plan-sources"
)


PLAN = r"""# Plan de contingencia de ciberseguridad y continuidad operativa
## Universidad Nacional del Altiplano de Puno (UNAP) — propuesta académica basada en CABACI

**Versión:** 1.0 — propuesta para revisión y aprobación institucional  
**Fecha de elaboración:** 9 de noviembre de 2026  
**Estado:** borrador académico; no aprobado ni emitido por la UNAP  
**Base de trabajo:** “Primera etapa de la metodología CABACI - UNAP”, PDF fuente adjunto  
**Ámbito:** interrupciones, incidentes de seguridad digital y recuperación de servicios universitarios

> **Aviso de uso.** Este documento adapta las prioridades, activos hipotéticos, escenarios de riesgo, responsabilidades y recomendaciones del PDF CABACI entregado. No es un plan institucional vigente, no acredita controles ni canales ya implementados y no reemplaza la aprobación de las autoridades, el análisis jurídico ni los procedimientos técnicos internos. Los roles, contactos, servicios, prioridades y objetivos de recuperación deben ser validados antes de usarlo durante un incidente.

## 1. Propósito y resultados esperados

El plan establece una respuesta coordinada para proteger a las personas y la información, sostener o recuperar funciones académicas y administrativas esenciales y aprender de incidentes que afecten servicios digitales de la Universidad. Sirve como plantilla institucional para:

1. reconocer un incidente o interrupción y comunicarlo por un canal que la Universidad designe;
2. asignar dirección y responsables sin confundir la respuesta técnica, las decisiones académicas, la privacidad y la comunicación pública;
3. priorizar recuperación según impacto en docencia, matrícula, calificaciones, trámites, investigación y gestión;
4. contener el impacto de forma proporcional, preservar evidencia y evitar cambios destructivos o no autorizados;
5. restablecer servicios solo después de comprobar integridad, acceso autorizado y funcionamiento;
6. registrar decisiones, notificaciones, tareas pendientes y lecciones para corregir el plan.

El plan considera confidencialidad, integridad y disponibilidad. La indisponibilidad no es el único impacto: una alteración de avisos, expedientes, notas, identidades o datos personales también puede ser crítica.

## 2. Alcance y exclusiones...

### 2.1 En alcance

- Portal institucional `unap.edu.pe`, Campus Virtual (`campus.unap.edu.pe`) e Intranet (`intranet.unap.edu.pe`), como puntos de acceso observados públicamente en el documento base. Sus sistemas, datos, alojamiento, identidad y proveedores requieren confirmación interna.
- Sistemas académicos y administrativos, correo e identidad, investigación, biblioteca, repositorios, redes, servidores, nube, endpoints, almacenamiento y respaldos, solo en cuanto la UNAP los confirme en su inventario.
- Incidentes de ciberseguridad, indisponibilidad tecnológica, pérdida/corrupción de información, fallo de proveedor o infraestructura, eventos físicos que afecten la tecnología y continuidad académica/administrativa.
- Personal, estudiantes, docentes, autoridades, unidades y proveedores en la medida en que la institución los incorpore formalmente.

### 2.2 Exclusiones y límites

- No incluye instrucciones de intrusión, escaneo, explotación o pruebas sobre sistemas. Las pruebas técnicas se autorizan y ejecutan mediante procedimientos separados, con alcance, ventana y responsable aprobados.
- No sustituye planes de emergencia física, evacuación, continuidad de salud, respuesta legal, protección civil ni los planes institucionales de gestión del riesgo de desastres.
- No presume que una aplicación procese categorías de datos concretas, que dos portales compartan proveedor/arquitectura, ni que existan medidas o fallas específicas.
- No fija RTO/RPO, plazos legales, teléfonos, cuentas, proveedores, sitios alternativos ni contactos no aprobados. Se completan en los anexos y se validan.

## 3. Fundamento y trazabilidad con el PDF CABACI

El PDF fuente contextualiza la UNA Puno y desarrolla controles de estrategia, arquitectura/activos, ciberriesgos y proveedores. Este plan convierte sus recomendaciones en una propuesta operativa; no atribuye la aprobación del trabajo a la Universidad.

| Tema incorporado al plan | PDF CABACI, página física | Aplicación |
|---|---:|---|
| Procesos universitarios y activos/servicios a validar | 8–10 | Prioridad provisional y análisis de impacto |
| Datos que requieren protección y amenazas | 11 | Protección, confidencialidad y evaluación de incidentes |
| Defensa en profundidad, MFA, privilegios, registros, respaldos y restauración | 12 | Preparación y recuperación segura |
| Indicadores y revisión de activos | 13 | Registro de medidas y ejercicios |
| Responsabilidades y gobierno | 14 | Estructura de coordinación propuesta |
| Canales, escalamiento y cadena de respuesta | 15 | Reporte, activación y comunicación |
| Normativa peruana de referencia | 16 | Anexo legal; aplicabilidad a validar |
| Diseño y límites de confianza hipotéticos | 18–19 | Recuperación por dependencias verificadas |
| Inventario mínimo y control de cambios | 20–21 | Anexo de inventario operacional |
| Herramientas, límites y autorización | 22–23 | Plan no habilita pruebas técnicas por sí mismo |
| Ejemplo de activos universitarios | 24 | Catálogo inicial sujeto a validación |
| Método y escenarios de riesgo | 25–26 | Criterios de activación y escenarios |
| Priorización y tratamiento de riesgos | 27–28 | Decisiones, responsables y riesgo residual |
| Seguro cibernético y transferencia | 29–30 | No sustituye prevención ni respuesta |
| Criticidad y supervisión de proveedores | 31–34 | Coordinación y dependencia externa |
| Fases de implementación y conclusiones | 35–36 | Aprobación, ejercicios y mejora |

El documento original no especifica artículos legales, contactos institucionales confirmados, inventario técnico completo ni RTO/RPO; este plan tampoco los inventa.

## 4. Supuestos, hechos y datos por validar

### 4.1 Base documental comprobada

- El PDF CABACI presenta `unap.edu.pe`, Campus Virtual e Intranet como puntos de entrada visibles y advierte que no revela los sistemas, datos, servidores, controles ni proveedores internos.
- El PDF recomienda inventario, evaluación de impacto, respaldos protegidos y probados, MFA para accesos privilegiados/remotos, mínimo privilegio, registro de eventos y respuesta coordinada.
- La Resolución Rectoral N.° 0538-2024-R-UNA (13 de marzo de 2024), localizada en el portal de transparencia de la UNAP, constituye un Comité de Gobierno Digital e incluye funciones vinculadas a seguridad digital y al SGSI. Es evidencia de un acto y de funciones asignadas en esa fecha, no prueba de implementación ni de su composición vigente en 2026.

### 4.2 Debe verificarse antes de aprobar

1. Responsable institucional actual del plan y autoridad facultada para activarlo.
2. Resoluciones posteriores que hayan modificado el Comité de Gobierno Digital, OTI, Oficial de Seguridad de la Información o responsables de datos personales.
3. Inventario de servicios, dueños funcionales/técnicos, datos tratados, criticidad, proveedores y dependencias.
4. Canales internos y alternativos de reporte; teléfonos, correos y árbol de llamada institucionales vigentes.
5. Contratos y compromisos de proveedores, ubicaciones de respaldo, capacidades de restauración y mecanismos fuera de línea.
6. RTO/RPO y ventanas máximas tolerables, aprobados por cada dueño de proceso.
7. Obligaciones y plazos de notificación aplicables a cada incidente, confirmados por asesoría jurídica y privacidad.

Hasta completar estos datos, los anexos usan campos por llenar. No se debe retrasar una respuesta urgente por completar la plantilla.

## 5. Gobierno, coordinación y responsabilidades

La estructura siguiente es propuesta y debe contrastarse con el organigrama y las resoluciones vigentes. La R.R. N.° 0538-2024-R-UNA es referencia para el Comité de Gobierno Digital, no sustituto de la verificación actual.

| Función | Responsabilidad propuesta |
|---|---|
| Autoridad que activa | Declara el nivel de respuesta, prioriza recursos, autoriza medidas institucionales extraordinarias y aprueba mensajes de alto impacto. |
| Coordinación del incidente | Mantiene situación común, convoca responsables, registra decisiones, dependencias, tareas y criterios de cierre. |
| OTI / responsable técnico | Diagnóstico y contención técnica autorizados, cambios bajo control, recuperación, pruebas y documentación técnica. |
| Oficial de Seguridad de la Información / equipo designado | Asesorar en clasificación, riesgo, priorización, evidencia, controles y seguimiento del incidente. Confirmar titular actual. |
| Dueño funcional del servicio/proceso | Determina impacto académico/administrativo, valida datos y funciones críticas, define alternativa manual y acepta la restauración funcional. |
| Asesoría jurídica y responsable de privacidad/ODP | Evalúa obligaciones, preservación, confidencialidad, notificación a autoridades/titulares cuando corresponda y restricciones legales. |
| Comunicaciones institucionales | Emite mensajes aprobados, accesibles y consistentes; no difunde causas no confirmadas ni datos personales. |
| Abastecimiento/gestión de contratos | Facilita contactos y obligaciones contractuales; coordina al proveedor por el canal acordado. |
| Proveedor | Actúa solo en sistemas y permisos contractualmente autorizados; preserva registros acordados, informa estado y evidencia y no publica mensajes institucionales sin autorización. |
| Usuarios y unidades | Reportan pronto por canal oficial, preservan mensajes/equipos según indicación y no intentan reparar, divulgar o investigar por cuenta propia. |

Se designará un titular y suplente por función. La lista se completa y mantiene fuera de copias públicas. Para evitar dependencia en un único canal, se aprueba un mecanismo alternativo que siga disponible si correo, portal, Campus Virtual o Intranet están afectados.

## 6. Priorización y niveles de activación

La prioridad provisional se basa en los ejemplos CABACI (páginas físicas 9–10), no en una evaluación técnica de la UNAP.

### Nivel 0 — Registro y evaluación

Indicios sin impacto confirmado o evento aislado que puede gestionarse por el procedimiento operativo normal. Registrar, asignar responsable y vigilar cambios. Escalar si afecta más servicios, hay privilegios comprometidos, datos expuestos o no se recupera.

### Nivel 1 — Respuesta parcial

Un servicio o unidad presenta degradación/compromiso acotado y hay alternativas autorizadas. Convocar OTI, dueño del servicio y seguridad; fijar frecuencia de actualización y preparar activación más amplia. La autoridad designada confirma medidas que afecten a usuarios.

### Nivel 2 — Incidente institucional

Varios servicios/procesos o un proceso de alta criticidad están comprometidos; se sospecha exposición de datos personales; existe indisponibilidad prolongada; un proveedor esencial no puede sostener el servicio; o hay riesgo de propagación/alteración de registros. Activar coordinación institucional, asesoría legal/privacidad, comunicaciones y responsables de proveedores.

### Nivel 3 — Crisis institucional

Impacto amplio en docencia, trámites oficiales, identidad o información; pérdida de confianza en la integridad de registros; varios servicios esenciales inaccesibles; amenaza a personas; o necesidad de decisiones ejecutivas, comunicación pública y recursos extraordinarios. Activación por autoridad competente y coordinación ejecutiva.

**Criterio conservador:** ante duda razonable sobre datos personales, privilegios de administración, alteración de calificaciones/expedientes o posible propagación, elevar para evaluación; no esperar certeza forense para proteger a personas y servicios.

### Identificación de amenazas y riesgos — evidencia disponible

Las alertas integradas de seguridad digital del Centro Nacional de Seguridad Digital (CNSD), publicadas por la PCM, aportan evidencia oficial de amenazas observadas en el entorno digital peruano. La alerta N.° 221-2026-CNSD (09/11/2026) describe, entre otras, una vulnerabilidad de elusión de autenticación/MFA en SonicWall SonicOS SSLVPN (CVE-2026-19868) y vulnerabilidades en Linux, OpenSSH, WooCommerce y Microsoft Paint. La alerta N.° 220-2026-CNSD (07/11/2026) trata vulnerabilidades de omisión de autorización e inyección de comandos en productos Barracuda, además de vulnerabilidades en WordPress y WebKit. Los PDF oficiales y sus enlaces se incluyen en `07_AMENAZAS_Y_RIESGOS/`.

Estas fuentes acreditan que las clases de amenaza fueron reportadas por el CNSD; **no** acreditan que la UNAP use esos productos, esté expuesta, haya sufrido ataques o tenga vulnerabilidades pendientes. Por ello la evaluación institucional de probabilidad y nivel de riesgo queda **pendiente** hasta contrastar inventario, exposición, versiones, configuración y estado de parches con la OTI autorizada.

| Amenaza documentada por fuente oficial | Riesgo condicional para servicios universitarios | Estado de aplicabilidad UNAP | Validación necesaria |
|---|---|---|---|
| Elusión de autenticación/MFA en acceso remoto SonicWall SSLVPN (CVE-2026-19868), CNSD 221-2026, p. 4 | Si la institución opera el producto y la versión afectada está expuesta, acceso no autorizado podría comprometer identidad, sistemas dependientes y continuidad. | No confirmado; probabilidad/nivel no evaluados. | Inventario de perímetro y acceso remoto, producto/versión, exposición, configuración y parche aplicado. |
| Omisión de autorización e inyección de comandos en productos Barracuda, CNSD 220-2026, p. 4 | Si un componente afectado está en uso y es alcanzable, podría resultar en acceso o ejecución no autorizada, afectando confidencialidad, integridad o disponibilidad. | No confirmado; probabilidad/nivel no evaluados. | Inventario de productos, versión, función, exposición, avisos del fabricante y remediación. |
| Vulnerabilidades críticas en sistemas operativos y servicios (incluidos Linux/OpenSSH), complementos/aplicaciones (WooCommerce, WordPress, WebKit y Paint), CNSD 220/221-2026 | Si hay activos UNAP vulnerables y accesibles, la explotación podría interrumpir servicios, alterar información o facilitar acceso no autorizado. | No confirmado; probabilidad/nivel no evaluados. | Inventario de activos y versiones, dependencia de proveedor, exposición, telemetría y estado de actualizaciones. |

No se asignan puntajes ni se presenta una clasificación de riesgo institucional sin datos de activos y controles. La matriz de `07_AMENAZAS_Y_RIESGOS/MATRIZ_AMENAZAS_RIESGOS.xlsx` separa lo observado en las fuentes de la evaluación condicional; debe completarse y aprobarse por los responsables institucionales.

## 7. Procedimiento común de respuesta

### Fase A — Preparación

- Mantener este plan, contactos reservados, inventario y fichas de servicio con dueño, suplente, dependencias y proveedor.
- Acordar procedimientos de cambios, acceso de emergencia, resguardo de registros, respaldos aislados/protegidos y restauración probada.
- Definir lugares y medios alternativos de coordinación, comunicación y acceso a procedimientos; probar que funcionan fuera del sistema primario.
- Capacitar a usuarios para reportar síntomas sin compartir contraseñas, códigos MFA, tokens, información de sesión o capturas con datos personales innecesarios.
- Planificar ejercicios de mesa y pruebas de restauración autorizadas. Las pruebas no deben afectar producción sin autorización y plan de reversa.

### Fase B — Detección, reporte y registro

1. Registrar hora y zona horaria, servicio afectado, síntoma observable, alcance estimado, quién reporta y canal usado.
2. No pedir ni reenviar contraseñas, códigos de autenticación ni información personal no necesaria.
3. Asignar identificador de incidente y responsable de coordinación. Mantener bitácora de hechos, hipótesis separadas de hechos, decisiones y responsables.
4. Preservar evidencia mediante personal autorizado; registrar quién la obtuvo, cuándo, dónde se custodia y transferencias. No borrar, resetear o modificar el sistema afectado salvo instrucción autorizada para reducir un daño urgente.
5. Evaluar confidencialidad, integridad, disponibilidad, procesos afectados, personas, terceros y potencial de propagación.

### Fase C — Clasificación y activación

- Aplicar niveles 0–3; registrar fundamento y autoridad que decide.
- Identificar servicios, procesos, datos y dependencias confirmadas. Separar hechos públicos de información interna sensible.
- Convocar únicamente roles necesarios y establecer medio alternativo que no dependa del servicio comprometido.
- Definir siguiente actualización, objetivo inmediato y criterio para escalar o reducir nivel.

### Fase D — Contención segura

- La autoridad técnica designada decide medidas proporcionales para limitar daño, respetando seguridad de personas, continuidad y cambios autorizados.
- Priorizar aislamiento lógico/administrativo seguro de componentes confirmados como afectados, restricción temporal de accesos comprometidos y protección de respaldos; registrar cada decisión y efecto esperado.
- Evitar apagados, borrados, restauraciones, bloqueos masivos o cambios irreversibles sin evaluar evidencia e impacto, excepto cuando una autoridad responsable determine que la protección inmediata exige actuar y documente el motivo.
- Coordinar medidas en sistemas de proveedor conforme al contrato. No ejecutar pruebas ni cambios en sistemas de terceros sin permiso expreso.

### Fase E — Erradicación y recuperación

1. La OTI y los responsables autorizados identifican y corrigen la causa dentro del alcance confirmado; la investigación técnica detallada sigue el procedimiento institucional aprobado.
2. Seleccionar una copia de respaldo con integridad y fecha apropiadas; verificar que no esté afectada antes de usarla.
3. Recuperar primero dependencias aprobadas (por ejemplo, identidad, DNS, red, almacenamiento o aplicación) según arquitectura validada; no suponer que los tres portales comparten componentes.
4. Probar acceso por roles autorizados, integridad de datos, funciones críticas, registro/monitoreo y comunicaciones. El dueño funcional acepta el servicio antes de declarar recuperación.
5. Reabrir de manera controlada y vigilar recurrencia, errores, alertas, colas, datos duplicados o transacciones incompletas.
6. Mantener alternativa manual hasta que el servicio y la reconciliación de datos estén aceptados.

### Fase F — Comunicación, obligaciones y cierre

- La asesoría jurídica/privacidad determina, con hechos disponibles, si corresponden comunicaciones a autoridades, titulares, asegurador o terceros y qué plazos aplican. El plan no establece plazos legales universales.
- Comunicaciones prepara mensajes con hora, servicios afectados, impacto confirmado, medidas para usuarios, próximo aviso y canal alternativo. No atribuye culpables ni revela datos personales, detalles que faciliten abuso o hipótesis no validadas.
- Cerrar cuando el dueño del servicio acepta recuperación, la autoridad reduce/desactiva el nivel, el riesgo residual tiene responsable, las obligaciones se atendieron y hay plan de acciones.
- Realizar revisión posterior: línea de tiempo, decisiones, causa confirmada o pendiente, impacto, eficacia de alternativas, respaldos, proveedores y tareas con responsable/fecha.

## 8. Guías de decisión por escenario

Las guías indican coordinación y decisiones defensivas; no contienen técnicas de intrusión.

### 8.1 Indisponibilidad o alteración del portal institucional

- Confirmar la observación desde una fuente independiente y registrar hora, mensaje y páginas afectadas; no publicar capturas con datos sensibles.
- Convocar dueño del portal, OTI, seguridad y proveedor de alojamiento/dominio confirmado.
- Distinguir indisponibilidad, modificación no autorizada, error de publicación y fallo de proveedor sin asumir causa.
- Si se sospecha alteración, proteger cuentas de publicación mediante el equipo autorizado, pausar cambios editoriales de forma controlada y preservar registros.
- Activar el canal institucional alternativo aprobado para avisos, si la autoridad de comunicaciones lo decide.
- Restaurar solo una versión verificada y aprobada; dueño funcional valida autenticidad de avisos, enlaces y formularios.

### 8.2 Posible compromiso de cuenta privilegiada o acceso a Campus Virtual/Intranet

- Registrar el servicio e impacto informado; no solicitar claves ni códigos MFA.
- Convocar OTI, seguridad, dueño del servicio e identidad; determinar alcance y privilegios con procedimientos internos autorizados.
- El responsable autorizado decide revocación temporal de sesiones/credenciales, recuperación segura y revisión de accesos; proteger cuentas de recuperación y de emergencia.
- Revisar actividad pertinente y cambios realizados, preservando evidencia. No atribuir el evento a un usuario sin validar.
- Dueño del servicio valida acceso, roles, integridad y procesos afectados antes de reabrir.

### 8.3 Sospecha de malware, cifrado o pérdida de información

- Priorizar seguridad de personas y evitar conectar medios/cuentas de respaldo al entorno posiblemente afectado.
- Activar nivel institucional si se propaga, afecta respaldos o detiene un proceso crítico.
- La OTI decide aislamiento autorizado y preservación de registros; no se ejecutan herramientas improvisadas ni se limpian equipos antes de preservar evidencia.
- Verificar disponibilidad e integridad de copias desde un entorno considerado confiable por personal autorizado; determinar punto de restauración con el dueño.
- Evaluar datos personales, proveedores, dependencias y necesidad de notificación con asesoría jurídica/privacidad.
- No afirmar recuperación hasta reconciliar registros y probar funciones críticas.

### 8.4 Falla de proveedor, nube, conectividad o energía

- Confirmar servicios y procesos dependientes con inventario/contrato; registrar número de caso del proveedor y compromiso contractual vigente.
- Activar alternativas manuales solo si están aprobadas, protegen datos y tienen dueño.
- Acordar actualización y recuperación con el proveedor por contacto contractual verificado. Mantener decisiones de la UNAP bajo liderazgo institucional.
- Tras retorno, validar integridad, transacciones pendientes y controles de acceso. Documentar dependencias y acciones contractuales.

### 8.5 Sospecha de exposición de datos personales

- Limitar la distribución del reporte al grupo necesario; conservar hechos y evidencia de forma controlada.
- Informar a asesoría jurídica y al responsable/Oficial de Datos Personales designado por norma vigente.
- Identificar categorías y volumen solo mediante personal autorizado y con minimización de datos.
- No notificar públicamente ni contactar titulares desde equipos/canales no aprobados; asesoría jurídica determina obligaciones, destinatarios y plazos conforme a normativa vigente.
- Mantener una cronología de medidas para proteger a titulares y documentar la decisión de notificar o no.

### 8.6 Inconsistencia de notas, matrículas, expedientes o pagos

- Tratar la integridad como prioridad; detener de forma acotada la transacción afectada si así lo decide el dueño y la autoridad técnica.
- Conservar registros de cambio y conciliaciones; separar errores de sincronización, cambios autorizados y alteración no autorizada.
- El dueño de proceso define fuente autorizada y controles de conciliación; OTI restaura solo tras verificar procedencia e integridad.
- Informar a usuarios afectados mediante canal aprobado si hay impacto confirmado y proporcionar alternativa segura.

## 9. Continuidad académica y administrativa

Cada dueño de proceso prepara una ficha aprobada con: actividad esencial, periodo de mayor criticidad, impacto máximo tolerable, responsables, alternativa manual/temporal, datos que se registran, control de acceso, procedimiento de reconciliación y condición para finalizar la alternativa.

La alternativa manual no debe usar cuentas compartidas, hojas públicas ni canales personales no autorizados para distribuir información académica o personal. Al recuperar el servicio, conciliar folios/transacciones con doble revisión cuando corresponda y documentar discrepancias.

La prioridad inicial de CABACI sirve como hipótesis de trabajo:

1. **Alta/crítica a validar:** procesos que soportan matrícula, notas, identidad, pagos o registros oficiales, en especial durante periodos de alta demanda.
2. **Media/alta según función:** Campus Virtual e Intranet; valorar cada función y datos reales, no la URL como unidad única.
3. **Impacto institucional/reputacional:** portal y publicación de avisos oficiales; considerar integridad y disponibilidad.
4. **Transversales:** correo, autenticación, DNS, red, respaldos y proveedores pueden elevar la prioridad si permiten acceder/recuperar otros servicios.

No se declara ningún servicio como técnicamente evaluado o actualmente crítico hasta que sus dueños aprueben la valoración.

## 10. Recuperación, respaldo y objetivos de servicio

Para cada servicio se acordarán, antes de un incidente:

- **RTO:** tiempo objetivo de recuperación, aprobado por dueño de proceso y autoridad.
- **RPO:** pérdida de datos tolerable, aprobada por el dueño de la información.
- Ubicación, custodio, frecuencia, retención y protección contra alteración/borrado de las copias.
- Dependencias y orden de recuperación; proveedor, contacto contractual y alternativa.
- Evidencia de última restauración exitosa y responsable de probarla.
- Procedimiento de conciliación de datos después de un periodo fuera de línea.

La regla 3-2-1 mencionada por CABACI es una base de diseño, no una prueba de respaldo existente ni especificación suficiente por sí sola. Complementar con aislamiento/protección y pruebas de restauración acordes al riesgo. No fijar objetivos numéricos por este plan.

**Criterios mínimos de aceptación de recuperación:** dueño funcional confirma que el servicio cumple la función; usuarios/roles de prueba autorizados confirman el flujo esencial; datos reconciliados según evidencia; accesos privilegiados revisados; monitoreo y alternativa de reversa listos; riesgo residual registrado.

## 11. Comunicación y coordinación

### 11.1 Reglas

- Mantener un registro de situación único y con hora de última actualización.
- Designar portavoz por autoridad. El personal no publica en redes o medios de comunicación como vocero institucional sin autorización.
- Compartir solo lo necesario para proteger personas y operaciones. No difundir credenciales, tokens, datos personales, configuraciones sensibles ni evidencia sin autorización.
- Usar canal alternativo aprobado si el sistema primario está comprometido; probarlo antes de un incidente.
- En cada aviso especificar servicio/alcance confirmado, impacto, acción recomendada al usuario, alternativa, próxima actualización y dónde solicitar asistencia.

### 11.2 Plantilla de aviso inicial

> **Estado:** [en evaluación / interrupción / recuperación parcial]  
> **Servicios afectados:** [lista confirmada]  
> **Impacto confirmado:** [descripción breve, sin datos personales]  
> **Qué debe hacer el usuario:** [instrucción aprobada; no enviar claves/códigos]  
> **Alternativa autorizada:** [canal/proceso aprobado]  
> **Próxima actualización:** [hora y canal]  
> **Contacto institucional confirmado:** [completar por Comunicaciones/OTI]

No completar teléfonos/correos ni publicar hasta verificar titularidad, vigencia y autorización.

## 12. Registro, evidencia y protección de información

La bitácora debe registrar identificador, quién reporta, hechos observados, cronología, clasificación, sistemas confirmados, decisiones, aprobador, medidas, proveedores, comunicaciones, notificaciones legales, restauraciones, aceptación y acciones pendientes.

El acceso se restringe por función; se almacena en un repositorio aprobado con control de acceso, respaldo y retención definidos. Registrar acceso y transferencia de evidencias. Separar material de investigación de mensajes de amplia distribución. La cadena de custodia y conservación las establece personal competente conforme a las reglas institucionales y legales. No incorporar contraseñas, llaves privadas, códigos MFA o secretos técnicos al expediente general.

## 13. Ejercicios, medición y mantenimiento

Antes de aprobar, realizar una revisión de mesa con OTI, dueño de un servicio académico, comunicaciones, asesoría jurídica/privacidad y proveedor pertinente. Simular pérdida de un servicio sin usar infraestructura real ni datos personales. Después, practicar una restauración con autorización y alcance seguros.

Indicadores sugeridos, derivados del PDF CABACI:

- porcentaje de servicios prioritarios con dueño, suplente y ficha validados;
- porcentaje de servicios críticos con RTO/RPO aprobados y dependencias documentadas;
- porcentaje de restauraciones planificadas que se completaron y aceptaron;
- tiempo entre primer reporte y asignación del coordinador, medido en ejercicios/incidentes;
- porcentaje de acciones correctivas cerradas en la fecha acordada;
- porcentaje de contactos/canales alternativos comprobados durante el ciclo;
- antigüedad de validación del inventario de proveedores y servicios críticos.

Definir línea base y metas con responsables. No usar una sola puntuación para ocultar fallas graves.

Revisar el documento al menos en el ciclo que apruebe la Universidad y después de incidentes, cambios relevantes de servicios/proveedores, reorganización o cambios normativos. Cada cambio requiere propietario, aprobador, fecha efectiva, historial y distribución a roles pertinentes.

## 14. Activación y cierre: lista breve

### Al recibir un reporte

- [ ] Proteger a personas; registrar hora, servicio, síntomas y canal.
- [ ] No pedir contraseñas, códigos ni datos personales innecesarios.
- [ ] Informar al canal institucional designado y guardar número de incidente.
- [ ] Preservar información/evidencia; no borrar ni probar el sistema.
- [ ] Identificar dueño funcional, responsable técnico y posible proveedor.
- [ ] Clasificar nivel y elevar si hay datos personales, privilegios, integridad académica o posible propagación.
- [ ] Elegir canal alternativo si un portal/correo está afectado.

### Antes de declarar recuperado

- [ ] Dueño del proceso acepta servicio y datos conciliados.
- [ ] Se comprobaron accesos, dependencias, registro y monitoreo.
- [ ] Alternativa manual termina con reconciliación documentada.
- [ ] Asesoría jurídica/privacidad evaluó notificaciones y obligaciones.
- [ ] Comunicaciones confirma el mensaje de recuperación.
- [ ] Se asignaron causa pendiente, riesgo residual y mejoras con responsable/fecha.

## 15. Referencias legales e institucionales

El PDF CABACI menciona como marco de referencia la Ley N.° 27658, el D. Leg. N.° 1412 y D.S. N.° 029-2021-PCM, la Ley N.° 29733 y D.S. N.° 016-2024-JUS, la Ley N.° 30096 y la Ley N.° 30220. No identifica artículos específicos; este plan no inventa citas. La aplicabilidad, texto consolidado y obligaciones de notificación deben ser confirmados por asesoría jurídica en la fecha del incidente.

La R.R. N.° 0538-2024-R-UNA se usa como referencia institucional de gobierno digital y funciones relacionadas con seguridad/SGSI. Su vigencia y composición actual del Comité requieren confirmación. Las fichas y enlaces oficiales se adjuntan.

**Fuentes públicas adjuntas:** PDF CABACI original; R.R. 0538-2024-R-UNA; Leyes 29733 y 30220; D. Leg. 1412 y Ley 30096. La copia de una norma de origen no es una versión consolidada de sus modificatorias.

## 16. Aprobación institucional pendiente

Antes de entrar en vigor se requiere completar y aprobar, como mínimo:

- autoridad patrocinadora, propietario del plan, coordinador y suplentes;
- canales primario y alternativo, árbol de escalamiento y contactos comprobados;
- catálogo real de servicios y dueños, inventario de datos/dependencias/proveedores;
- criterios institucionales de activación, RTO/RPO y alternativas académicas;
- procedimientos de respaldo/recuperación, evidencia y cambios;
- revisión jurídica/privacidad, aprobador, fecha efectiva y calendario de ejercicios.

| Revisión/aprobación | Nombre/cargo | Firma/constancia | Fecha |
|---|---|---|---|
| Autoridad patrocinadora | Por designar | Por aprobar | Por completar |
| OTI / responsable técnico | Por designar | Por aprobar | Por completar |
| Seguridad de la Información | Por confirmar | Por aprobar | Por completar |
| Asesoría jurídica / privacidad | Por designar | Por aprobar | Por completar |
| Dueños de procesos académicos | Por designar | Por aprobar | Por completar |
"""


ANNEX_A = r"""# Anexo A — ficha de servicio y continuidad (plantilla)

**Instrucción:** completar y validar con dueño funcional, OTI, seguridad, privacidad y proveedor según corresponda. No incluir secretos, contraseñas, tokens, llaves ni configuración sensible. Una ficha por servicio o componente con propietario independiente.

| Campo | Valor por completar / validación |
|---|---|
| Nombre interno del servicio | |
| URL / punto de entrada público | |
| Dueño funcional y suplente | |
| Responsable técnico y suplente | |
| Propósito y procesos soportados | |
| Categorías de información y privacidad | |
| Usuarios/grupos afectados | |
| Periodos de mayor impacto | |
| Impacto de confidencialidad / integridad / disponibilidad | |
| Criticidad aprobada y autoridad | |
| Dependencias confirmadas (identidad, DNS, red, aplicación, datos) | |
| Proveedor/contrato y contacto contractual validado | |
| Alternativa académica/administrativa aprobada | |
| RTO aprobado | |
| RPO aprobado | |
| Copias: responsable, retención y última restauración verificada | |
| Método aprobado para validar integridad y conciliación | |
| Canal de reporte primario / alternativo (solo contactos vigentes) | |
| Fecha de revisión / aprobador / evidencia | |

## Evaluación rápida de impacto

| Pregunta | Respuesta / evidencia |
|---|---|
| ¿La interrupción afecta matrícula, notas, trámites oficiales, pagos, identidad o docencia? | |
| ¿Una alteración puede producir decisiones académicas/administrativas incorrectas? | |
| ¿Hay datos personales u otra información protegida? | |
| ¿Existe alternativa manual autorizada y probada? | |
| ¿Qué dependencia única puede impedir la recuperación? | |
| ¿Qué evidencia demuestra restauración y aceptación funcional? | |
"""


ANNEX_B = r"""# Anexo B — bitácora de incidente y cadena de decisiones

**Clasificación:** uso institucional restringido según política aplicable. Abrir un registro por incidente. No incorporar secretos de autenticación ni datos personales innecesarios.

| Campo | Registro |
|---|---|
| ID del incidente | |
| Fecha/hora de recepción y zona horaria | |
| Reportante / unidad / canal (restringir datos personales) | |
| Servicio(s) afectado(s), confirmados vs. por confirmar | |
| Síntoma/hecho observable | |
| Confidencialidad / integridad / disponibilidad afectada | |
| Datos o grupos posiblemente afectados, con minimización | |
| Nivel asignado / fundamento / autoridad | |
| Coordinador / dueño funcional / líder técnico | |
| Proveedor notificado por canal contractual validado | |
| Decisiones, hora, aprobador, motivo y efecto esperado | |
| Evidencia preservada, custodio y transferencias | |
| Alternativa activada / aprobación / reconciliación | |
| Asesoría jurídica/privacidad consultada | |
| Decisión y fundamento de notificación | |
| Mensaje institucional, aprobador, canal y hora | |
| Recuperación, pruebas y aceptación funcional | |
| Riesgo residual / responsable / fecha | |
| Cierre / autoridad / revisión posterior / acciones | |

## Línea de tiempo

| Fecha/hora | Hecho (no hipótesis) | Fuente | Decisión/acción | Responsable | Evidencia/custodia |
|---|---|---|---|---|---|
| | | | | | |
| | | | | | |
| | | | | | |

## Notas de custodia

- Guardar evidencias en repositorio aprobado y con acceso limitado.
- Documentar método de obtención y transferencias conforme a procedimiento interno.
- Evitar reenviar adjuntos, registros o datos personales en correo de distribución amplia.
- La preservación y análisis deben realizarlos responsables autorizados.
"""


ANNEX_C = r"""# Anexo C — ejercicio de mesa y revisión posterior

## Escenario propuesto

En un periodo académico de alta demanda, usuarios reportan que Campus Virtual no está disponible. Después, un área reporta que no puede acceder a Intranet. Un proveedor confirma una degradación parcial, pero aún no se sabe si los servicios comparten infraestructura. En paralelo llega un reporte de que una cuenta de publicación pudo usarse sin autorización. No hay confirmación de exposición de datos.

El ejercicio es de conversación: no escanear, acceder, cambiar contraseñas de producción, crear cuentas, enviar mensajes reales ni usar datos personales. Facilitador: designar responsable. Participantes: coordinación, OTI, dueño funcional, seguridad, comunicaciones, asesoría jurídica/privacidad y proveedor simulado.

## Preguntas del ejercicio

1. ¿Quién recibe el aviso y qué canal alternativo se usa si el correo o Intranet no está disponible?
2. ¿Quién convoca y determina el nivel? ¿Qué hechos hacen escalar?
3. ¿Qué evidencia mínima se registra sin pedir credenciales o capturas con datos personales?
4. ¿Cómo se separan el hecho, la hipótesis y la información del proveedor?
5. ¿Quién decide la contención y quién valida el impacto académico?
6. ¿Qué alternativa manual fue aprobada y cómo evita cuentas compartidas o exposición de datos?
7. ¿Quién evalúa obligaciones sobre datos personales y eventuales avisos?
8. ¿Qué criterios debe cumplir la restauración antes de que el dueño acepte el servicio?
9. ¿Cómo se comunica el estado sin divulgar detalles sensibles ni especular?
10. ¿Qué registro y decisión habilitan volver a operación normal?

## Evaluación posterior

| Hallazgo | Riesgo/impacto | Acción correctiva | Responsable | Fecha objetivo | Evidencia de cierre |
|---|---|---|---|---|---|
| | | | | | |
| | | | | | |
| | | | | | |

## Criterios para repetir el ejercicio

- Se completaron canales y suplentes verificados.
- Se probó acceso a procedimientos fuera de línea.
- Los dueños confirmaron prioridades, alternativas y reconciliación.
- Asesoría jurídica/privacidad revisó el flujo de escalamiento.
- Las acciones correctivas críticas se cerraron o tienen excepción aprobada.
"""


RACI = [
    ["Actividad", "Autoridad", "Coordinador", "OTI", "Seguridad", "Dueño servicio", "Legal/Privacidad", "Comunicaciones", "Proveedor"],
    ["Activar nivel institucional", "A", "R", "C", "C", "C", "C", "I", "I"],
    ["Clasificar y mantener bitácora", "I", "A/R", "C", "R", "C", "C", "I", "I"],
    ["Contención técnica autorizada", "A", "C", "R", "C", "C", "C", "I", "C"],
    ["Valorar impacto académico/administrativo", "I", "C", "C", "C", "A/R", "C", "I", "I"],
    ["Evaluar obligaciones/notificaciones", "I", "C", "C", "C", "C", "A/R", "C", "I"],
    ["Aprobar comunicación institucional", "A", "C", "C", "C", "C", "C", "R", "I"],
    ["Restaurar y verificar servicio", "I", "C", "R", "C", "A", "C", "I", "C"],
    ["Aceptar recuperación y cierre", "A", "R", "C", "C", "R", "C", "I", "I"],
]

ACTIVATION = [
    ["Nivel", "Criterios orientativos", "Convocados", "Decisión/registro"],
    ["0 - Registro", "Indicio aislado, sin impacto confirmado; mantener seguimiento.", "Responsable operativo y OTI según servicio.", "Registrar ID, hechos, dueño y reevaluación."],
    ["1 - Parcial", "Impacto acotado en servicio/unidad con alternativa disponible.", "OTI, seguridad, dueño funcional, coordinador.", "Acciones proporcionales, alcance, siguiente actualización."],
    ["2 - Institucional", "Varios servicios/procesos, servicio crítico, datos personales posibles, proveedor esencial o propagación sospechada.", "Coordinador, autoridad, OTI, seguridad, dueños, legal/privacidad, comunicación.", "Activación formal, bitácora, responsabilidades y canales."],
    ["3 - Crisis", "Impacto amplio, integridad de registros oficiales, riesgo a personas, servicios esenciales o comunicación ejecutiva.", "Autoridad y comité de crisis designado; todas las funciones pertinentes.", "Decisiones ejecutivas, recursos, comunicaciones y evaluación frecuente."],
]

SCENARIOS = [
    ["Escenario", "Señal inicial", "Primeras acciones defensivas", "Criterios de escalamiento", "Validación antes de recuperación"],
    ["Portal alterado/indisponible", "Contenido inesperado, fallo de acceso, avisos contradictorios.", "Registrar hechos; convocar OTI/dueño/proveedor confirmado; preservar registros; valorar comunicación alternativa.", "Sospecha de publicación no autorizada, impacto público, cuentas privilegiadas o indisponibilidad prolongada.", "Contenido y enlaces autenticados por dueño; controles de publicación revisados; aceptación funcional."],
    ["Cuenta privilegiada comprometida", "Actividad o cambios que titular no reconoce.", "No pedir claves; avisar canal oficial; responsable autorizado evalúa revocación/recuperación; preservar evidencia.", "Acceso a otros servicios, identidades administrativas, alteración o datos personales.", "Roles, sesiones, cambios y funciones verificadas por responsables."],
    ["Malware/cifrado/pérdida de datos", "Archivos/servicios inaccesibles, alerta o cambio masivo comunicado.", "Priorizar seguridad de personas; evitar tocar copias de respaldo; OTI coordina contención autorizada; conservar evidencia.", "Propagación, respaldos posiblemente afectados, proceso esencial o información personal.", "Copia confiable, integridad, reconciliación y aceptación del dueño."],
    ["Proveedor/nube/conectividad", "Degradación externa, interrupción simultánea o aviso contractual.", "Confirmar dependencias/contrato; abrir caso por contacto validado; activar alternativa aprobada.", "Varios servicios o función esencial; recuperación sin plazo o datos inconsistentes.", "Proveedor/OTI confirman servicio; reconciliar transacciones y revisar dependencias."],
    ["Exposición de datos", "Reporte de envío/acceso/publicación no autorizado.", "Restringir difusión; escalar a privacidad/legal; preservar evidencia; minimizar datos revisados.", "Información sensible, múltiples titulares o persistencia del acceso.", "Decisión documentada de notificación y controles de acceso revisados."],
    ["Notas/matrícula/expedientes inconsistentes", "Resultados o trámites no concuerdan con la fuente funcional.", "Dueño protege integridad y define fuente autorizada; OTI conserva cambios y detiene transacción afectada si se aprueba.", "Registros oficiales, pagos, múltiples estudiantes o cambios inexplicados.", "Conciliación documentada, doble validación si aplica y autorización del dueño."],
]

OFFICIAL_ALERTS = [
    ["Fuente oficial", "Amenaza reportada", "Dato verificable", "Implicación condicional para UNAP", "Aplicabilidad UNAP"],
    ["CNSD, Alerta Integrada N.° 221-2026, 09/11/2026, p. 4", "Elusión de controles de autenticación y potencialmente MFA en SonicWall SonicOS SSLVPN", "CVE-2026-19868; la alerta reporta explotación y recomienda evaluar exposición y actualización.", "Si el producto/versión se usa y está expuesto, riesgo para acceso remoto, identidad y servicios dependientes.", "No confirmado; inventario/versión/parche pendientes."],
    ["CNSD, Alerta Integrada N.° 220-2026, 07/11/2026, p. 4", "Omisión de autorización previa a autenticación e inyección de comandos en productos Barracuda", "La alerta reporta dos vulnerabilidades en productos determinados.", "Si un producto afectado está en uso y es alcanzable, posible impacto en confidencialidad, integridad y disponibilidad.", "No confirmado; inventario/versión/parche pendientes."],
    ["CNSD, Alertas Integradas N.° 220 y 221-2026", "Vulnerabilidades reportadas en sistemas operativos, servicios, complementos y aplicaciones (incluidos Linux/OpenSSH, WordPress/WooCommerce y WebKit)", "Las alertas enumeran vulnerabilidades y productos concretos; revisar las fichas del fabricante enlazadas en cada PDF.", "El riesgo depende de presencia, versión, exposición, controles compensatorios y estado de actualización.", "No confirmado; no se presume uso por la UNAP."],
]

RISK_REGISTER = [
    ["ID", "Amenaza/fuente", "Activo/proceso UNAP potencial", "Evento de riesgo condicional", "Impacto potencial", "Probabilidad UNAP", "Nivel de riesgo UNAP", "Evidencia faltante", "Tratamiento/propietario propuesto"],
    ["R-01", "Elusión de autenticación/MFA; CNSD 221-2026, p. 4; CVE-2026-19868", "Acceso remoto/identidad y servicios dependientes (por confirmar)", "Si se confirma producto/versión afectada y exposición, abuso de acceso remoto podría permitir acceso no autorizado.", "Confidencialidad, integridad y disponibilidad; continuidad de servicios.", "No evaluada", "Pendiente de evaluación", "Inventario, versión, exposición/configuración, parche y telemetría.", "OTI/seguridad: confirmar activos; priorizar corrección del fabricante según aplicabilidad; verificar accesos y monitoreo."],
    ["R-02", "Omisión de autorización/inyección de comandos; CNSD 220-2026, p. 4", "Productos/appliances de proveedor potenciales (por confirmar)", "Si se confirma producto afectado alcanzable, abuso de la vulnerabilidad podría comprometer el componente.", "Acceso no autorizado, alteración, indisponibilidad o impacto en servicios dependientes.", "No evaluada", "Pendiente de evaluación", "Inventario de producto/versión, exposición, avisos del fabricante, parche y dependencia.", "OTI/gestor de proveedor: verificar aplicabilidad y remediar conforme a guía del fabricante; validar con proveedor."],
    ["R-03", "Explotación de vulnerabilidades de SO/servicios/aplicaciones; CNSD 220/221-2026", "Servidores, estaciones y aplicaciones universitarias (inventario por confirmar)", "Si un activo UNAP vulnerable está expuesto y sin mitigación, explotación podría interrumpirlo o alterar información.", "Interrupción académica/administrativa, pérdida de integridad o acceso no autorizado.", "No evaluada", "Pendiente de evaluación", "Inventario/CMDB, versiones, exposición, criticidad, parches, telemetría y proveedor.", "OTI/dueño de servicio: priorizar por criticidad y exposición; aplicar actualización probada y verificar recuperación."],
]

TRACE = [
    ["Sección del plan", "Página física del CABACI original", "Aporte utilizado", "Límite"],
    ["Propósito y activos", "7-10", "Contexto UNAP, portal/Campus Virtual/Intranet y activos de impacto.", "Activos hipotéticos requieren confirmación interna."],
    ["Preparación, respaldo y restauración", "11-13", "Datos, MFA, mínimo privilegio, registros, copias protegidas y pruebas.", "No prueba que ya existan."],
    ["Roles y canales", "14-16", "Responsabilidades, escalamiento, respuesta e inventario normativo.", "Contactos oficiales no se inventan; validar resolución actual."],
    ["Dependencias y servicio", "18-24", "Arquitectura conceptual, inventario, proveedores y ejemplos.", "Diagrama CABACI no describe arquitectura real."],
    ["Activación y escenarios", "25-30", "Método de riesgo, escenarios universitarios, tratamiento y ciberseguro.", "Probabilidad/impacto requieren validación institucional."],
    ["Proveedores", "31-34", "Clasificación y supervisión proporcional.", "No identifica proveedor real ni contrato."],
    ["Implementación y mejora", "35-36", "Fases propuestas, línea base, validación y conclusiones.", "El plan debe aprobarse y ejercitarse."],
    ["RR 0538-2024-R-UNA", "Fuente institucional complementaria, no parte del PDF CABACI", "Comité de Gobierno Digital y funciones relacionadas con seguridad digital/SGSI.", "No acredita implementación actual; validar cambios posteriores."],
]


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def write(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text.rstrip() + "\n", encoding="utf-8")


def pdf_escape(text: str) -> bytes:
    clean = text.encode("cp1252", "replace").decode("cp1252")
    clean = clean.replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)")
    return clean.encode("cp1252")


def make_document_pdf(path: Path, title: str, text: str) -> None:
    pages: list[bytes] = []
    commands: list[str] = []
    y = 790
    page_number = 1

    def page_start() -> None:
        nonlocal commands, y
        commands = ["BT", "/F1 8 Tf", "48 815 Td", f"({pdf_escape('UNAP | Propuesta de contingencia ciberseguridad').decode('cp1252')}) Tj", "ET",
                    "BT", "/F2 15 Tf", "48 785 Td", f"({pdf_escape(title).decode('cp1252')}) Tj", "ET"]
        y = 756

    def page_end() -> None:
        nonlocal commands, page_number
        commands.append("BT")
        commands.append("/F1 8 Tf")
        commands.append(f"48 28 Td ({pdf_escape('Borrador académico — validar y aprobar antes de uso operativo').decode('cp1252')}) Tj")
        commands.append("ET")
        commands.append("BT")
        commands.append("/F1 8 Tf")
        commands.append(f"540 28 Td ({page_number}) Tj")
        commands.append("ET")
        pages.append("\n".join(commands).encode("cp1252", "replace"))
        page_number += 1

    page_start()
    for raw in text.splitlines():
        line = raw.rstrip()
        if not line:
            y -= 6
            continue
        if line.startswith("# "):
            font, size, leading = "F2", 13, 17
            content = line[2:].strip()
            y -= 3
        elif line.startswith("## "):
            font, size, leading = "F2", 11, 15
            content = line[3:].strip()
            y -= 2
        elif line.startswith("### "):
            font, size, leading = "F2", 10, 13
            content = line[4:].strip()
        elif line.startswith("|"):
            font, size, leading = "F1", 8, 10
            content = line.replace("|", "  |  ").strip(" |")
        elif line.startswith("- ") or line.startswith("> "):
            font, size, leading = "F1", 9, 12
            content = ("• " if line.startswith("- ") else "") + line[2:].strip()
        else:
            font, size, leading = "F1", 9, 12
            content = line.strip()
        width = 90 if size <= 9 else (80 if size <= 11 else 70)
        parts = textwrap.wrap(content, width=width, break_long_words=True, break_on_hyphens=True) or [""]
        for part in parts:
            if y < 54:
                page_end()
                page_start()
            commands.append("BT")
            commands.append(f"/{font} {size} Tf")
            commands.append(f"48 {y} Td ({pdf_escape(part).decode('cp1252')}) Tj")
            commands.append("ET")
            y -= leading
    page_end()

    objects: list[bytes] = []
    def add(data: bytes) -> int:
        objects.append(data)
        return len(objects)

    catalog = add(b"")
    page_tree = add(b"")
    regular_font = add(b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>")
    bold_font = add(b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>")
    kids = []
    for content in pages:
        stream_id = add(f"<< /Length {len(content)} >>\nstream\n".encode("ascii") + content + b"\nendstream")
        page_id = add(
            f"<< /Type /Page /Parent {page_tree} 0 R /MediaBox [0 0 595 842] "
            f"/Resources << /Font << /F1 {regular_font} 0 R /F2 {bold_font} 0 R >> >> "
            f"/Contents {stream_id} 0 R >>".encode("ascii")
        )
        kids.append(f"{page_id} 0 R")
    objects[catalog - 1] = f"<< /Type /Catalog /Pages {page_tree} 0 R >>".encode("ascii")
    objects[page_tree - 1] = f"<< /Type /Pages /Kids [{' '.join(kids)}] /Count {len(kids)} >>".encode("ascii")
    out = bytearray(b"%PDF-1.4\n%\xe2\xe3\xcf\xd3\n")
    offsets = [0]
    for i, obj in enumerate(objects, 1):
        offsets.append(len(out))
        out.extend(f"{i} 0 obj\n".encode("ascii"))
        out.extend(obj)
        out.extend(b"\nendobj\n")
    xref = len(out)
    out.extend(f"xref\n0 {len(objects)+1}\n".encode("ascii"))
    out.extend(b"0000000000 65535 f \n")
    for offset in offsets[1:]:
        out.extend(f"{offset:010d} 00000 n \n".encode("ascii"))
    out.extend(
        f"trailer\n<< /Size {len(objects)+1} /Root {catalog} 0 R >>\nstartxref\n{xref}\n%%EOF\n".encode("ascii")
    )
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(out)


def main() -> None:
    if PACKAGE.exists():
        shutil.rmtree(PACKAGE)
    if ZIP_PATH.exists():
        ZIP_PATH.unlink()

    folders = [
        "00_LEEME",
        "01_PLAN_DE_CONTINGENCIA",
        "02_ANEXOS_OPERATIVOS",
        "03_FUENTES_UNAP",
        "04_MARCO_NORMATIVO",
        "05_MATRICES_Y_FORMATOS",
        "06_INVENTARIO",
        "07_AMENAZAS_Y_RIESGOS",
    ]
    for folder in folders:
        (PACKAGE / folder).mkdir(parents=True, exist_ok=True)

    source_map = [
        ("CABACI_original.pdf", "03_FUENTES_UNAP/Primera_etapa_metodologia_CABACI_UNAP.pdf"),
        ("RR_0538-2024_R_UNA.pdf", "03_FUENTES_UNAP/RR_0538-2024-R-UNA_Comite_Gobierno_Digital.pdf"),
        ("DLeg_1412.pdf", "04_MARCO_NORMATIVO/DLeg_1412_Ley_Gobierno_Digital.pdf"),
        ("Ley_29733.pdf", "04_MARCO_NORMATIVO/Ley_29733_Proteccion_Datos_Personales.pdf"),
        ("Ley_30096.pdf", "04_MARCO_NORMATIVO/Ley_30096_Delitos_Informaticos.pdf"),
        ("Ley_30220.pdf", "04_MARCO_NORMATIVO/Ley_30220_Ley_Universitaria.pdf"),
        ("CNSD_Alerta_Integrada_221-2026.pdf", "07_AMENAZAS_Y_RIESGOS/ALERTA_CNSD_221-2026.pdf"),
        ("CNSD_Alerta_Integrada_220-2026.pdf", "07_AMENAZAS_Y_RIESGOS/ALERTA_CNSD_220-2026.pdf"),
    ]
    for source_name, rel in source_map:
        source = SOURCES / source_name
        if not source.exists():
            raise FileNotFoundError(source)
        shutil.copy2(source, PACKAGE / rel)

    write(PACKAGE / "01_PLAN_DE_CONTINGENCIA" / "PLAN_CONTINGENCIA_CIBERSEGURIDAD_UNAP.md", PLAN)
    write(PACKAGE / "02_ANEXOS_OPERATIVOS" / "ANEXO_A_FICHA_SERVICIO.md", ANNEX_A)
    write(PACKAGE / "02_ANEXOS_OPERATIVOS" / "ANEXO_B_BITACORA_INCIDENTE.md", ANNEX_B)
    write(PACKAGE / "02_ANEXOS_OPERATIVOS" / "ANEXO_C_EJERCICIO_MESA.md", ANNEX_C)
    make_document_pdf(
        PACKAGE / "01_PLAN_DE_CONTINGENCIA" / "PLAN_CONTINGENCIA_CIBERSEGURIDAD_UNAP.pdf",
        "Plan de contingencia de ciberseguridad y continuidad operativa",
        PLAN,
    )
    make_document_pdf(
        PACKAGE / "00_LEEME" / "RESUMEN_EJECUTIVO.pdf",
        "Resumen ejecutivo — Plan de contingencia de ciberseguridad UNAP",
        "\n".join([
            "# Propuesta académica basada en el PDF original CABACI",
            "",
            "## Qué es este documento",
            "Plan defensivo propuesto para coordinar incidentes de ciberseguridad y sostener o recuperar servicios universitarios. No es un plan oficial aprobado por la UNAP.",
            "",
            "## Base del plan",
            "Se deriva del PDF CABACI original: identifica activos y servicios a validar, evalúa impacto sobre docencia y trámites, recomienda respaldos protegidos y probados, define responsabilidades y escalamiento, revisa riesgos y proveedores, y propone implementación y mejora.",
            "",
            "## Proceso propuesto",
            "Preparar; recibir y registrar; clasificar niveles 0-3; coordinar roles; contener de forma autorizada; recuperar desde copias verificadas; validar con el dueño del servicio; comunicar; cerrar y corregir.",
            "",
            "## Escenarios cubiertos",
            "Indisponibilidad/alteración del portal; cuenta privilegiada; malware o pérdida/cifrado; fallo de proveedor/conectividad; sospecha de exposición de datos personales; inconsistencias de matrícula/notas/expedientes.",
            "",
            "## Identificación de amenazas y riesgos",
            "Se añadieron dos alertas oficiales del Centro Nacional de Seguridad Digital (PCM), N.° 221-2026 y 220-2026. La evaluación de probabilidad y riesgo para la UNAP queda pendiente de confirmar inventario, versiones y exposición; estas alertas no prueban que la UNAP use los productos mencionados ni haya sufrido ataques.",
            "",
            "## Dónde está",
            "Síntesis PDF/Markdown y matriz de evaluación en 07_AMENAZAS_Y_RIESGOS; fuentes oficiales PDF en la misma carpeta.",
            "",
            "## Evidencia institucional complementaria",
            "La R.R. 0538-2024-R-UNA constituye un Comité de Gobierno Digital e incluye funciones de seguridad digital y SGSI. Acredita lo escrito en el acto de 2024, no implementación ni estado actual.",
            "",
            "## Importante",
            "No se incluyen planes COVID ni se presenta una contingencia sanitaria como ciberseguridad. No se inventan contactos, datos técnicos, artículos legales, RTO/RPO ni controles existentes. Los roles, canales, servicios, proveedores y objetivos deben ser validados y aprobados por la Universidad.",
            "",
            "## Archivos",
            "Plan principal PDF/Markdown en 01_PLAN_DE_CONTINGENCIA; plantillas operativas en 02_ANEXOS_OPERATIVOS; fuentes CABACI y UNAP en 03_FUENTES_UNAP; normas en 04_MARCO_NORMATIVO; kit Excel en 05_MATRICES_Y_FORMATOS; amenazas, riesgos y alertas oficiales en 07_AMENAZAS_Y_RIESGOS.",
        ]),
    )
    make_document_pdf(
        PACKAGE / "02_ANEXOS_OPERATIVOS" / "ANEXOS_OPERATIVOS.pdf",
        "Anexos operativos — Plantillas para validación institucional",
        ANNEX_A + "\n\n" + ANNEX_B + "\n\n" + ANNEX_C,
    )
    risk_document = """# Identificación de amenazas y riesgos digitales para la UNAP

**Tipo:** análisis preliminar académico, basado en CABACI y fuentes oficiales de la PCM.  
**Fecha de corte de las alertas:** 9 de noviembre de 2026.  
**Estado:** no es una evaluación institucional ni evidencia de incidentes en la UNAP.

## Evidencia oficial consultada

1. **Alerta Integrada de Seguridad Digital N.° 221-2026-CNSD**, Centro Nacional de Seguridad Digital, PCM, 9 de noviembre de 2026. En p. 4 reporta una vulnerabilidad en SonicWall SonicOS SSLVPN (CVE-2026-19868) que permite eludir autenticación SAML y potencialmente MFA; el documento señala que CISA la incorporó al catálogo KEV tras reportes de explotación. El índice del mismo PDF también enumera vulnerabilidades en WooCommerce, Linux, OpenSSH y Microsoft Paint.
2. **Alerta Integrada de Seguridad Digital N.° 220-2026-CNSD**, Centro Nacional de Seguridad Digital, PCM, 7 de noviembre de 2026. En p. 4 trata vulnerabilidades de omisión de autorización e inyección de comandos en determinados productos Barracuda; el índice también enumera vulnerabilidades en WordPress y WebKit.

Los PDF originales, descargados de la Plataforma del Estado Peruano, están junto a este documento. Son alertas técnicas sobre el entorno digital; no son un registro de incidentes de la UNAP ni un censo estadístico de ataques.

## Registro preliminar de riesgos

| ID | Amenaza oficial | Evento de riesgo condicional para UNAP | Impacto potencial | Probabilidad / nivel UNAP | Evidencia necesaria |
|---|---|---|---|---|---|
| R-01 | Elusión de autenticación/MFA en SonicWall SSLVPN, CVE-2026-19868; CNSD 221-2026, p. 4 | Si la UNAP usa el producto y una versión afectada expuesta, podría ocurrir acceso remoto no autorizado a identidad o servicios dependientes. | Confidencialidad, integridad, disponibilidad y continuidad. | No evaluados: producto y exposición no confirmados. | Inventario de acceso remoto, versión, configuración, exposición y actualización aplicada. |
| R-02 | Omisión de autorización/inyección de comandos en productos Barracuda; CNSD 220-2026, p. 4 | Si un componente afectado está en uso y es alcanzable, podría comprometerse el componente y sus servicios dependientes. | Acceso no autorizado, alteración o interrupción. | No evaluados: producto y exposición no confirmados. | Inventario de productos, versión, exposición, avisos del fabricante y remediación. |
| R-03 | Vulnerabilidades en sistemas operativos, servicios, complementos y aplicaciones enumeradas en CNSD 220/221-2026. | Si un activo universitario vulnerable está expuesto y sin mitigación, su explotación podría interrumpir servicios o alterar información. | Interrupción académica/administrativa, pérdida de integridad o acceso no autorizado. | No evaluados: activos y parches no confirmados. | Inventario de activos/versiones, criticidad, exposición, estado de parches y telemetría autorizada. |

## Método y decisión

- **Amenaza** describe un evento documentado por la fuente oficial; **riesgo** combina ese evento con un activo institucional expuesto, vulnerabilidad aplicable e impacto.
- Se separan hechos oficiales (qué reporta la alerta) de inferencias condicionales (qué podría ocurrir si la UNAP usa el producto afectado).
- No se asigna probabilidad numérica ni nivel inherente/residual: no se dispone aquí de inventario institucional, configuración, datos de exposición ni controles verificados.
- La OTI y los responsables designados deben cruzar cada alerta con el inventario autorizado, versiones, exposición y estado de mitigación. Si no hay correspondencia, registrar “no aplicable”; si existe, valorar probabilidad e impacto con el método institucional aprobado, definir propietario, tratamiento y riesgo residual.
- No realizar escaneos o pruebas técnicas por esta matriz. Toda verificación técnica debe tener autorización y alcance institucional.

## Referencias oficiales

- PCM/CNSD, Alerta 221-2026: https://cdn.www.gob.pe/uploads/document/file/10930271/8803636-alerta-integrada-de-seguridad-digital-221-2026-cnsd.pdf
- PCM/CNSD, Alerta 220-2026: https://cdn.www.gob.pe/uploads/document/file/10925733/8801198-alerta-integrada-de-seguridad-digital-220-2026-cnsd.pdf
- Portal de informes de la PCM: https://www.gob.pe/institucion/pcm/informes-publicaciones
"""
    risk_pdf_text = """# Identificación de amenazas y riesgos digitales para la UNAP

## Evidencia oficial

La Alerta Integrada N.° 221-2026-CNSD de la PCM, publicada el 9 de noviembre de 2026, reporta en su página 4 una vulnerabilidad en SonicWall SonicOS SSLVPN (CVE-2026-19868) que permite eludir autenticación SAML y potencialmente MFA. Su índice enumera además vulnerabilidades en WooCommerce, Linux, OpenSSH y Microsoft Paint.

La Alerta Integrada N.° 220-2026-CNSD de la PCM, publicada el 7 de noviembre de 2026, trata en su página 4 vulnerabilidades de omisión de autorización e inyección de comandos en determinados productos Barracuda. Su índice enumera además vulnerabilidades en WordPress y WebKit.

Estas alertas documentan amenazas del entorno digital; no prueban que la UNAP use dichos productos, esté expuesta o haya sufrido incidentes. No constituyen una estadística institucional.

## Riesgos condicionales — evaluación pendiente

### R-01 — Elusión de autenticación/MFA en SonicWall SSLVPN

Fuente: CNSD 221-2026, página 4; CVE-2026-19868. Si la UNAP usa una versión afectada expuesta, podría ocurrir acceso remoto no autorizado a identidad o servicios dependientes. Impacto potencial: confidencialidad, integridad, disponibilidad y continuidad. Probabilidad y nivel UNAP: no evaluados; producto y exposición no confirmados.

Validar inventario de acceso remoto, versión, configuración, exposición y actualización aplicada.

### R-02 — Omisión de autorización/inyección de comandos en productos Barracuda

Fuente: CNSD 220-2026, página 4. Si un componente afectado está en uso y es alcanzable, podría comprometerse el componente y sus servicios dependientes. Impacto potencial: acceso no autorizado, alteración o interrupción. Probabilidad y nivel UNAP: no evaluados; producto y exposición no confirmados.

Validar inventario de productos, versión, exposición, avisos del fabricante y remediación.

### R-03 — Explotación de vulnerabilidades en sistemas y aplicaciones

Fuente: CNSD 220/221-2026, que enumera productos concretos, entre ellos Linux, OpenSSH, WordPress/WooCommerce y WebKit. Si un activo universitario vulnerable está expuesto y sin mitigación, su explotación podría interrumpir servicios o alterar información. Impacto potencial: interrupción académica/administrativa, pérdida de integridad o acceso no autorizado. Probabilidad y nivel UNAP: no evaluados; activos y parches no confirmados.

Validar inventario de activos y versiones, criticidad, exposición, estado de parches y telemetría autorizada.

## Método

No se asigna probabilidad numérica ni nivel inherente o residual sin inventario institucional, configuración, datos de exposición y controles verificados. La OTI y los responsables designados deben cruzar las alertas con el inventario autorizado; valorar el riesgo según el método institucional aprobado, definir propietario, tratamiento y riesgo residual. Toda verificación técnica requiere autorización y alcance institucional.

## Fuentes oficiales

- PCM/CNSD, Alerta Integrada N.° 221-2026, PDF original adjunto: ALERTA_CNSD_221-2026.pdf.
- PCM/CNSD, Alerta Integrada N.° 220-2026, PDF original adjunto: ALERTA_CNSD_220-2026.pdf.
- Portal de informes de la PCM: https://www.gob.pe/institucion/pcm/informes-publicaciones
"""
    write(PACKAGE / "07_AMENAZAS_Y_RIESGOS" / "IDENTIFICACION_AMENAZAS_RIESGOS.md", risk_document)
    make_document_pdf(
        PACKAGE / "07_AMENAZAS_Y_RIESGOS" / "IDENTIFICACION_AMENAZAS_RIESGOS.pdf",
        "Identificación de amenazas y riesgos digitales",
        risk_pdf_text,
    )
    make_xlsx(
        PACKAGE / "07_AMENAZAS_Y_RIESGOS" / "MATRIZ_AMENAZAS_RIESGOS.xlsx",
        [("AlertasOficiales", OFFICIAL_ALERTS), ("RiesgosCondicionales", RISK_REGISTER)],
    )

    legal_index = [
        ["Fuente", "Relación con el plan", "Artículos específicos citados por CABACI", "Enlace oficial", "Estado/nota"],
        ["PDF CABACI original", "Fuente principal de los controles y escenarios adaptados.", "No se atribuyen artículos legales.", "Archivo adjunto en 03_FUENTES_UNAP.", "Páginas físicas y trazabilidad en matriz."],
        ["R.R. 0538-2024-R-UNA", "Referencia institucional para Comité de Gobierno Digital, seguridad digital y SGSI.", "Artículos primero y segundo del acto rectoral; validar versión contra PDF.", "https://transparencia.unap.edu.pe/web/wp-content/uploads/2024/04/RR-0538-2024-R-UNA.pdf", "Acto de 2024; vigencia/composición actual a verificar."],
        ["D. Leg. 1412", "Marco de gobierno digital citado por CABACI y por la resolución rectoral.", "No se asignan artículos como usados en CABACI.", "https://www.leyes.congreso.gob.pe/Documentos/DecretosLegislativos/01412.pdf", "Copia de texto de origen; no versión consolidada."],
        ["Ley 29733", "Protección de datos personales, incidentes y evaluación legal.", "CABACI no especifica artículos.", "https://www.leyes.congreso.gob.pe/Documentos/Leyes/29733.pdf", "Confirmar modificatorias y reglamento vigente."],
        ["Ley 30096", "Marco penal contextual; derivar asuntos a asesoría jurídica.", "CABACI no especifica artículos.", "https://www.leyes.congreso.gob.pe/Documentos/Leyes/30096.pdf", "Copia de texto de origen; no versión consolidada."],
        ["Ley 30220", "Marco universitario y contexto institucional.", "CABACI no especifica artículos.", "https://www.leyes.congreso.gob.pe/Documentos/Leyes/30220.pdf", "Copia de texto de origen; no versión consolidada."],
        ["D.S. 029-2021-PCM / D.S. 016-2024-JUS", "Reglamentos mencionados por CABACI.", "Sin artículos específicos identificados.", "https://busquedas.elperuano.pe/", "Consultar El Peruano; la aplicabilidad/versión se valida con asesoría jurídica."],
    ]
    make_xlsx(PACKAGE / "04_MARCO_NORMATIVO" / "INDICE_MARCO_NORMATIVO.xlsx", [("Fuentes", legal_index)])
    make_xlsx(
        PACKAGE / "05_MATRICES_Y_FORMATOS" / "KIT_OPERATIVO.xlsx",
        [
            ("RACI", RACI),
            ("Activacion", ACTIVATION),
            ("Escenarios", SCENARIOS),
            ("Trazabilidad", TRACE),
            ("FichaServicio", [
                ["Campo de servicio", "Valor validado / pendiente"],
                ["Nombre, función y URL pública", ""],
                ["Dueño funcional / suplente", ""],
                ["Responsable técnico / suplente", ""],
                ["Categorías de información / privacidad", ""],
                ["Impacto C / I / D y criterio aprobado", ""],
                ["Periodo de mayor criticidad", ""],
                ["Dependencias confirmadas", ""],
                ["Proveedor y contacto contractual verificado", ""],
                ["RTO aprobado", "Pendiente; no inventar."],
                ["RPO aprobado", "Pendiente; no inventar."],
                ["Alternativa operativa aprobada", ""],
                ["Responsable de restauración / evidencia", ""],
                ["Última restauración probada / resultado", ""],
                ["Aprobador / fecha de revisión", ""],
            ]),
            ("Bitacora", [
                ["Fecha/hora", "Hecho observable", "Fuente", "Decisión", "Aprobador", "Acción/responsable", "Evidencia/custodio"],
                ["", "", "", "", "", "", ""],
                ["", "", "", "", "", "", ""],
            ]),
            ("Contactos", [
                ["Rol", "Titular", "Suplente", "Canal primario aprobado", "Canal alternativo", "Última verificación", "No completar hasta confirmar"],
                ["Autoridad de activación", "", "", "", "", "", "Sí"],
                ["Coordinador", "", "", "", "", "", "Sí"],
                ["OTI", "", "", "", "", "", "Sí"],
                ["Seguridad de la información", "", "", "", "", "", "Sí"],
                ["Asesoría jurídica/privacidad", "", "", "", "", "", "Sí"],
                ["Comunicaciones", "", "", "", "", "", "Sí"],
                ["Proveedor crítico", "", "", "", "", "", "Sí"],
            ]),
        ],
    )

    links = [
        "# Fuentes y consultas oficiales",
        "",
        "## Documento principal",
        "- PDF CABACI entregado por el usuario: `03_FUENTES_UNAP/Primera_etapa_metodologia_CABACI_UNAP.pdf`.",
        "",
        "## Evidencia institucional complementaria",
        "- R.R. 0538-2024-R-UNA, Comité de Gobierno Digital: https://transparencia.unap.edu.pe/web/wp-content/uploads/2024/04/RR-0538-2024-R-UNA.pdf",
        "- PCM/CNSD, Alerta Integrada de Seguridad Digital N.° 221-2026, 9/11/2026: https://cdn.www.gob.pe/uploads/document/file/10930271/8803636-alerta-integrada-de-seguridad-digital-221-2026-cnsd.pdf",
        "- PCM/CNSD, Alerta Integrada de Seguridad Digital N.° 220-2026, 7/11/2026: https://cdn.www.gob.pe/uploads/document/file/10925733/8801198-alerta-integrada-de-seguridad-digital-220-2026-cnsd.pdf",
        "- Informes y publicaciones de la PCM: https://www.gob.pe/institucion/pcm/informes-publicaciones",
        "- Portal de Transparencia UNAP: https://transparencia.unap.edu.pe/web/",
        "- Documentos de gestión: https://transparencia.unap.edu.pe/web/documentos-de-gestion/",
        "- Solicitud de acceso a información pública enlazada por UNAP: https://facilita.gob.pe/t/3760",
        "",
        "## Normativa adjunta",
        "- D. Leg. 1412: https://www.leyes.congreso.gob.pe/Documentos/DecretosLegislativos/01412.pdf",
        "- Ley 29733: https://www.leyes.congreso.gob.pe/Documentos/Leyes/29733.pdf",
        "- Ley 30096: https://www.leyes.congreso.gob.pe/Documentos/Leyes/30096.pdf",
        "- Ley 30220: https://www.leyes.congreso.gob.pe/Documentos/Leyes/30220.pdf",
        "- Diario Oficial El Peruano: https://busquedas.elperuano.pe/",
        "",
        "Las normas se incluyen para consultar el marco nombrado por CABACI; los PDF de origen no son textos consolidados. CABACI no proporciona artículos específicos. La aplicación, versiones vigentes y plazos de notificación se determinan por asesoría jurídica en el contexto de cada incidente.",
    ]
    write(PACKAGE / "03_FUENTES_UNAP" / "FUENTES_Y_ENLACES.md", "\n".join(links))
    write(
        PACKAGE / "00_LEEME" / "README_GENERAL.md",
        """# UNAP — Plan de contingencia de ciberseguridad y continuidad operativa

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
""",
    )

    inventory = [[
        "Ruta relativa", "Tipo", "Descripción", "Origen", "Tamaño bytes", "SHA-256 (PDF)"
    ]]
    inventory_path = PACKAGE / "06_INVENTARIO" / "INVENTARIO_ARCHIVOS.xlsx"
    for path in sorted(PACKAGE.rglob("*")):
        if not path.is_file() or path == inventory_path:
            continue
        rel = path.relative_to(PACKAGE).as_posix()
        if rel.endswith("Primera_etapa_metodologia_CABACI_UNAP.pdf"):
            desc, origin = "PDF original de 36 páginas; fundamento principal.", "Archivo proporcionado por el usuario."
        elif "RR_0538" in rel:
            desc, origin = "Resolución institucional sobre Comité de Gobierno Digital.", "Portal oficial de transparencia UNAP."
        elif "ALERTA_CNSD_" in rel:
            desc, origin = "Alerta Integrada de Seguridad Digital del CNSD/PCM.", "Plataforma oficial del Estado Peruano, gob.pe."
        elif rel.startswith("07_AMENAZAS_Y_RIESGOS/"):
            desc, origin = "Identificación preliminar de amenazas y riesgos; aplicabilidad UNAP pendiente.", "Síntesis de alertas oficiales CNSD/PCM y CABACI."
        elif rel.startswith("04_MARCO_NORMATIVO/"):
            desc, origin = "Norma de contexto; no texto consolidado.", "Repositorio oficial del Congreso."
        elif "PLAN_CONTINGENCIA" in rel:
            desc, origin = "Propuesta de continuidad y respuesta a ciberincidentes.", "Elaboración basada en CABACI."
        elif rel.startswith("02_ANEXOS_OPERATIVOS/"):
            desc, origin = "Plantilla operativa para validar y completar.", "Elaboración basada en CABACI."
        else:
            desc, origin = path.name, "Generado para el expediente."
        inventory.append([
            rel, path.suffix.upper().lstrip("."), desc, origin, path.stat().st_size,
            sha256(path) if path.suffix.lower() == ".pdf" else "",
        ])
    inventory.append([
        "06_INVENTARIO/INVENTARIO_ARCHIVOS.xlsx", "XLSX", "Inventario del paquete.",
        "Generado para el expediente.", "", "Se autoexcluye del hash para evitar referencia circular.",
    ])
    make_xlsx(PACKAGE / "06_INVENTARIO" / "INVENTARIO_ARCHIVOS.xlsx", [("Archivos", inventory)])

    with zipfile.ZipFile(ZIP_PATH, "w", zipfile.ZIP_DEFLATED, compresslevel=8) as archive:
        for path in sorted(PACKAGE.rglob("*")):
            if path.is_file():
                archive.write(path, path.relative_to(PACKAGE).as_posix())
    with zipfile.ZipFile(ZIP_PATH, "r") as archive:
        bad = archive.testzip()
        if bad:
            raise RuntimeError(f"ZIP CRC check failed: {bad}")
    print(f"Folder: {PACKAGE}")
    print(f"ZIP: {ZIP_PATH}")
    print(f"Files: {sum(path.is_file() for path in PACKAGE.rglob('*'))}")
    print(f"ZIP size: {ZIP_PATH.stat().st_size}")
    print(f"Plan PDF SHA-256: {sha256(PACKAGE / '01_PLAN_DE_CONTINGENCIA' / 'PLAN_CONTINGENCIA_CIBERSEGURIDAD_UNAP.pdf')}")


if __name__ == "__main__":
    main()
