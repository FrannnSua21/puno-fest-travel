from __future__ import annotations

import hashlib
import shutil
import sys
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from build_cabaci_expediente import make_pdf, make_xlsx


ROOT = Path(r"C:\CODIGOS\Flutter Apps\aplicativo\apk\cabasi")
PACKAGE = ROOT / "UNAP"
STAGING = PACKAGE / "01_PDF_OFICIALES"
ZIP_PATH = ROOT / "UNAP.zip"
PRIOR_DOSSIER = ROOT / "PROYECTO_DOCUMENTACION_COMPLETA"


DOCS = [
    {
        "key": "PEI_UNAP_2024-2030.pdf",
        "dest": "01_INSTITUCIONAL_Y_PLANIFICACION/PDF/PEI_UNAP_2024-2030.pdf",
        "title": "Plan Estratégico Institucional 2024-2030 de la Universidad Nacional del Altiplano",
        "date": "Plan 2024-2030; copia localizada en portal institucional en junio de 2024; no se identificó número de resolución aprobatoria dentro de la copia revisada.",
        "pages": 42,
        "scope": "Institucional; planeamiento estratégico.",
        "summary": "Marco estratégico institucional. Incluye la política de gestión institucional y gobierno digital, y una política de gestión de riesgos orientada a riesgos/desastres. No es un plan técnico de recuperación de servicios TI.",
        "url": "https://transparencia.unap.edu.pe/web/wp-content/uploads/2024/06/PEI.-2024-2030-UNA-PUNO.pdf",
        "status": "Vigencia institucional no confirmada; es el PEI rotulado 2024-2030. Verificar modificaciones posteriores.",
    },
    {
        "key": "POI_UNAP_2025.pdf",
        "dest": "01_INSTITUCIONAL_Y_PLANIFICACION/PDF/POI_UNAP_2025.pdf",
        "title": "Plan Operativo Institucional 2025, correspondiente al PEI 2024-2030",
        "date": "Año operativo 2025; documento basado en el POI Multianual 2025-2027 y PIA 2025. El PDF cita la R.R. N.° 3712-2024-R-UNA (30-12-2024) para el PIA.",
        "pages": 166,
        "scope": "Institucional; programación operativa anual.",
        "summary": "Desagrega actividades operativas de la Universidad para 2025. No debe leerse como un plan actual para 2026 ni como un plan de contingencia TI.",
        "url": "https://transparencia.unap.edu.pe/web/wp-content/uploads/2025/04/POI-2025.pdf",
        "status": "Ejercicio 2025; histórico para el año actual 2026.",
    },
    {
        "key": "ESTATUTO_UNAP_2023.pdf",
        "dest": "01_INSTITUCIONAL_Y_PLANIFICACION/PDF/ESTATUTO_UNAP_2023.pdf",
        "title": "Estatuto de la Universidad Nacional del Altiplano 2023",
        "date": "Edición 2023; portada señala aprobación por Resoluciones de Asamblea Universitaria N.° 008-2023-AU-UNA y N.° 021-2023-AU-UNA.",
        "pages": 128,
        "scope": "Institucional; marco de organización y competencias.",
        "summary": "Norma estatutaria de la Universidad. Sirve de contexto para estructura, atribuciones y gobierno; no es una política específica de ciberseguridad.",
        "url": "https://transparencia.unap.edu.pe/web/wp-content/uploads/2023/12/ESTATUTO-2023-UNA-PUNO.pdf",
        "status": "Copia oficial publicada; no se comprobó si hubo reforma posterior.",
    },
    {
        "key": "MEMORIA_INSTITUCIONAL_UNAP_2021.pdf",
        "dest": "01_INSTITUCIONAL_Y_PLANIFICACION/PDF/MEMORIA_INSTITUCIONAL_UNAP_2021.pdf",
        "title": "Memoria Institucional 2021",
        "date": "Aprobada por Resolución de Asamblea Universitaria N.° 006-2022-AU-UNA, de 4 de julio de 2022.",
        "pages": 213,
        "scope": "Institucional; memoria anual histórica.",
        "summary": "Informe institucional retrospectivo correspondiente a 2021. Útil como antecedente y no como fotografía actual de servicios, recursos o estructura.",
        "url": "https://transparencia.unap.edu.pe/web/wp-content/uploads/2022/07/MEMORIA-INSTITUCIONAL-2021.pdf",
        "status": "Histórico; periodo 2021.",
    },
    {
        "key": "EVALUACION_INSTITUCIONAL_PEI_POI_2023_S1.pdf",
        "dest": "01_INSTITUCIONAL_Y_PLANIFICACION/PDF/EVALUACION_INSTITUCIONAL_PEI_POI_2023_S1.pdf",
        "title": "Informe de Evaluación Institucional PEI/POI 2023, primer semestre",
        "date": "22 de diciembre de 2023.",
        "pages": 90,
        "scope": "Institucional; evaluación semestral del PEI/POI.",
        "summary": "Registra que la AEI 5.1 de estimación del riesgo de desastres y la AEI 5.2 de prevención y contingencia frente a riesgos de desastre tuvieron avance ND (no determinado) para el periodo evaluado. El informe no mide ciberseguridad ni continuidad de aplicaciones.",
        "url": "https://transparencia.unap.edu.pe/web/wp-content/uploads/2024/04/Informe-de-Evaluacion-Institucional-PEI-POI-2023-Primer-semestre.pdf",
        "status": "Histórico; evaluación del primer semestre de 2023.",
    },
    {
        "key": "RR_0538-2024_R_UNA.pdf",
        "dest": "02_GOBIERNO_DIGITAL_Y_SEGURIDAD/PDF/RR_0538-2024_R_UNA.pdf",
        "title": "Resolución Rectoral N.° 0538-2024-R-UNA: Comité de Gobierno Digital",
        "date": "13 de marzo de 2024.",
        "pages": 2,
        "scope": "Institucional; gobernanza digital y seguridad de la información.",
        "summary": "Constituye el Comité de Gobierno Digital. Define entre sus funciones promover prácticas de seguridad digital, gestionar y documentar el Sistema de Gestión de Seguridad de la Información y vigilar la normativa correspondiente. La resolución acredita una asignación de gobierno, no que un SGSI, plan de continuidad o controles técnicos estén implantados hoy.",
        "url": "https://transparencia.unap.edu.pe/web/wp-content/uploads/2024/04/RR-0538-2024-R-UNA.pdf",
        "status": "Resolución histórica de 2024; composición/efectos actuales no confirmados.",
    },
    {
        "key": "RES_D_128-2020_COMITE_CONTINGENCIA_COVID_FTS.pdf",
        "dest": "03_CONTINGENCIA_Y_CONTINUIDAD/PDF/RES_D_128-2020_COMITE_CONTINGENCIA_COVID_FTS.pdf",
        "title": "Resolución de Decanato N.° 128-2020-D-FTS-UNA-P: Comité de Contingencia COVID-19 de la Facultad de Trabajo Social",
        "date": "3 de septiembre de 2020.",
        "pages": 2,
        "scope": "Facultad de Trabajo Social; contingencia sanitaria COVID-19.",
        "summary": "Conforma y nomina un comité de contingencia COVID-19 de la Facultad de Trabajo Social. No es un plan institucional general, plan de recuperación ante desastres TI ni plan de ciberseguridad.",
        "url": "https://transparencia.unap.edu.pe/web/wp-content/uploads/2020/09/RESOL-128-2020-CONFORMAR-EL-COMITE-DE-CONTINGENCIA-DEL-COVID-19-DE-LA-FACULTAD-DE-TRABAJO-SOCIALF-1F-3-1.pdf",
        "status": "Histórico; pandemia y ámbito de una facultad.",
    },
    {
        "key": "RES_D_054-2022_CONTINUIDAD_ACADEMICA.pdf",
        "dest": "03_CONTINGENCIA_Y_CONTINUIDAD/PDF/RES_D_054-2022_CONTINUIDAD_ACADEMICA.pdf",
        "title": "Resolución de Decanato N.° 054-2022-D-FTS-UNA-P: continuidad de actividades académicas",
        "date": "23 de marzo de 2022.",
        "pages": 2,
        "scope": "Facultad de Trabajo Social; continuidad educativa durante la emergencia sanitaria.",
        "summary": "Aprueba la continuidad virtual de actividades académicas de la Facultad durante el semestre I-2022, con excepciones semipresenciales. No especifica recuperación tecnológica ni seguridad de aplicaciones.",
        "url": "https://transparencia.unap.edu.pe/web/wp-content/uploads/2022/09/RESOL-054-2022-APROBAR-LA-CONTINUIDAD-DEL-DESARROLLO-VIRTUAL-DE-LAS-ACTIVIDADES-ACADEMICAS-DURANTE-EL-I-SEMESTRE-20223FF.pdf",
        "status": "Histórico; semestre I-2022.",
    },
]

LAWS = [
    ("L01", "Decreto Legislativo N.° 1412, Ley de Gobierno Digital", "https://www.leyes.congreso.gob.pe/Documentos/DecretosLegislativos/01412.pdf", "PDF oficial adjunto", "Base legal nacional citada por la R.R. 0538-2024-R-UNA."),
    ("L02", "Ley N.° 29733, Ley de Protección de Datos Personales", "https://www.leyes.congreso.gob.pe/Documentos/Leyes/29733.pdf", "PDF oficial adjunto", "Contexto de privacidad y protección de datos; no implica que la R.R. 0538 detalle artículos de esta Ley."),
    ("L03", "Ley N.° 30220, Ley Universitaria", "https://www.leyes.congreso.gob.pe/Documentos/Leyes/30220.pdf", "PDF oficial adjunto", "Contexto institucional; citada por Estatuto y actos de la Universidad."),
    ("L04", "D.S. N.° 029-2021-PCM, Reglamento del D. Leg. 1412", "https://busquedas.elperuano.pe/", "Enlace al portal oficial; PDF directo no localizado", "Buscar por número y año en El Peruano."),
    ("L05", "R.M. N.° 119-2018-PCM y R.M. N.° 087-2019-PCM", "https://busquedas.elperuano.pe/", "Enlace al portal oficial; PDFs directos no localizados", "La R.R. 0538 las menciona como antecedente del Comité; consultar edición oficial."),
]

SERVICES = [
    ("Portal institucional", "https://www.unap.edu.pe/", "Nombre/dominio citado por la Universidad y por el documento base CABACI.", "No se pudo resolver el sitio desde esta sesión; consultar portal institucional.", "Sitio público; no permite inferir backend."),
    ("Campus Virtual", "https://campus.unap.edu.pe/", "Punto de acceso público de plataforma académica.", "Se observó redirección/pantalla de inicio de sesión; sin iniciar sesión.", "No se confirmaron proveedor, infraestructura, datos internos o plan alternativo."),
    ("Intranet", "https://intranet.unap.edu.pe/", "Punto de acceso institucional.", "La comprobación redirigió a autenticación.", "No se inició sesión, escaneó ni probó el servicio."),
    ("Portal de Transparencia UNAP", "https://transparencia.unap.edu.pe/web/", "Repositorio público consultado para obtener los documentos del paquete.", "Consultado; incluye secciones de transparencia y documentos de gestión.", "No es un inventario de aplicaciones ni cubre información restringida."),
    ("Portal Transparencia Estándar UNA Puno", "https://transparencia.unap.edu.pe/web/portal-de-transparencia-estandar-una-puno/", "Acceso a rubros de datos generales, planeamiento, presupuesto, personal y contratación.", "Enlace institucional público.", "Revisar cada rubro para archivos de periodo vigente."),
    ("Documentos de gestión", "https://transparencia.unap.edu.pe/web/documentos-de-gestion/", "Sección que lista Estatuto, TUPA, PEI/POI, reglamentos y memorias.", "Consultado.", "La lista visible incluye documentos de distintos años; verificar actualidad."),
    ("Solicitud de acceso a información pública", "https://facilita.gob.pe/t/3760", "Canal oficial enlazado desde el portal de transparencia.", "Enlace público del portal institucional.", "Usarlo para solicitar planes de contingencia TI, recuperación, continuidad, políticas vigentes, inventario público de servicios y últimas resoluciones pertinentes."),
]

FINDINGS = [
    "La evidencia institucional más directa sobre ciberseguridad localizada es la Resolución Rectoral N.° 0538-2024-R-UNA, que formaliza un Comité de Gobierno Digital y le asigna funciones relacionadas con seguridad digital y el Sistema de Gestión de Seguridad de la Información (SGSI).",
    "El PEI 2024-2030 contempla gobierno digital y una política de gestión de riesgos. Es planeamiento institucional y no especifica procedimientos técnicos de respaldo, RTO/RPO, recuperación de Campus Virtual o Intranet, ni contactos de emergencia TI.",
    "El Informe de Evaluación Institucional del primer semestre de 2023 reportó como ND (no determinado) el avance de las acciones institucionales AEI 5.1 (estimación de riesgo de desastres) y AEI 5.2 (prevención/contingencia frente a desastres). Es un dato histórico sobre riesgo de desastres, no una calificación de ciberseguridad.",
    "Se localizaron dos actos de contingencia/continuidad vinculados a COVID-19 y a la Facultad de Trabajo Social (2020 y 2022). Son evidencia histórica de continuidad sanitaria/académica de una facultad; no son plan de contingencia de sistemas, ciberincidentes, recuperación ante ransomware ni política vigente para toda la Universidad.",
    "En las fuentes públicas consultadas no se localizó un documento institucional vigente y específico de continuidad de servicios TI, recuperación ante desastres tecnológicos, respuesta a incidentes cibernéticos, copias de seguridad o recuperación de aplicaciones. Esto significa no localizado en esta revisión; no prueba que no exista.",
]


def digest(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def write(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text.rstrip() + "\n", encoding="utf-8")


def build() -> None:
    for sub in [
        "00_LEEME",
        "01_INSTITUCIONAL_Y_PLANIFICACION/PDF",
        "01_INSTITUCIONAL_Y_PLANIFICACION/FICHAS",
        "02_GOBIERNO_DIGITAL_Y_SEGURIDAD/PDF",
        "02_GOBIERNO_DIGITAL_Y_SEGURIDAD/FICHAS",
        "03_CONTINGENCIA_Y_CONTINUIDAD/PDF",
        "03_CONTINGENCIA_Y_CONTINUIDAD/FICHAS",
        "04_MARCO_NORMATIVO/PDF_OFICIALES",
        "04_MARCO_NORMATIVO/FICHAS",
        "05_APLICACIONES_Y_SERVICIOS",
        "06_FUENTES_Y_TRAZABILIDAD",
        "07_INVENTARIO",
    ]:
        (PACKAGE / sub).mkdir(parents=True, exist_ok=True)

    doc_rows = [[
        "ID", "Título", "Fecha/periodo", "Emisor/ámbito", "Páginas",
        "Qué contiene y relevancia", "Alcance/no inferir", "Fuente oficial", "Estado",
        "Ruta en el ZIP", "SHA-256"
    ]]

    for i, doc in enumerate(DOCS, 1):
        source = STAGING / doc["key"]
        destination = PACKAGE / doc["dest"]
        destination.parent.mkdir(parents=True, exist_ok=True)
        if source.exists():
            shutil.move(str(source), str(destination))
        elif not destination.exists():
            raise FileNotFoundError(f"Missing both staging and packaged source: {source}")
        rel = destination.relative_to(PACKAGE).as_posix()
        fiche = [
            f"# {doc['title']}",
            "",
            f"- **Archivo:** `{rel}`",
            f"- **Fecha/periodo:** {doc['date']}",
            f"- **Páginas:** {doc['pages']}",
            f"- **Ámbito:** {doc['scope']}",
            f"- **Descripción:** {doc['summary']}",
            f"- **Fuente oficial directa:** {doc['url']}",
            f"- **Estado/limitación:** {doc['status']}",
            "- **Nota de verificación:** el archivo fue descargado desde el portal institucional de transparencia de la UNAP. La copia descargada no acredita por sí sola que el acto siga vigente, que la política haya sido implementada o que no haya actos posteriores.",
        ]
        write(PACKAGE / doc["dest"].replace("/PDF/", "/FICHAS/").replace(".pdf", ".md"), "\n".join(fiche))
        doc_rows.append([
            f"U{i:02d}", doc["title"], doc["date"], doc["scope"], doc["pages"],
            doc["summary"], doc["status"], doc["url"], "Copia oficial publicada; actualidad según ficha",
            rel, digest(destination),
        ])

    # The following file was found under a security keyword, but inspection showed it is
    # an ethics-in-research regulation rather than a security/contingency document.
    irrelevant = STAGING / "RR_0065-2023_R_UNA_REGLAMENTO_MANUAL.pdf"
    if irrelevant.exists():
        irrelevant.unlink()
    for name in [
        "ESTATUTO_UNAP_2023.pdf.txt",
        "EVALUACION_INSTITUCIONAL_PEI_POI_2023_S1.pdf.txt",
        "PEI_UNAP_2024-2030.pdf.txt",
        "POI_UNAP_2025.pdf.txt",
        "RES_D_128-2020_COMITE_CONTINGENCIA_COVID_FTS.pdf.txt",
        "RR_0538-2024_R_UNA.pdf.txt",
    ]:
        path = STAGING / name
        if path.exists():
            path.unlink()
    if STAGING.exists() and not any(STAGING.iterdir()):
        STAGING.rmdir()

    legal_rows = [["ID", "Norma", "Fuente oficial", "Archivo/localizador", "Relación con UNAP", "Artículos citados específicamente en documentos UNAP"]]
    source_legal = PRIOR_DOSSIER / "02_LEYES_Y_NORMATIVAS" / "PDF_OFICIALES"
    legal_files = {
        "DLeg_1412.pdf": ("04_MARCO_NORMATIVO/PDF_OFICIALES/DLeg_1412.pdf", "L01"),
        "Ley_29733.pdf": ("04_MARCO_NORMATIVO/PDF_OFICIALES/Ley_29733.pdf", "L02"),
        "Ley_30220.pdf": ("04_MARCO_NORMATIVO/PDF_OFICIALES/Ley_30220.pdf", "L03"),
    }
    for fname, (dest, ident) in legal_files.items():
        src = source_legal / fname
        if not src.exists():
            raise FileNotFoundError(src)
        target = PACKAGE / dest
        shutil.copy2(src, target)
        law = next(row for row in LAWS if row[0] == ident)
        legal_rows.append([law[0], law[1], law[2], dest, law[4], "La resolución RR 0538 no identifica artículos de estas leyes como fundamento; ver el texto de cada acto."])
    for law in LAWS:
        if law[0] in {value[1] for value in legal_files.values()}:
            continue
        fiche_name = f"{law[0]}_nota.md"
        write(
            PACKAGE / "04_MARCO_NORMATIVO" / "FICHAS" / fiche_name,
            f"# {law[1]}\n\n- **Fuente oficial de consulta:** {law[2]}\n- **Disponibilidad:** {law[3]}\n- **Relación:** {law[4]}\n- **Artículos específicos usados:** no se atribuyen artículos adicionales sin una cita explícita del acto correspondiente.\n",
        )
        legal_rows.append([law[0], law[1], law[2], law[3], law[4], "No se añade una cita de artículos no comprobada."])

    write(
        PACKAGE / "02_GOBIERNO_DIGITAL_Y_SEGURIDAD" / "HALLAZGOS_Y_BRECHAS.md",
        "# Gobierno digital, seguridad y continuidad: hallazgos UNAP\n\n"
        "## Fuentes institucionales revisadas\n\n"
        + "\n".join(f"- {item}" for item in FINDINGS)
        + "\n\n## Lectura correcta de la Resolución Rectoral N.° 0538-2024-R-UNA\n\n"
        "El documento, fechado el 13 de marzo de 2024, constituye el Comité de Gobierno Digital. Identifica a la OTI como liderazgo de gobierno/transformación digital y asigna la función de Oficial de Seguridad de la Información al jefe de la Subunidad de Gobierno Electrónico. Entre las funciones del comité, el artículo segundo incluye gestionar recursos para un SGSI, promover prácticas de seguridad digital, elaborar informes de progreso y gestionar/documentar el SGSI. Esto es un mandato de gobernanza en el texto del acto; no es evidencia de que el SGSI, una aplicación de respuesta a incidentes o una contingencia tecnológica estén operativos en 2026.\n\n"
        "## Lo que no se encontró\n\n"
        "- Plan institucional vigente de recuperación de servicios/aplicaciones TI.\n"
        "- Procedimientos públicos de continuidad para Campus Virtual, Intranet o portal, con tiempos de recuperación aprobados.\n"
        "- Plan de respuesta a incidentes cibernéticos o documento operativo de respaldo/restauración.\n"
        "- Inventario oficial público de sistemas, proveedores y dependencias técnicas.\n\n"
        "La búsqueda se limitó a fuentes institucionales públicas consultables y al repositorio de transparencia; ausencia de hallazgo no prueba inexistencia. Para conocer el estado vigente, solicitar información a través del canal de acceso a información pública indicado en `05_APLICACIONES_Y_SERVICIOS/INVENTARIO_Y_VERIFICACION.md`.\n",
    )
    write(
        PACKAGE / "03_CONTINGENCIA_Y_CONTINUIDAD" / "LEEME_CONTINGENCIA.md",
        "# Contingencia y continuidad: alcance de los PDFs localizados\n\n"
        "Se incluyen dos resoluciones de la Facultad de Trabajo Social: una conforma un comité de contingencia COVID-19 (2020), y otra acuerda continuidad educativa virtual/semi presencial en el semestre I-2022. Son documentos oficiales útiles como antecedentes de continuidad académica y sanitaria. Su alcance es facultario y sus fechas son históricas.\n\n"
        "**No equivalen** a un plan de contingencia institucional de TI, continuidad de Campus Virtual/Intranet, recuperación ante desastre tecnológico, política de ciberseguridad o procedimiento vigente para incidentes. La evaluación institucional PEI/POI del primer semestre de 2023, también incluida, informa avance ND para AEI 5.1 y 5.2 relativas a riesgos y contingencia de desastres; no evalúa seguridad digital.\n",
    )
    write(
        PACKAGE / "05_APLICACIONES_Y_SERVICIOS" / "INVENTARIO_Y_VERIFICACION.md",
        "# Aplicaciones y servicios públicos identificados\n\n"
        "Este inventario contiene únicamente portales cuyo nombre o URL aparece en el PDF base o en portales oficiales de la UNAP. No se realizaron escaneos, pruebas autenticadas ni acceso a datos personales.\n\n"
        "| Servicio | URL | Observación pública | Pendiente de confirmar |\n|---|---|---|---|\n"
        + "\n".join(f"| {name} | {url} | {observation} | {limitation} |" for name, url, observation, status, limitation in SERVICES)
        + "\n\n"
        "La comprobación fue pasiva y puntual el 9 de noviembre de 2026. La pantalla de acceso solo confirma una interfaz pública, no arquitectura, datos tratados, proveedor, controles o plan de continuidad. No se publican rutas internas, direcciones sensibles, credenciales ni supuestas cuentas de prueba.\n\n"
        "## Para completar el inventario institucional\n\n"
        "Solicitar por el canal oficial de acceso a información pública (https://facilita.gob.pe/t/3760) una relación vigente de servicios digitales, sus dueños funcionales, criticidad pública, responsable de continuidad, documentos aprobados de respaldo/restauración, RTO/RPO, pruebas de recuperación, contratos/proveedores que sean divulgables y resoluciones vigentes del Comité de Gobierno Digital. No solicitar ni incluir secretos técnicos, credenciales ni datos personales no necesarios.\n",
    )

    make_xlsx(PACKAGE / "06_FUENTES_Y_TRAZABILIDAD" / "INDICE_DOCUMENTAL_UNAP.xlsx", [("Documentos", doc_rows)])
    make_xlsx(PACKAGE / "04_MARCO_NORMATIVO" / "INDICE_MARCO_NORMATIVO.xlsx", [("Normativa", legal_rows)])
    service_rows = [["Servicio", "URL", "Función observada", "Comprobación", "Limitación"]]
    for name, url, observation, status, limitation in SERVICES:
        service_rows.append([name, url, observation, status, limitation])
    make_xlsx(PACKAGE / "05_APLICACIONES_Y_SERVICIOS" / "CATALOGO_SERVICIOS_PUBLICOS.xlsx", [("Servicios", service_rows)])
    trace = [
        ["Fuente / PDF", "Página(s) / ubicación", "Hallazgo relevante", "Cómo se usa en este paquete", "Límite"],
        ["PEI 2024-2030", "pp. impresas 15-16; PDF p. 21-22", "Incluye política de gobierno digital y gestión de riesgos; riesgos naturales/desastres.", "Contexto estratégico institucional.", "No es plan técnico TI."],
        ["POI 2025", "Portada y secciones operativas", "Programación anual vinculada al PEI.", "Contexto de actividades institucionales.", "Periodo 2025, no vigencia 2026."],
        ["Evaluación PEI/POI 2023 S1", "PDF p. 4, AEI 5.1/5.2", "Avance de estimación y contingencia de riesgos de desastre: ND.", "Dato histórico y directo sobre contingencia institucional.", "No mide ciberseguridad ni recuperación de aplicaciones."],
        ["R.R. 0538-2024-R-UNA", "PDF pp. 1-2; artículos primero y segundo", "Formaliza Comité de Gobierno Digital y funciones que incluyen seguridad digital y SGSI.", "Fuente más directa de gobernanza de seguridad digital.", "No acredita implementación/estado actual."],
        ["R.D. 128-2020-D-FTS-UNA-P", "PDF pp. 1-2", "Comité COVID-19 de Facultad de Trabajo Social.", "Antecedente específico de contingencia sanitaria.", "No es seguridad informática ni plan de toda la UNAP."],
        ["R.D. 054-2022-D-FTS-UNA-P", "PDF pp. 1-2; artículo primero", "Continuidad académica virtual de FTS en semestre I-2022.", "Antecedente específico de continuidad educativa.", "Histórico; no define continuidad de TI."],
        ["Estatuto UNAP 2023", "Portada y artículos institucionales", "Estructura normativa universitaria; aprobación por RAU 008-2023 y 021-2023.", "Contexto institucional.", "Reformas posteriores no comprobadas."],
        ["Memoria Institucional 2021", "Acto aprobatorio y memoria", "Antecedentes institucionales del año 2021.", "Fuente contextual histórica.", "No actual."],
        ["Aplicaciones", "Portales públicos enlazados en el catálogo", "Se identifican nombres de portales y acceso público.", "Inventario superficial de puntos de entrada.", "No se accedió a sistemas internos."],
    ]
    make_xlsx(PACKAGE / "06_FUENTES_Y_TRAZABILIDAD" / "MATRIZ_DE_HALLAZGOS.xlsx", [("Trazabilidad", trace)])

    links = [
        "# Fuentes oficiales UNAP y enlaces",
        "",
        "Consulta realizada el 9 de noviembre de 2026. Los documentos descargados proceden del sitio oficial `transparencia.unap.edu.pe`; las URL se preservan como referencia de origen.",
        "",
        "## Repositorios",
        "",
        "- Portal de Transparencia UNAP: https://transparencia.unap.edu.pe/web/",
        "- Documentos de gestión: https://transparencia.unap.edu.pe/web/documentos-de-gestion/",
        "- Reglamento y directivas: https://transparencia.unap.edu.pe/web/reglamentos-una-puno/",
        "- Portal Transparencia Estándar: https://transparencia.unap.edu.pe/web/portal-de-transparencia-estandar-una-puno/",
        "- Artículo 11 / transparencia universitaria: https://transparencia.unap.edu.pe/web/art-11-transparencia-de-universidades/",
        "- Solicitud de acceso a información: https://facilita.gob.pe/t/3760",
        "",
        "## PDFs institucionales incluidos",
        "",
    ]
    for doc in DOCS:
        links.append(f"- **{doc['title']}** — {doc['url']}")
    links.extend(["", "## Marco legal de contexto", ""])
    links.extend(f"- **{law[1]}** — {law[2]} ({law[3]})." for law in LAWS)
    write(PACKAGE / "06_FUENTES_Y_TRAZABILIDAD" / "FUENTES_OFICIALES.md", "\n".join(links))

    readme = [
        "# UNAP — expediente documental institucional, seguridad y contingencia",
        "",
        "**Fecha de consulta:** 9 de noviembre de 2026. **Fuentes:** Portal de Transparencia y documentos publicados por la Universidad Nacional del Altiplano de Puno (UNAP/UNA Puno), más textos legales oficiales de contexto.",
        "",
        "## Enfoque y alcance",
        "",
        "Este ZIP no puede contener «todos los datos» de una universidad: sus portales, actas, personal, presupuesto, investigación y servicios se actualizan constantemente y parte de la información tiene restricciones. El paquete recopila una selección concreta de documentos públicos oficiales especialmente útiles para comprender la institución, su gobierno digital, sus aplicaciones públicas y la evidencia disponible sobre contingencia/continuidad. La selección y sus límites están documentados; no se presentan como inventario exhaustivo.",
        "",
        "## Hallazgo principal sobre seguridad y contingencia",
        "",
        "La fuente institucional más directa encontrada es la R.R. N.° 0538-2024-R-UNA: constituye el Comité de Gobierno Digital e incluye funciones vinculadas con seguridad digital y el Sistema de Gestión de Seguridad de la Información (SGSI). No demuestra que un SGSI, un plan de recuperación de Campus Virtual/Intranet, un procedimiento contra ciberincidentes ni controles de respaldo estén operativos hoy.",
        "",
        "El PEI 2024-2030 establece contexto de gobierno digital y gestión de riesgos. La evaluación PEI/POI del primer semestre de 2023 registra como ND (no determinado) el avance de las acciones de estimación de riesgo de desastre y prevención/contingencia (AEI 5.1 y 5.2); esto se refiere a gestión de desastres, no a ciberseguridad. Las dos resoluciones COVID incluidas son de la Facultad de Trabajo Social, para periodos 2020 y 2022; no equivalen a planes institucionales de contingencia tecnológica.",
        "",
        "En la revisión de fuentes públicas no se localizó un plan institucional vigente de continuidad/recuperación de servicios TI ni un procedimiento público específico para las aplicaciones. «No localizado» no significa que no exista; para confirmarlo, el README señala el canal oficial de acceso a información pública.",
        "",
        "## Contenido de carpetas",
        "",
        "- `00_LEEME/`: este README en Markdown y PDF; resumen en PDF de los hallazgos de seguridad/contingencia.",
        "- `01_INSTITUCIONAL_Y_PLANIFICACION/PDF/`: PEI 2024-2030, POI 2025, Estatuto 2023, Memoria Institucional 2021 e Informe de Evaluación PEI/POI 2023 S1. En `FICHAS/` hay una nota individual por cada PDF.",
        "- `02_GOBIERNO_DIGITAL_Y_SEGURIDAD/PDF/`: R.R. 0538-2024-R-UNA y ficha. `HALLAZGOS_Y_BRECHAS.md` resume qué acredita y qué no.",
        "- `03_CONTINGENCIA_Y_CONTINUIDAD/PDF/`: dos resoluciones de la Facultad de Trabajo Social relativas a contingencia COVID y continuidad académica; `FICHAS/` tiene notas individuales y `LEEME_CONTINGENCIA.md` delimita su alcance.",
        "- `04_MARCO_NORMATIVO/`: textos oficiales del D. Leg. 1412, Ley 29733 y Ley 30220; índice, localizadores y fichas de normas reglamentarias/ministeriales no descargadas.",
        "- `05_APLICACIONES_Y_SERVICIOS/`: catálogo Excel de portales públicos y ficha Markdown con observaciones, límites y cómo solicitar documentación vigente.",
        "- `06_FUENTES_Y_TRAZABILIDAD/`: fuentes oficiales, índice de documentos y matriz de hallazgos por fuente/página.",
        "- `07_INVENTARIO/`: inventario completo de los archivos dentro del ZIP, tamaños y SHA-256 de PDFs.",
        "",
        "## Fuentes de los PDFs",
        "",
        "Cada PDF institucional se descargó del portal oficial de transparencia de la UNAP. Los detalles de URL de descarga, fecha/periodo, alcance y limitación figuran en `INDICE_DOCUMENTAL_UNAP.xlsx`, `FUENTES_OFICIALES.md` y fichas individuales. Los tres textos legales anexos son documentos de origen del repositorio del Congreso copiados del expediente CABACI anterior; no son versiones consolidadas.",
        "",
        "## Aplicaciones",
        "",
        "Se catalogan el portal institucional, Campus Virtual, Intranet y el portal de Transparencia. La observación fue pasiva: verificación de dirección/pantalla pública, sin entrar a cuentas, escanear redes ni probar vulnerabilidades. Una pantalla de acceso no revela qué datos se procesan, quién opera el sistema ni su arquitectura. El catálogo no es un inventario técnico completo.",
        "",
        "## Cómo ampliar o actualizar",
        "",
        "Consultar el Portal de Transparencia y la sección Documentos de Gestión. Para planes aprobados actuales de recuperación/continuidad, procedimiento de incidentes, copias de seguridad, responsables, proveedores y pruebas de restauración, usar el canal de acceso a información pública: https://facilita.gob.pe/t/3760. Solicitar solo información que pueda divulgarse; no pedir ni distribuir credenciales o secretos técnicos.",
        "",
        "## Calidad y limitaciones",
        "",
        "Las fechas y títulos se obtuvieron de portadas/texto de PDFs y metadatos del repositorio. La antigüedad de cada documento está explicitada. No se asumió vigencia actual a partir de una publicación histórica. No se descargaron actas indiscriminadamente, nóminas completas, información personal, ni repositorios enteros. No se encontró un POI 2026 al consultar el repositorio en esta revisión; no se afirma que no exista, solo que no fue localizado con la búsqueda realizada.",
    ]
    readme_text = "\n".join(readme)
    write(PACKAGE / "00_LEEME" / "README_GENERAL.md", readme_text)
    make_pdf(PACKAGE / "00_LEEME" / "README_GENERAL.pdf", readme)
    report_lines = [
        "HALLAZGOS UNAP: SEGURIDAD DIGITAL Y CONTINGENCIA",
        "Expediente de fuentes oficiales públicas | consulta 9 de noviembre de 2026",
        "",
        "ALCANCE",
        "Selección de documentos públicos de la Universidad Nacional del Altiplano. No es un inventario exhaustivo ni una auditoría de seguridad.",
        "",
        "EVIDENCIA MÁS DIRECTA",
        "Resolución Rectoral N.° 0538-2024-R-UNA, de 13 de marzo de 2024: constituye el Comité de Gobierno Digital; asigna liderazgo al ámbito de OTI y funciones de promover seguridad digital, gestionar/documentar el SGSI y vigilar la normativa correspondiente.",
        "",
        "INTERPRETACIÓN",
        "La resolución acredita una estructura y funciones de gobernanza en 2024. No acredita que el SGSI esté implementado, que exista plan de recuperación vigente ni que una aplicación concreta cuente con backups o pruebas de restauración.",
        "",
        "RIESGOS/CONTINGENCIA INSTITUCIONAL",
        "El PEI 2024-2030 incluye políticas de gobierno digital y gestión de riesgos. El Informe de Evaluación PEI/POI del primer semestre de 2023 registra ND (no determinado) para las AEI 5.1 y 5.2 de estimación y contingencia frente a riesgos de desastre. Este dato es histórico y no mide seguridad digital.",
        "",
        "CONTINUIDAD LOCALIZADA",
        "Las resoluciones 128-2020 y 054-2022 de la Facultad de Trabajo Social tratan contingencia COVID-19 y continuidad de actividades académicas virtuales. Son antecedentes históricos y de alcance facultario; no son planes de continuidad tecnológica de toda la Universidad.",
        "",
        "APLICACIONES PÚBLICAS IDENTIFICADAS",
        "Portal institucional (dominio citado; no resolvió durante esta consulta), Campus Virtual (redirige a acceso), Intranet (redirige a autenticación) y Transparencia. No se hicieron pruebas de intrusión, escaneos ni acceso autenticado.",
        "",
        "BRECHA DOCUMENTAL",
        "No se localizó en la revisión un plan institucional público vigente de continuidad/recuperación de aplicaciones TI, respuesta a ciberincidentes, backup/restore o inventario técnico. No localizado no significa que no exista. Solicitarlo por el canal oficial de transparencia.",
        "",
        "ARCHIVOS FUENTE",
        "Véanse los PDFs originales en 01_INSTITUCIONAL_Y_PLANIFICACION, 02_GOBIERNO_DIGITAL_Y_SEGURIDAD y 03_CONTINGENCIA_Y_CONTINUIDAD; sus datos bibliográficos están en el índice y las fichas del expediente.",
    ]
    make_pdf(PACKAGE / "00_LEEME" / "RESUMEN_SEGURIDAD_CONTINGENCIA_UNAP.pdf", report_lines)

    inventory = [[
        "Ruta", "Tipo", "Descripción", "Fuente", "Estado/alcance", "Tamaño bytes", "SHA-256 PDF"
    ]]
    inventory_path = PACKAGE / "07_INVENTARIO" / "INVENTARIO_ARCHIVOS_UNAP.xlsx"
    for p in sorted(PACKAGE.rglob("*")):
        if not p.is_file():
            continue
        if p == inventory_path:
            continue
        rel = p.relative_to(PACKAGE).as_posix()
        source_doc = next((d for d in DOCS if d["dest"] == rel), None)
        source_law = next((l for l in LAWS if l[0] in rel and rel.endswith(".pdf")), None)
        if source_doc:
            title, origin, status = source_doc["title"], source_doc["url"], source_doc["status"]
        elif source_law:
            title, origin, status = source_law[1], source_law[2], source_law[3]
        else:
            title, origin, status = p.name, "Generado para este expediente; fuentes detalladas en el archivo.", "Índice/guía documental"
        inventory.append([
            rel, p.suffix.upper().lstrip("."),
            title, origin, status, p.stat().st_size,
            digest(p) if p.suffix.lower() == ".pdf" else "",
        ])
    inventory.append([
        "07_INVENTARIO/INVENTARIO_ARCHIVOS_UNAP.xlsx",
        "XLSX",
        "Inventario de archivos del expediente.",
        "Generado para este expediente; ver README.",
        "Se autoexcluye de las huellas SHA-256 para evitar una referencia circular.",
        "",
        "",
    ])
    make_xlsx(PACKAGE / "07_INVENTARIO" / "INVENTARIO_ARCHIVOS_UNAP.xlsx", [("Inventario", inventory)])

    if ZIP_PATH.exists():
        ZIP_PATH.unlink()
    with zipfile.ZipFile(ZIP_PATH, "w", zipfile.ZIP_DEFLATED, compresslevel=8) as archive:
        for p in sorted(PACKAGE.rglob("*")):
            if p.is_file():
                archive.write(p, p.relative_to(PACKAGE).as_posix())
    with zipfile.ZipFile(ZIP_PATH, "r") as archive:
        bad = archive.testzip()
        if bad:
            raise RuntimeError(f"Corrupt ZIP member: {bad}")
    print(f"UNAP folder: {PACKAGE}")
    print(f"ZIP: {ZIP_PATH}")
    print(f"Files: {sum(p.is_file() for p in PACKAGE.rglob('*'))}")
    print(f"ZIP size: {ZIP_PATH.stat().st_size}")


if __name__ == "__main__":
    build()
