# Identificación de amenazas y riesgos digitales para la UNAP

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
