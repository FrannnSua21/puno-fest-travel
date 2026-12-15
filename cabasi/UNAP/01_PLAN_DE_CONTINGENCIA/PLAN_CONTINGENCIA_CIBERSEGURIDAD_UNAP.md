# Plan de contingencia de ciberseguridad y continuidad operativa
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

## 2. Alcance y exclusiones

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
