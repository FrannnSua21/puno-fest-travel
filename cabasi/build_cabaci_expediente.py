from __future__ import annotations

import csv
import hashlib
import html
import os
import shutil
import zipfile
from pathlib import Path
from textwrap import wrap
from xml.etree import ElementTree as ET


ROOT = Path(r"C:\CODIGOS\Flutter Apps\aplicativo\apk\cabasi")
SOURCE_PDF = ROOT / "Primera etapa de la metodologia CABACI - UNAP.pdf"
SOURCE_PROMPT = ROOT / "promt.txt"
PROBE = Path(
    r"C:\Users\franc\.copilot\session-state\45342ae9-065a-47b6-b997-d0f39d45cd94\normas-probe"
)
OUT = ROOT / "PROYECTO_DOCUMENTACION_COMPLETA"
ZIP_PATH = ROOT / "PROYECTO_DOCUMENTACION_COMPLETA.zip"

DIRS = [
    "00_LEEME",
    "01_DOCUMENTO_ORIGINAL",
    "02_LEYES_Y_NORMATIVAS/PDF_OFICIALES",
    "02_LEYES_Y_NORMATIVAS/FICHAS",
    "03_REGLAMENTOS_Y_DIRECTIVAS",
    "04_FUENTES_BIBLIOGRAFICAS/PDF_NIST",
    "05_INSTITUCIONES_Y_FUENTES_OFICIALES",
    "06_DATOS_TABLAS_Y_ANEXOS",
    "07_REFERENCIAS_Y_ENLACES",
    "08_INVENTARIO_GENERAL",
]

LAWS = [
    {
        "id": "N01",
        "name": "Ley N.° 27658, Ley Marco de Modernización de la Gestión del Estado",
        "file": "Ley_27658.pdf",
        "source": "https://www.leyes.congreso.gob.pe/Documentos/Leyes/27658.pdf",
        "date": "30 de enero de 2002",
        "issuer": "Congreso de la República; ley promulgada por el Poder Ejecutivo.",
        "used": "PDF p. 16 (página impresa 10), apartado 1.3.1: contexto de modernización estatal. El propio PDF aclara que no la presenta como obligación técnica concreta de ciberseguridad.",
        "summary": "Establece el marco general para modernizar la gestión del Estado y orientar la actuación de las entidades públicas.",
        "articles": "No se identifica ningún artículo, inciso ni disposición específica como utilizado.",
        "extra": "",
    },
    {
        "id": "N02",
        "name": "Decreto Legislativo N.° 1412, Ley de Gobierno Digital",
        "file": "DLeg_1412.pdf",
        "source": "https://www.leyes.congreso.gob.pe/Documentos/DecretosLegislativos/01412.pdf",
        "date": "13 de septiembre de 2018",
        "issuer": "Poder Ejecutivo, en ejercicio de facultades legislativas delegadas.",
        "used": "PDF p. 16 (página impresa 10), apartado 1.3.1: marco de gobierno y servicios digitales del sector público.",
        "summary": "Establece el marco de gobernanza para la gestión de servicios digitales, identidad digital, interoperabilidad, seguridad digital y datos en el ámbito público.",
        "articles": "No se identifica ningún artículo, inciso ni disposición específica como utilizado.",
        "extra": "",
    },
    {
        "id": "N03",
        "name": "Decreto Supremo N.° 029-2021-PCM, Reglamento del Decreto Legislativo N.° 1412",
        "file": None,
        "source": "https://busquedas.elperuano.pe/",
        "date": "19 de febrero de 2021",
        "issuer": "Presidencia del Consejo de Ministros (PCM).",
        "used": "PDF p. 16 (página impresa 10), apartado 1.3.1: reglamento asociado al marco de gobierno digital.",
        "summary": "Reglamenta la Ley de Gobierno Digital y desarrolla disposiciones para su aplicación en entidades públicas.",
        "articles": "No se identifica ningún artículo, inciso ni disposición específica como utilizado.",
        "extra": "No se obtuvo una URL directa y verificable al texto oficial en PDF durante esta recopilación. Consultar el portal oficial de búsqueda de El Peruano por número y año.",
    },
    {
        "id": "N04",
        "name": "Ley N.° 29733, Ley de Protección de Datos Personales",
        "file": "Ley_29733.pdf",
        "source": "https://www.leyes.congreso.gob.pe/Documentos/Leyes/29733.pdf",
        "date": "3 de julio de 2011",
        "issuer": "Congreso de la República; ley promulgada por el Poder Ejecutivo.",
        "used": "PDF p. 11 (datos personales e incidentes), p. 15 (respuesta a incidentes) y p. 16 (apartado 1.3.1).",
        "summary": "Establece el marco peruano para proteger los datos personales, los derechos de sus titulares y obligaciones de quienes los tratan.",
        "articles": "No se identifica ningún artículo, inciso ni disposición específica como utilizado.",
        "extra": "",
    },
    {
        "id": "N05",
        "name": "Decreto Supremo N.° 016-2024-JUS, Reglamento de la Ley N.° 29733",
        "file": None,
        "source": "https://busquedas.elperuano.pe/",
        "date": "30 de noviembre de 2024",
        "issuer": "Ministerio de Justicia y Derechos Humanos (MINJUSDH).",
        "used": "PDF p. 11 (datos personales e incidentes), p. 15 (respuesta a incidentes) y p. 16 (apartado 1.3.1).",
        "summary": "Aprueba el Reglamento vigente de la Ley de Protección de Datos Personales, con reglas para el tratamiento y la protección de datos personales.",
        "articles": "No se identifica ningún artículo, inciso ni disposición específica como utilizado.",
        "extra": "No se obtuvo una URL directa y verificable al texto oficial en PDF durante esta recopilación. Consultar el portal oficial de búsqueda de El Peruano por número y año.",
    },
    {
        "id": "N06",
        "name": "Ley N.° 30096, Ley de Delitos Informáticos",
        "file": "Ley_30096.pdf",
        "source": "https://www.leyes.congreso.gob.pe/Documentos/Leyes/30096.pdf",
        "date": "22 de octubre de 2013",
        "issuer": "Congreso de la República; ley promulgada por el Poder Ejecutivo.",
        "used": "PDF p. 16 (página impresa 10), apartado 1.3.1: referencia general al marco penal de conductas ilícitas informáticas.",
        "summary": "Tipifica conductas delictivas cometidas mediante tecnologías de la información y comunicación, con sus modificatorias.",
        "articles": "No se identifica ningún artículo, inciso ni disposición específica como utilizado.",
        "extra": "La copia enlazada corresponde al documento oficial de origen; las modificatorias no están compiladas aquí.",
    },
    {
        "id": "N07",
        "name": "Ley N.° 30220, Ley Universitaria",
        "file": "Ley_30220.pdf",
        "source": "https://www.leyes.congreso.gob.pe/Documentos/Leyes/30220.pdf",
        "date": "9 de julio de 2014",
        "issuer": "Congreso de la República; ley promulgada por el Poder Ejecutivo.",
        "used": "PDF p. 7 (resumen ejecutivo) y p. 16 (página impresa 10), apartado 1.3.1: contexto de educación universitaria, investigación y fines institucionales.",
        "summary": "Regula el marco general de la educación universitaria en Perú, incluyendo fines, organización y funciones de las universidades.",
        "articles": "No se identifica ningún artículo, inciso ni disposición específica como utilizado.",
        "extra": "La copia enlazada corresponde al documento oficial de origen; no es una versión consolidada de modificatorias.",
    },
]

TECH = [
    ("T01", "NIST Cybersecurity Framework (CSF) 2.0", "https://csrc.nist.gov/pubs/cswp/29/the-nist-cybersecurity-framework-csf-20/final", "Técnica, voluntaria; PDF p. 16 y sección de riesgos."),
    ("T02", "NIST SP 800-30 Rev. 1, Guide for Conducting Risk Assessments", "https://csrc.nist.gov/pubs/sp/800/30/r1/final", "Técnica; PDF, sección de evaluación y tratamiento de riesgos."),
    ("T03", "NIST SP 800-55, referencia de métricas (edición no especificada en el PDF)", "https://csrc.nist.gov/pubs/sp/800/55/v1/final", "Técnica; PDF pp. 13, 16, 19 y 27. La edición no se especifica."),
    ("T04", "ISO/IEC 27001:2022, Information security management systems — Requirements", "https://www.iso.org/standard/27001", "Norma técnica voluntaria; PDF p. 16. La mención no acredita adopción ni certificación institucional."),
    ("T05", "ISO/IEC 27004:2016, Monitoring, measurement, analysis and evaluation", "https://www.iso.org/standard/64120.html", "Norma técnica; PDF pp. 13, 16, 18 y 19. El sitio ISO indica que está en revisión para reemplazo."),
    ("T06", "NIST SP 800-63B, Digital Identity Guidelines — Authentication and Lifecycle Management", "https://pages.nist.gov/800-63-4/sp800-63b.html", "Técnica; PDF p. 12. El PDF no indica edición; el enlace actual conduce a SP 800-63B bajo la serie 800-63-4."),
    ("T07", "NIST incident response (identificado por el alias nistincident; edición no especificada)", "https://csrc.nist.gov/pubs/sp/800/61/r3/final", "Técnica; PDF p. 15. El enlace corresponde a Rev. 3 (2025), que reemplazó Rev. 2; no se afirma que sea la edición usada."),
    ("T08", "NIST SP 800-55 Rev. 1, archivo histórico", "https://csrc.nist.gov/pubs/sp/800/55/r1/final", "Relacionado con la cita NIST SP 800-55, pero no se presume edición usada. NIST informa que Rev. 1 fue retirado y reemplazado por Volúmenes 1 y 2."),
    ("T09", "OWASP Top 10", "https://owasp.org/projects/top-ten", "Referencia técnica citada mediante alias en el PDF; edición no especificada."),
]

TOOLS = [
    ("ICANN Lookup", "https://lookup.icann.org/en", "Servicio de consulta RDAP/WHOIS; listado como opción, no evidencia de uso."),
    ("theHarvester", "https://github.com/laramies/theHarvester", "Herramienta mencionada como posible fuente OSINT; uso sujeto a autorización."),
    ("Recon-ng", "https://github.com/lanmaster53/recon-ng", "Herramienta mencionada como opción; uso sujeto a autorización."),
    ("Nmap", "https://nmap.org/", "Herramienta mencionada; solo para alcance autorizado."),
    ("Greenbone", "https://www.greenbone.net/en/", "Herramienta mencionada para evaluación autorizada; no evidencia de despliegue."),
    ("NetBox", "https://netboxlabs.com/oss/netbox/", "Inventario/IPAM/DCIM; URL redirige al sitio canónico."),
    ("GLPI", "https://glpi-project.org/", "Inventario/ITSM; opción, no despliegue confirmado."),
    ("OCS Inventory", "https://ocsinventory-ng.org/", "Opción citada; el dominio no pudo verificarse desde esta sesión."),
    ("osquery", "https://osquery.io/", "Agente/herramienta de inventario; opción, no despliegue confirmado."),
    ("Zabbix", "https://www.zabbix.com/", "Monitoreo; opción, no evidencia de uso institucional."),
    ("Nagios", "https://www.nagios.org/", "Monitoreo; opción, no evidencia de uso institucional."),
    ("PRTG", "https://www.paessler.com/prtg", "Monitoreo; opción, no evidencia de uso institucional."),
    ("Cisco Packet Tracer", "https://www.netacad.com/courses/packet-tracer", "Simulación, no descubrimiento de topología real."),
    ("OpenBAS", "https://github.com/OpenBAS-Platform/openbas", "Referencia a simulación/validación de escenarios; el PDF lo distingue de un escáner."),
]

UNI = [
    ("Portal UNA Puno", "https://www.unap.edu.pe/", "El PDF identifica unap.edu.pe; el portal no pudo resolverse en la comprobación de esta sesión."),
    ("Campus Virtual UNA Puno", "https://campus.unap.edu.pe/", "La comprobación redirigió a la pantalla de acceso; no expone servicios internos."),
    ("Intranet UNA Puno", "https://intranet.unap.edu.pe/", "La comprobación redirigió a autenticación; no confirma arquitectura ni proveedor."),
    ("Sedes UNA Puno", "https://www.unap.edu.pe/", "El PDF atribuye una ficha de sedes a un alias, pero no incluye una URL bibliográfica directa; verificar desde el portal institucional."),
    ("Portal de normas MINJUSDH", "https://www.gob.pe/institucion/minjus/normas-legales", "Portal oficial de consulta para normas del sector Justicia."),
    ("Portal de normas PCM", "https://www.gob.pe/institucion/pcm/normas-legales", "Portal oficial de consulta para normas de PCM."),
    ("Autoridad Nacional de Protección de Datos Personales", "https://www.gob.pe/institucion/anpd/normas-legales", "Portal oficial complementario de la ANPD."),
    ("Diario Oficial El Peruano, búsqueda", "https://busquedas.elperuano.pe/", "Consulta oficial por número/año para las normas reglamentarias sin PDF directo localizado."),
]

PAGE_ROWS = [
    (1, "Portada: identificación del trabajo, autores, curso y fecha.", "", "No aplica", "01_DOCUMENTO_ORIGINAL/documento_original.pdf"),
    (2, "Índice general: resumen y controles 1–2.", "", "No aplica", "01_DOCUMENTO_ORIGINAL/documento_original.pdf"),
    (3, "Índice general: controles 2–6.", "", "No aplica", "01_DOCUMENTO_ORIGINAL/documento_original.pdf"),
    (4, "Índice general: conclusiones.", "", "No aplica", "01_DOCUMENTO_ORIGINAL/documento_original.pdf"),
    (5, "Índice de tablas 1–14.", "Tablas propuestas por el informe", "No aplica", "06_DATOS_TABLAS_Y_ANEXOS/INVENTARIO_DE_TABLAS_Y_FIGURAS.xlsx"),
    (6, "Índice de la figura conceptual.", "Figura 1, arquitectura hipotética", "No aplica", "06_DATOS_TABLAS_Y_ANEXOS/INVENTARIO_DE_TABLAS_Y_FIGURAS.xlsx"),
    (7, "Resumen ejecutivo; contexto universitario.", "UNA Puno; Ley 30220", "No se indican artículos", "05_INSTITUCIONES_Y_FUENTES_OFICIALES/FUENTES_INSTITUCIONALES.md"),
    (8, "Propósito, servicios visibles y servidores por identificar.", "Portal, Campus Virtual, Intranet", "No aplica", "05_INSTITUCIONES_Y_FUENTES_OFICIALES/FUENTES_INSTITUCIONALES.md"),
    (9, "Clasificación inicial de activos y servicios.", "Propuesta académica; sin datos institucionales verificados", "No aplica", "06_DATOS_TABLAS_Y_ANEXOS/INVENTARIO_DE_TABLAS_Y_FIGURAS.xlsx"),
    (10, "Evaluación de impacto potencial por categoría de activo.", "Propuesta académica; sin datos institucionales verificados", "No aplica", "06_DATOS_TABLAS_Y_ANEXOS/INVENTARIO_DE_TABLAS_Y_FIGURAS.xlsx"),
    (11, "Datos personales, amenazas y protección.", "Ley 29733; D.S. 016-2024-JUS", "No se indican artículos", "02_LEYES_Y_NORMATIVAS/FICHAS/Ley_29733.md"),
    (12, "Controles generales, contraseñas y autenticación.", "NIST SP 800-63B (edición no indicada)", "No aplica", "04_FUENTES_BIBLIOGRAFICAS/REFERENCIAS_TECNICAS.md"),
    (13, "Métricas, herramientas y madurez.", "NIST SP 800-55; ISO/IEC 27004; herramientas listadas", "No aplica", "04_FUENTES_BIBLIOGRAFICAS/REFERENCIAS_TECNICAS.md"),
    (14, "Responsabilidades, canales y dirección institucional.", "UNA Puno; fuente de sedes no enlazada de forma directa", "No aplica", "05_INSTITUCIONES_Y_FUENTES_OFICIALES/FUENTES_INSTITUCIONALES.md"),
    (15, "Cadena propuesta de respuesta y escalamiento de incidentes.", "NIST incident response; Ley 29733; D.S. 016-2024-JUS", "No se indican artículos", "04_FUENTES_BIBLIOGRAFICAS/REFERENCIAS_TECNICAS.md"),
    (16, "Indicadores de organización y normativa.", "NIST SP 800-55; ISO/IEC 27004", "No aplica", "04_FUENTES_BIBLIOGRAFICAS/REFERENCIAS_TECNICAS.md"),
    (16, "Marco normativo peruano y políticas institucionales propuestas.", "Leyes 27658, 29733, 30096, 30220; D. Leg. 1412; D.S. 029-2021-PCM; D.S. 016-2024-JUS; ISO 27001; NIST CSF 2.0", "No se indican artículos", "02_LEYES_Y_NORMATIVAS/INDICE_DE_NORMAS.xlsx"),
    (18, "Modelo lógico y figura de arquitectura hipotética.", "Figura conceptual, no arquitectura institucional verificada", "No aplica", "06_DATOS_TABLAS_Y_ANEXOS/INVENTARIO_DE_TABLAS_Y_FIGURAS.xlsx"),
    (19, "Controles de diseño e indicadores.", "NIST SP 800-55; ISO/IEC 27004", "No aplica", "04_FUENTES_BIBLIOGRAFICAS/REFERENCIAS_TECNICAS.md"),
    (20, "Campos mínimos del inventario de activos.", "Recomendación del informe; no se cita norma por artículo", "No aplica", "06_DATOS_TABLAS_Y_ANEXOS/INVENTARIO_DE_TABLAS_Y_FIGURAS.xlsx"),
    (21, "Proceso de descubrimiento y mantenimiento.", "Herramientas y procesos propuestos", "No aplica", "06_DATOS_TABLAS_Y_ANEXOS/INVENTARIO_DE_TABLAS_Y_FIGURAS.xlsx"),
    (22, "Herramientas posibles y límites.", "ICANN, theHarvester, Recon-ng, Nmap, Greenbone, NetBox, GLPI, OCS, osquery, Zabbix, Nagios, PRTG, Packet Tracer, OpenBAS", "No aplica", "07_REFERENCIAS_Y_ENLACES/ENLACES_OFICIALES.md"),
    (23, "Ejemplo de inventario ilustrativo y cautelas de escaneo.", "Herramientas; no hay evidencia de uso por la UNA Puno", "No aplica", "07_REFERENCIAS_Y_ENLACES/ENLACES_OFICIALES.md"),
    (24, "Ejemplo de activos universitarios por validar.", "Ejemplos hipotéticos, no datos institucionales verificados", "No aplica", "06_DATOS_TABLAS_Y_ANEXOS/INVENTARIO_DE_TABLAS_Y_FIGURAS.xlsx"),
    (25, "Método de evaluación de riesgos.", "NIST SP 800-30; NIST CSF 2.0", "No aplica", "04_FUENTES_BIBLIOGRAFICAS/REFERENCIAS_TECNICAS.md"),
    (26, "Escenarios universitarios de riesgo.", "NIST SP 800-30; escenarios hipotéticos", "No aplica", "04_FUENTES_BIBLIOGRAFICAS/REFERENCIAS_TECNICAS.md"),
    (27, "Madurez e indicadores de riesgos.", "NIST SP 800-55; ISO/IEC 27004", "No aplica", "04_FUENTES_BIBLIOGRAFICAS/REFERENCIAS_TECNICAS.md"),
    (28, "Priorización y tratamiento ilustrativo.", "NIST CSF 2.0; ejemplos de tratamiento", "No aplica", "04_FUENTES_BIBLIOGRAFICAS/REFERENCIAS_TECNICAS.md"),
    (29, "Tratamiento de riesgos y ciberseguro.", "Propuesta académica; verificación de póliza no disponible", "No aplica", "07_REFERENCIAS_Y_ENLACES/MATRIZ_DE_TRAZABILIDAD.xlsx"),
    (30, "Decisión sobre ciberseguro e indicadores.", "Propuesta académica; no evidencia de póliza institucional", "No aplica", "07_REFERENCIAS_Y_ENLACES/MATRIZ_DE_TRAZABILIDAD.xlsx"),
    (31, "Criticidad y supervisión de proveedores.", "Propuesta académica", "No aplica", "07_REFERENCIAS_Y_ENLACES/MATRIZ_DE_TRAZABILIDAD.xlsx"),
    (32, "Inventario y debida diligencia de proveedores.", "Propuesta académica; contratos no localizados", "No aplica", "07_REFERENCIAS_Y_ENLACES/MATRIZ_DE_TRAZABILIDAD.xlsx"),
    (33, "Ciclo de supervisión continua de proveedores.", "Propuesta académica; sin evidencia de proveedores reales", "No aplica", "07_REFERENCIAS_Y_ENLACES/MATRIZ_DE_TRAZABILIDAD.xlsx"),
    (34, "Gestión de hallazgos y escenario de proveedor.", "Datos personales/normas citadas en marco legal; relación hipotética", "No se indican artículos", "02_LEYES_Y_NORMATIVAS/INDICE_DE_NORMAS.xlsx"),
    (35, "Plan inicial de implementación y productos propuestos.", "Propuesta; no aprobado ni iniciado según el propio PDF", "No aplica", "07_REFERENCIAS_Y_ENLACES/MATRIZ_DE_TRAZABILIDAD.xlsx"),
    (36, "Conclusiones y límites de verificación.", "Referencias del marco legal/técnico; no se agregan nuevas citas", "No aplica", "00_LEEME/README_GENERAL.md"),
]

TABLES = [
    (1, "Clasificación inicial de prioridades de activos y servicios", 9, "Propuesta; requiere validación institucional."),
    (2, "Impacto potencial por categoría de activo", 10, "Escala cualitativa ilustrativa; no evaluación real."),
    (3, "Frecuencias iniciales propuestas para la revisión de activos y controles", 12, "Cadencias propuestas, no obligaciones legales."),
    (4, "Prioridad inicial de incidentes y escalamiento propuesto", 15, "Modelo propuesto, no canal oficial confirmado."),
    (5, "Campos mínimos recomendados para el inventario tecnológico", 20, "Plantilla recomendada."),
    (6, "Herramientas de apoyo para descubrimiento e inventario de activos", 22, "Opciones; no evidencia de uso."),
    (7, "Ejemplo de activos universitarios que requieren validación", 24, "Ejemplo ilustrativo."),
    (8, "Escala ordinal ilustrativa de probabilidad", 26, "Escala propuesta."),
    (9, "Matriz ilustrativa de riesgo inherente: impacto por probabilidad", 26, "Matriz propuesta."),
    (10, "Escenarios hipotéticos para análisis de riesgos universitarios", 27, "Escenarios hipotéticos."),
    (11, "Ejemplos de priorización y tratamiento de riesgos", 28, "Tratamientos por validar."),
    (12, "Clasificación de criticidad y supervisión de proveedores", 31, "Clasificación propuesta."),
    (13, "Indicadores propuestos para la evaluación continua de proveedores", 34, "Indicadores propuestos."),
    (14, "Fases propuestas para iniciar la implementación de controles", 35, "Plan no aprobado ni iniciado según el PDF."),
]


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def write(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text.rstrip() + "\n", encoding="utf-8")


def xml_cell(ref: str, value: object) -> str:
    if isinstance(value, (int, float)):
        return f'<c r="{ref}"><v>{value}</v></c>'
    safe = html.escape(str(value), quote=False)
    return f'<c r="{ref}" t="inlineStr"><is><t xml:space="preserve">{safe}</t></is></c>'


def col_name(n: int) -> str:
    result = ""
    while n:
        n, rem = divmod(n - 1, 26)
        result = chr(65 + rem) + result
    return result


def make_xlsx(path: Path, sheets: list[tuple[str, list[list[object]]]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    ns = "http://schemas.openxmlformats.org/spreadsheetml/2006/main"
    rel_ns = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
    content_types = [
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>',
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">',
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>',
        '<Default Extension="xml" ContentType="application/xml"/>',
        '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>',
    ]
    for i in range(len(sheets)):
        content_types.append(
            f'<Override PartName="/xl/worksheets/sheet{i+1}.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
        )
    content_types.append("</Types>")
    workbook_sheets = []
    rels = []
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as book:
        book.writestr(
            "[Content_Types].xml",
            "".join(content_types),
        )
        book.writestr(
            "_rels/.rels",
            '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
            "</Relationships>",
        )
        for i, (name, rows) in enumerate(sheets, 1):
            workbook_sheets.append(
                f'<sheet name="{html.escape(name, quote=True)}" sheetId="{i}" r:id="rId{i}"/>'
            )
            rels.append(
                f'<Relationship Id="rId{i}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet{i}.xml"/>'
            )
            max_cols = max((len(row) for row in rows), default=1)
            end_cell = f"{col_name(max_cols)}{len(rows)}"
            body = []
            for r, row in enumerate(rows, 1):
                cells = "".join(xml_cell(f"{col_name(c)}{r}", val) for c, val in enumerate(row, 1))
                body.append(f'<row r="{r}">{cells}</row>')
            sheet = (
                '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
                f'<worksheet xmlns="{ns}">'
                '<sheetViews><sheetView workbookViewId="0"><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews>'
                f'<sheetData>{"".join(body)}</sheetData>'
                f'<autoFilter ref="A1:{end_cell}"/>'
                "</worksheet>"
            )
            book.writestr(f"xl/worksheets/sheet{i}.xml", sheet)
        book.writestr(
            "xl/workbook.xml",
            '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            f'<workbook xmlns="{ns}" xmlns:r="{rel_ns}"><sheets>{"".join(workbook_sheets)}</sheets></workbook>',
        )
        book.writestr(
            "xl/_rels/workbook.xml.rels",
            '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            + "".join(rels)
            + "</Relationships>",
        )


def make_pdf(path: Path, lines: list[str]) -> None:
    page_lines: list[list[str]] = []
    current: list[str] = []
    for line in lines:
        if line == "":
            current.append("")
            continue
        is_heading = line.startswith("#")
        raw = line.lstrip("# ").strip()
        max_width = 88 if not is_heading else 72
        pieces = wrap(raw, max_width, break_long_words=True, break_on_hyphens=True) or [""]
        current.extend(pieces)
        if len(current) > 48:
            page_lines.append(current)
            current = []
    if current:
        page_lines.append(current)

    objects: list[bytes] = []
    def add_obj(data: bytes) -> int:
        objects.append(data)
        return len(objects)

    catalog_id = add_obj(b"")
    pages_id = add_obj(b"")
    font_id = add_obj(b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>")
    kids = []
    page_ids = []
    for index, content_lines in enumerate(page_lines, 1):
        commands = ["BT", "/F1 10 Tf", "48 790 Td", "14 TL"]
        for line in content_lines:
            normalized = line.encode("cp1252", "replace").decode("cp1252")
            escaped = normalized.replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)")
            commands.append(f"({escaped}) Tj")
            commands.append("T*")
        commands.extend([f"ET", "BT", "/F1 8 Tf", "48 28 Td", f"(Expediente CABACI - {index}) Tj", "ET"])
        stream = "\n".join(commands).encode("cp1252", "replace")
        content_id = add_obj(
            f"<< /Length {len(stream)} >>\nstream\n".encode("ascii") + stream + b"\nendstream"
        )
        page_id = add_obj(
            f"<< /Type /Page /Parent {pages_id} 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 {font_id} 0 R >> >> /Contents {content_id} 0 R >>".encode("ascii")
        )
        kids.append(f"{page_id} 0 R")
        page_ids.append(page_id)
    objects[catalog_id - 1] = f"<< /Type /Catalog /Pages {pages_id} 0 R >>".encode("ascii")
    objects[pages_id - 1] = f"<< /Type /Pages /Kids [{' '.join(kids)}] /Count {len(kids)} >>".encode("ascii")
    output = bytearray(b"%PDF-1.4\n%\xe2\xe3\xcf\xd3\n")
    offsets = [0]
    for i, obj in enumerate(objects, 1):
        offsets.append(len(output))
        output.extend(f"{i} 0 obj\n".encode("ascii"))
        output.extend(obj)
        output.extend(b"\nendobj\n")
    xref_offset = len(output)
    output.extend(f"xref\n0 {len(objects)+1}\n".encode("ascii"))
    output.extend(b"0000000000 65535 f \n")
    for offset in offsets[1:]:
        output.extend(f"{offset:010d} 00000 n \n".encode("ascii"))
    output.extend(
        f"trailer\n<< /Size {len(objects)+1} /Root {catalog_id} 0 R >>\nstartxref\n{xref_offset}\n%%EOF\n".encode("ascii")
    )
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(output)


def main() -> None:
    if OUT.exists():
        shutil.rmtree(OUT)
    for item in DIRS:
        (OUT / item).mkdir(parents=True, exist_ok=True)

    shutil.copy2(SOURCE_PDF, OUT / "01_DOCUMENTO_ORIGINAL" / "documento_original.pdf")
    shutil.copy2(SOURCE_PROMPT, OUT / "01_DOCUMENTO_ORIGINAL" / "prompt_solicitado.txt")

    legal_pdf_dir = OUT / "02_LEYES_Y_NORMATIVAS" / "PDF_OFICIALES"
    for law in LAWS:
        if law["file"]:
            source = PROBE / law["file"]
            if not source.exists():
                raise FileNotFoundError(source)
            shutil.copy2(source, legal_pdf_dir / law["file"])
        fiche = [
            f"# {law['name']}",
            "",
            f"- **Identificador:** {law['id']}",
            f"- **Número y título:** {law['name']}",
            f"- **Fecha de publicación:** {law['date']}",
            f"- **Entidad emisora:** {law['issuer']}",
            f"- **Artículos/incisos/disposiciones identificados como usados:** {law['articles']}",
            f"- **Uso atribuido por el PDF:** {law['used']}",
            f"- **Explicación sencilla:** {law['summary']}",
            f"- **Texto oficial:** {law['source']}",
            f"- **Estado de vigencia:** No se afirma la vigencia consolidada. Esta revisión no cotejó todas las modificatorias ni una versión oficial consolidada; confirmar en El Peruano/entidad competente antes de una decisión jurídica.",
        ]
        if law["file"]:
            fiche.append(f"- **Copia incluida:** `../PDF_OFICIALES/{law['file']}` (PDF obtenido del repositorio oficial del Congreso; el escaneo no tiene capa de texto detectable en esta revisión).")
        else:
            fiche.append("- **Copia incluida:** No. No se consiguió un PDF oficial directo verificable.")
        if law["extra"]:
            fiche.extend(["", f"> {law['extra']}"])
        write(OUT / "02_LEYES_Y_NORMATIVAS" / "FICHAS" / f"{law['id']}.md", "\n".join(fiche))

    for name in ["NIST_SP800-55r1.pdf", "NIST_SP800-55v1.pdf", "NIST_SP800-55v2.pdf"]:
        src = PROBE / name
        if src.exists():
            shutil.copy2(src, OUT / "04_FUENTES_BIBLIOGRAFICAS" / "PDF_NIST" / name)

    norm_rows = [[
        "ID", "Norma", "Fecha de publicación", "Entidad emisora", "Uso atribuido y páginas PDF",
        "Artículos identificados", "PDF oficial incluido", "Enlace oficial", "Vigencia verificada"
    ]]
    for law in LAWS:
        norm_rows.append([
            law["id"], law["name"], law["date"], law["issuer"], law["used"], law["articles"],
            "Sí" if law["file"] else "No; enlace de búsqueda oficial",
            law["source"], "No (no se comprobó texto consolidado)"
        ])
    make_xlsx(OUT / "02_LEYES_Y_NORMATIVAS" / "INDICE_DE_NORMAS.xlsx", [("Normas", norm_rows)])

    table_rows = [["Elemento", "Título", "Página PDF", "Naturaleza/observación"]]
    table_rows.extend([[f"Tabla {n}", title, page, note] for n, title, page, note in TABLES])
    table_rows.append(["Figura 1", "Puntos de entrada web públicos y componentes hipotéticos", 18, "Diagrama conceptual; el propio pie dice que no representa la arquitectura real."])
    table_rows.append(["Anexos", "No se identifican anexos separados en el PDF", "", "Ninguna hoja de cálculo/dataset externo se adjunta al original."])
    make_xlsx(OUT / "06_DATOS_TABLAS_Y_ANEXOS" / "INVENTARIO_DE_TABLAS_Y_FIGURAS.xlsx", [("Elementos", table_rows)])

    trace_rows = [[
        "Página PDF (física)", "Página impresa", "Tema o contenido", "Norma/fuente relacionada",
        "Artículo/inciso", "Fuente oficial/localizador", "Archivo dentro del ZIP", "Tipo de relación"
    ]]
    for page, topic, refs, articles, file in PAGE_ROWS:
        trace_rows.append([
            page, (page - 6 if page >= 7 else "Preliminar"), topic, refs,
            "No indicado en el PDF" if "No se indican artículos" in articles else articles,
            "Ver ENLACES_OFICIALES.md / INDICE_DE_NORMAS.xlsx", file,
            "Referencia explícita" if refs else "Sin referencia externa identificada; contenido/estructura del propio informe"
        ])
    make_xlsx(OUT / "07_REFERENCIAS_Y_ENLACES" / "MATRIZ_DE_TRAZABILIDAD.xlsx", [("Por página", trace_rows)])

    sources_md = [
        "# Referencias técnicas",
        "",
        "## Referencias expresamente mencionadas en el PDF",
        "",
        "El documento no incorpora una bibliografía final ni URL por referencia; usa claves internas (por ejemplo, `nist80030`, `iso27004`) dentro del texto. Las referencias siguientes se reconstruyen a partir de esos nombres, no de una lista bibliográfica completa.",
        "",
        "| ID | Referencia | Localizador oficial | Observación de uso |",
        "|---|---|---|---|",
    ]
    for ident, title, url, note in TECH:
        sources_md.append(f"| {ident} | {title} | {url} | {note} |")
    sources_md.extend([
        "",
        "### Diferencias de edición y límites",
        "",
        "- El PDF no identifica revisión/edición para SP 800-55, SP 800-63B ni la referencia NIST de respuesta a incidentes. No se asigna retroactivamente una edición como si fuera la utilizada.",
        "- NIST indica que SP 800-55 Rev. 1 fue retirado en diciembre de 2024 y reemplazado por SP 800-55 Vol. 1 y Vol. 2. Se incluyen sus PDFs oficiales actuales y un archivo histórico de Rev. 1 con el aviso de retiro.",
        "- NIST indica que SP 800-61 Rev. 2 fue reemplazado por Rev. 3 (abril de 2025). La referencia al alias `nistincident` no especifica versión; se enlaza la página oficial actual, sin afirmar que sea el texto usado.",
        "- ISO/IEC 27001 es de acceso comercial; el expediente incluye la ficha oficial de catálogo, no copia no autorizada del estándar.",
        "- No se descargó ISO/IEC 27004; ISO muestra la edición 2016 como publicada y en proceso de revisión para reemplazo.",
        "- Las fuentes técnicas son material relacionado/citado; no prueban que la Universidad use o haya implementado herramientas o estándares.",
        "",
        "## Herramientas mencionadas como opciones",
        "",
        "El PDF las presenta como opciones técnicas y advierte que no son evidencia de uso institucional. Los enlaces de esta lista son referencias complementarias localizadas; el PDF no contiene URLs bibliográficas completas.",
        "",
        "| Herramienta | Sitio/repositorio | Límite señalado en el informe |",
        "|---|---|---|",
    ])
    for name, url, note in TOOLS:
        sources_md.append(f"| {name} | {url} | {note} |")
    write(OUT / "04_FUENTES_BIBLIOGRAFICAS" / "REFERENCIAS_TECNICAS.md", "\n".join(sources_md))

    uni_md = [
        "# Instituciones y fuentes institucionales",
        "",
        "## Referencias/entidades del PDF y comprobación",
        "",
        "| Fuente | URL o portal | Resultado y alcance |",
        "|---|---|---|",
    ]
    for name, url, note in UNI:
        uni_md.append(f"| {name} | {url} | {note} |")
    uni_md.extend([
        "",
        "El PDF menciona OTI, jefatura de TI, vicerrectorados, imagen institucional, transparencia y canales sociales, pero no verifica su denominación, competencia ni vigencia. No se crean fichas de directorios ni se reproducen contactos personales. El documento también aclara que direcciones físicas no son canales de reporte de incidentes.",
        "",
        "Las páginas de inicio públicas solo permiten validar los nombres/rutas visibles. No acreditan arquitectura, datos tratados, proveedor, controles ni titularidad contractual. La página de Intranet redirige a autenticación; no se intentó acceso ni se recopilaron datos de sesión.",
        "",
        "## Instituciones que emiten o mantienen fuentes",
        "",
        "- Congreso de la República del Perú: textos de leyes y decretos legislativos incluidos.",
        "- Presidencia del Consejo de Ministros: portal para localizar el D.S. 029-2021-PCM.",
        "- Ministerio de Justicia y Derechos Humanos / Autoridad Nacional de Protección de Datos Personales: portales para localizar el D.S. 016-2024-JUS y normas de datos personales.",
        "- Diario Oficial El Peruano: publicación oficial y búsqueda de normas reglamentarias.",
        "- NIST (Estados Unidos) e ISO/IEC: referencias técnicas, no legislación peruana.",
    ])
    write(OUT / "05_INSTITUCIONES_Y_FUENTES_OFICIALES" / "FUENTES_INSTITUCIONALES.md", "\n".join(uni_md))

    links_md = [
        "# Enlaces oficiales y estado de comprobación",
        "",
        f"Comprobación de disponibilidad realizada el 9 de noviembre de 2026. Un resultado HTTP exitoso confirma que la URL respondió en esta revisión, no que su contenido siga vigente ni que se haya utilizado en el trabajo.",
        "",
        "## Normas peruanas: documentos oficiales",
        "",
        "| Norma | URL directa | Estado en esta revisión |",
        "|---|---|---|",
    ]
    for law in LAWS:
        state = "PDF descargado; respuesta 200 y tipo application/pdf" if law["file"] else "No se obtuvo enlace directo; usar portal oficial El Peruano"
        links_md.append(f"| {law['name']} | {law['source']} | {state} |")
    links_md.extend([
        "",
        "## Fuentes técnicas y catálogos",
        "",
        "| Referencia | URL | Estado/nota |",
        "|---|---|---|",
    ])
    for ident, title, url, note in TECH:
        state = "Página oficial consultada" if ident in {"T01", "T02", "T03", "T04", "T05", "T06", "T07", "T08"} else "El enlace canónico redirige/consulta; ver la nota de edición"
        links_md.append(f"| {title} | {url} | {state} |")
    links_md.extend([
        "",
        "## Sitios de herramientas e institución",
        "",
        "| Fuente | URL | Resultado de la comprobación |",
        "|---|---|---|",
    ])
    tool_status = {
        "ICANN Lookup": "Respondió (200).",
        "theHarvester": "Respondió (200).",
        "Recon-ng": "Respondió (200).",
        "Nmap": "Respondió (200).",
        "Greenbone": "Respondió (200).",
        "NetBox": "Redirección permanente (308) a sitio canónico.",
        "GLPI": "Respondió (200).",
        "OCS Inventory": "No se pudo verificar por fallo de transporte/DNS.",
        "osquery": "Respondió (200).",
        "Zabbix": "Respondió (200).",
        "Nagios": "Respondió (200).",
        "PRTG": "Respondió (200).",
        "Cisco Packet Tracer": "Respondió (200).",
        "OpenBAS": "Enlace de proyecto localizado como referencia complementaria; la URL exacta citada por el PDF no consta.",
    }
    for name, url, _ in TOOLS:
        links_md.append(f"| {name} | {url} | {tool_status[name]} |")
    for name, url, note in UNI:
        if name.startswith(("Portal UNA", "Campus", "Intranet")):
            state = "No resuelto (DNS/TLS)" if name.startswith("Portal UNA") else ("Redirige a pantalla de acceso; no es falla" if name.startswith("Campus") else "Redirige a autenticación; no es falla")
        elif "El Peruano" in name:
            state = "Portal oficial consultado; no se obtuvo documento directo para los dos DS."
        else:
            state = "Portal institucional localizado; la página listada funciona como índice de consulta, no como enlace al documento concreto."
        links_md.append(f"| {name} | {url} | {state} {note} |")
    links_md.extend([
        "",
        "## Cómo localizar las normas reglamentarias sin PDF adjunto",
        "",
        "En `https://busquedas.elperuano.pe/`, buscar literalmente `029-2021-PCM` o `016-2024-JUS`, abrir el resultado del Diario Oficial y descargar el texto/anexo. También se dejaron los portales oficiales de PCM, MINJUSDH y ANPD en `FUENTES_INSTITUCIONALES.md`. No se atribuye una URL directa que no se pudo comprobar.",
        "",
        "## Elementos no localizados/verificados",
        "",
        "- PDF oficial directo del D.S. 029-2021-PCM y del D.S. 016-2024-JUS: no obtenido en esta sesión; se proporciona el portal oficial de búsqueda.",
        "- Resoluciones rectorales, directivas internas, contratos, inventario de activos, proveedores, arquitectura, póliza ciber y canales institucionales de incidentes: no se identifican en el PDF como documentos concretos ni se localizaron en la recopilación.",
        "- Bibliografía formal/URL originales tras los alias de citas del PDF: no se adjuntó al archivo y no puede reconstruirse de forma inequívoca.",
        "- `MBAP` y `CMAP`: el propio PDF indica que no pudo asociar estas siglas con seguridad a productos/categorías.",
        "- Estado de vigencia consolidada de normas: no determinado. Los PDFs incluidos son documentos oficiales de origen, no compilaciones de modificatorias.",
    ])
    write(OUT / "07_REFERENCIAS_Y_ENLACES" / "ENLACES_OFICIALES.md", "\n".join(links_md))

    references_md = [
        "# Referencias completas identificadas",
        "",
        "## Normas citadas expresamente",
        "",
        "El PDF cita por nombre/número las siete normas listadas en `02_LEYES_Y_NORMATIVAS/INDICE_DE_NORMAS.xlsx`. Ningún artículo, inciso, numeral o disposición se señala de forma individual en el PDF; por ello no se adivinan artículos.",
        "",
        "| Norma | Uso que el PDF atribuye | Página física PDF | Copia |",
        "|---|---|---:|---|",
    ]
    for law in LAWS:
        pages = ", ".join(str(p) for p, _, refs, _, _ in PAGE_ROWS if law["id"] in refs or law["name"].split(",")[0] in refs)
        if law["id"] == "N04":
            pages = "11, 15, 16"
        if law["id"] == "N05":
            pages = "11, 15, 16"
        if law["id"] == "N07":
            pages = "7, 16"
        references_md.append(f"| {law['name']} | {law['used']} | {pages or '16'} | {'Sí' if law['file'] else 'No'} |")
    references_md.extend([
        "",
        "## Referencias técnicas",
        "",
        "Consúltese `04_FUENTES_BIBLIOGRAFICAS/REFERENCIAS_TECNICAS.md`. La lista separa títulos expresamente citados de ediciones actuales/relacionadas.",
        "",
        "## Entidades, herramientas, datos y productos del PDF",
        "",
        "- Instituciones y portales: UNA Puno, portal público, Campus Virtual e Intranet; véase `05_INSTITUCIONES_Y_FUENTES_OFICIALES/FUENTES_INSTITUCIONALES.md`.",
        "- Herramientas: ICANN Lookup/RDAP, theHarvester, Recon-ng, Nmap, Masscan, Greenbone/OpenVAS, NetBox, GLPI, OCS Inventory, osquery, Zabbix, Nagios, PRTG, Cisco Packet Tracer y OpenBAS. Masscan se menciona como opción de alto impacto, no se promueve uso operativo. Los enlaces identificados están en `ENLACES_OFICIALES.md`.",
        "- Datos/estadística: no se encontraron datasets ni resultados estadísticos observados; las tablas presentan propuestas, escalas y escenarios hipotéticos.",
        "- Tablas: 14; figura conceptual: 1. No se identifican anexos separados. Inventario en `06_DATOS_TABLAS_Y_ANEXOS/INVENTARIO_DE_TABLAS_Y_FIGURAS.xlsx`.",
        "- Resoluciones/directivas internas: el PDF recomienda buscarlas, pero no da número ni título verificable; no se afirma que existan.",
    ])
    write(OUT / "07_REFERENCIAS_Y_ENLACES" / "REFERENCIAS_COMPLETAS.md", "\n".join(references_md))

    write(
        OUT / "03_REGLAMENTOS_Y_DIRECTIVAS" / "README.md",
        """# Reglamentos, directivas y documentos institucionales

## Reglamentos citados

- D.S. N.° 029-2021-PCM, Reglamento del Decreto Legislativo N.° 1412.
- D.S. N.° 016-2024-JUS, Reglamento de la Ley N.° 29733.

El PDF menciona estos reglamentos por número, sin artículo o inciso. No se consiguió una descarga directa del texto oficial verificable en esta sesión; no se insertan PDFs de terceros ni se inventan URL. Véanse las fichas N03/N05 y `07_REFERENCIAS_Y_ENLACES/ENLACES_OFICIALES.md` para los portales oficiales y los pasos de consulta.

## Directivas y normas internas UNA Puno

El PDF recomienda buscar políticas/resoluciones internas para correo, contraseñas, Wi-Fi, laboratorios, privacidad y respuesta a incidentes, pero no identifica un número, título o acto concreto. No se atribuye existencia, aprobación o vigencia a documentos no localizados.
""",
    )
    write(
        OUT / "06_DATOS_TABLAS_Y_ANEXOS" / "NOTA_DATOS_Y_ANEXOS.md",
        """# Datos, tablas, figuras y anexos

El documento contiene 14 tablas y una figura conceptual. Se listan en `INVENTARIO_DE_TABLAS_Y_FIGURAS.xlsx`, con página física del PDF y nota de naturaleza.

No se detectan datasets, tablas estadísticas observadas, encuestas, anexos independientes ni evidencia de que los activos/proveedores descritos sean datos institucionales reales. El propio informe califica sus ejemplos, puntuaciones, arquitectura, cadencias e indicadores como propuestas o escenarios que requieren validación. Para consultarlos, revisar el PDF original incluido en `01_DOCUMENTO_ORIGINAL/`.
""",
    )
    write(
        OUT / "02_LEYES_Y_NORMATIVAS" / "README.md",
        """# Leyes y normativas

El índice de normas y las fichas individuales registran título, número, fecha de publicación, emisor, uso atribuido, artículos que el PDF especifica (ninguno), enlace oficial y limitaciones.

Las copias de cinco leyes/decretos legislativos provienen del repositorio oficial del Congreso y están en `PDF_OFICIALES/`. Son escaneos oficiales sin capa de texto detectada en esta revisión; las dos normas reglamentarias citadas no se descargaron directamente y se documenta el localizador oficial de El Peruano. Los archivos originales no son textos consolidados. No se declara estado de vigencia.
""",
    )

    # Inventory includes itself and the generated README files; the ZIP is a sibling, not an internal file.
    inventory = [
        ["Ruta relativa", "Tipo", "Descripción/uso", "Origen", "Páginas PDF relacionadas", "SHA-256 (si aplica)"],
    ]
    description_map = {
        "01_DOCUMENTO_ORIGINAL/documento_original.pdf": ("PDF", "Original de 36 páginas; documento base del análisis.", "Archivo proporcionado en cabasi.", "páginas 1–36"),
        "01_DOCUMENTO_ORIGINAL/prompt_solicitado.txt": ("TXT", "Instrucciones fuente de esta recopilación.", "Archivo proporcionado en cabasi.", "N/A"),
        "00_LEEME/README_GENERAL.md": ("MD", "Guía integral del contenido, origen y límites.", "Generado para el expediente.", "1–36"),
        "00_LEEME/README_GENERAL.pdf": ("PDF", "Versión PDF de la guía integral.", "Generado para el expediente.", "1–36"),
        "02_LEYES_Y_NORMATIVAS/INDICE_DE_NORMAS.xlsx": ("XLSX", "Índice estructurado de las siete normas.", "PDF original y fuentes oficiales enlazadas.", "7, 11, 15–17"),
        "07_REFERENCIAS_Y_ENLACES/MATRIZ_DE_TRAZABILIDAD.xlsx": ("XLSX", "Una fila por cada página física del PDF.", "Análisis página por página.", "1–36"),
        "06_DATOS_TABLAS_Y_ANEXOS/INVENTARIO_DE_TABLAS_Y_FIGURAS.xlsx": ("XLSX", "14 tablas, 1 figura y anotación de anexos.", "PDF original.", "5–6, 9–10, 12, 15, 18, 20, 22, 24, 26–28, 31, 34–35"),
    }
    all_files = sorted(p for p in OUT.rglob("*") if p.is_file())
    for path in all_files:
        rel = path.relative_to(OUT).as_posix()
        typ, desc, origin, pages = description_map.get(
            rel,
            (
                path.suffix.lstrip(".").upper() or "Archivo",
                path.name,
                "Generado para el expediente o descargado de la fuente indicada en el archivo.",
                "Véase README/matriz",
            ),
        )
        digest = sha256(path) if path.suffix.lower() == ".pdf" else ""
        inventory.append([rel, typ, desc, origin, pages, digest])
    make_xlsx(OUT / "08_INVENTARIO_GENERAL" / "INVENTARIO_DE_ARCHIVOS.xlsx", [("Archivos", inventory)])

    readme = [
        "# Expediente documental — Primera etapa de la metodología CABACI - UNAP",
        "",
        "**Documento base:** `01_DOCUMENTO_ORIGINAL/documento_original.pdf` (36 páginas físicas; fechado 6 de octubre de 2026).",
        "**Fecha de recopilación:** 9 de noviembre de 2026.",
        "**Alcance:** análisis página por página, rastreo de referencias nombradas, adquisición de fuentes oficiales descargables y documentación explícita de lo que no se pudo localizar/verificar.",
        "",
        "## Hallazgos principales y límites",
        "",
        "- El PDF no contiene una bibliografía final con URLs bibliográficas, ni cita artículos/incisos/numerales específicos de las leyes. Nombra siete normas peruanas; las páginas de uso y detalles están en las fichas y la matriz.",
        "- Se descargaron cinco documentos PDF del repositorio oficial del Congreso: Leyes 27658, 29733, 30096 y 30220, y D. Leg. 1412. Son documentos oficiales de origen; el texto extraído no permitió leer artículos por ser escaneos. No son consolidaciones de modificatorias.",
        "- No se descargó el texto oficial directo de los D.S. 029-2021-PCM ni 016-2024-JUS. Se indica el portal oficial de El Peruano y los portales ministeriales para localizarlos.",
        "- No se atribuyen artículos como usados: el PDF no menciona números de artículos, incisos o disposiciones. Tampoco se declara vigencia consolidada: se requiere comprobar modificatorias y texto vigente con asesoría jurídica.",
        "- El PDF no proporciona evidencia institucional de controles, proveedores, arquitectura, activos, pólizas o canales de respuesta. Los casos y las tablas son expresamente propuestas/ilustraciones.",
        "- Se identificaron 14 tablas y una figura conceptual; no se encontraron datasets estadísticos ni anexos independientes.",
        "",
        "## Contenido de cada carpeta",
        "",
        "- `00_LEEME/`: esta guía en Markdown y PDF.",
        "- `01_DOCUMENTO_ORIGINAL/`: el PDF recibido y el prompt que describe la tarea.",
        "- `02_LEYES_Y_NORMATIVAS/`: índice de siete normas, siete fichas individuales y cinco PDFs oficiales descargados. Las fichas de reglamentos explican cómo consultar los textos no descargados.",
        "- `03_REGLAMENTOS_Y_DIRECTIVAS/`: reglamentos citados y límites de localización; constancia de que no se identifican resoluciones/directivas internas concretas.",
        "- `04_FUENTES_BIBLIOGRAFICAS/`: referencias técnicas, URLs, ediciones conocidas, reemplazos/estado editorial y PDFs NIST relacionados. No se incluye ISO con copyright comercial.",
        "- `05_INSTITUCIONES_Y_FUENTES_OFICIALES/`: instituciones y páginas públicas nombradas, resultado de consulta y límite de lo que una portada pública permite concluir.",
        "- `06_DATOS_TABLAS_Y_ANEXOS/`: inventario de tablas/figura y nota sobre datos/anexos.",
        "- `07_REFERENCIAS_Y_ENLACES/`: lista de enlaces, estado de comprobación, bibliografía reconstruida con cautela y matriz de trazabilidad de las 36 páginas físicas.",
        "- `08_INVENTARIO_GENERAL/`: índice de archivos incluido y huellas SHA-256 de PDFs.",
        "",
        "## Cómo leer la matriz",
        "",
        "`07_REFERENCIAS_Y_ENLACES/MATRIZ_DE_TRAZABILIDAD.xlsx` tiene una fila por página física. `Página impresa` refleja la paginación del documento (página física menos seis desde el inicio del cuerpo); páginas preliminares se identifican como tales. La columna de artículos dice `No indicado en el PDF` cuando la fuente se menciona pero no se cita una disposición específica. Las filas sin fuente externa identificada se señalan así; no se rellenan con documentos relacionados como si fueran fuentes usadas.",
        "",
        "## Archivos normativos y fechas",
        "",
        "Las fechas de publicación indicadas en el índice corresponden a los actos citados. El repositorio del Congreso respondió con PDF para las cinco normas descargadas. Para los dos decretos supremos se proporciona búsqueda oficial, no una copia no verificada. La copia de una ley original no acredita por sí sola el estado jurídico consolidado en 2026.",
        "",
        "## Verificación de enlaces",
        "",
        "El reporte `ENLACES_OFICIALES.md` distingue respuestas exitosas, redirecciones, páginas de autenticación y fallos de transporte. La comprobación de disponibilidad es puntual (9-11-2026); no garantiza permanencia futura. Las URL originales completas de las claves bibliográficas no están impresas en el PDF y, por tanto, la reconstrucción es explícita.",
        "",
        "## Elementos no conseguidos o no verificables",
        "",
        "1. PDF directo oficial de ambos reglamentos (D.S. 029-2021-PCM y D.S. 016-2024-JUS): consultar El Peruano por número/año.",
        "2. Resoluciones/directivas internas de UNA Puno: no se identifican por número/título y no se presume que existan.",
        "3. Artículos, incisos y numerales legales usados: el PDF no los cita.",
        "4. Bibliografía y URLs originales: ausentes del PDF; se reconstruyeron títulos a partir de claves internas.",
        "5. Vigencia consolidada y modificatorias de las leyes: no determinadas.",
        "6. Página principal UNA Puno y OCS Inventory: no se pudieron verificar desde esta sesión; se conservan como referencias citadas y se anota el fallo.",
        "7. Contratos, proveedores, datos estadísticos, anexos, arquitectura, inventario real, contactos confirmados y póliza de ciberseguro: no localizados y el PDF no los presenta como hechos comprobados.",
        "",
        "## Integridad",
        "",
        "El inventario interno incluye el hash SHA-256 de cada PDF. El ZIP se entrega en la carpeta `cabasi` como archivo hermano de esta carpeta y no se incluye a sí mismo dentro del inventario.",
    ]
    readme_text = "\n".join(readme)
    write(OUT / "00_LEEME" / "README_GENERAL.md", readme_text)
    pdf_lines = []
    for line in readme:
        if line.startswith("# "):
            pdf_lines.append(line[2:])
            pdf_lines.append("=" * min(50, len(line) - 2))
        elif line.startswith("## "):
            pdf_lines.append("")
            pdf_lines.append(line[3:].upper())
        elif line.startswith("- "):
            pdf_lines.append("• " + line[2:])
        else:
            pdf_lines.append(line)
    make_pdf(OUT / "00_LEEME" / "README_GENERAL.pdf", pdf_lines)

    # Inventory again now that the README and content files exist; the inventory workbook self-lists.
    all_files = sorted(p for p in OUT.rglob("*") if p.is_file() and p.name != "INVENTARIO_DE_ARCHIVOS.xlsx")
    inventory = [["Ruta relativa", "Tipo", "Descripción/uso", "Origen", "Páginas PDF relacionadas", "SHA-256 (si aplica)"]]
    for path in all_files:
        rel = path.relative_to(OUT).as_posix()
        typ, desc, origin, pages = description_map.get(
            rel,
            (path.suffix.lstrip(".").upper() or "Archivo", path.name, "Generado o descargado de fuente enlazada.", "Véase README/matriz"),
        )
        inventory.append([rel, typ, desc, origin, pages, sha256(path) if path.suffix.lower() == ".pdf" else ""])
    inventory.append([
        "08_INVENTARIO_GENERAL/INVENTARIO_DE_ARCHIVOS.xlsx",
        "XLSX",
        "Este inventario.",
        "Generado para el expediente.",
        "N/A",
        "",
    ])
    make_xlsx(OUT / "08_INVENTARIO_GENERAL" / "INVENTARIO_DE_ARCHIVOS.xlsx", [("Archivos", inventory)])

    if ZIP_PATH.exists():
        ZIP_PATH.unlink()
    with zipfile.ZipFile(ZIP_PATH, "w", zipfile.ZIP_DEFLATED, compresslevel=8) as archive:
        for path in sorted(OUT.rglob("*")):
            if path.is_file():
                archive.write(path, path.relative_to(OUT).as_posix())
    print(f"Created: {OUT}")
    print(f"ZIP: {ZIP_PATH}")
    print(f"Internal files: {sum(1 for p in OUT.rglob('*') if p.is_file())}")
    print(f"ZIP bytes: {ZIP_PATH.stat().st_size}")
    print(f"Original SHA-256: {sha256(SOURCE_PDF)}")


if __name__ == "__main__":
    main()
