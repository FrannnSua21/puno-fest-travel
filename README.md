# PUNO FEST FORMACION DE EMPRESAS FINAL
# --
Prototipo Flutter de una guía cultural y turística para descubrir festividades,
recorridos de comparsas, atractivos y servicios de Puno.

## Ejecutar

```shell
flutter pub get
flutter run -d web-server --web-hostname localhost --web-port 53821
```

En http://localhost:53821 puedes explorar sin cuenta. En Mapa, pulsa una parada para verla en Google Maps dentro de la app web. El trazado manual usa OpenStreetMap. Marca cada giro, pulsa un punto para nombrarlo y arrastra su fila para reordenarlo.

## Registro y portadas

Crea una cuenta y solicita desde Perfil el rol de organizador para una persona, empresa, comparsa o comité. Tras la aprobación, entra en Mis eventos, crea el borrador y envíalo a revisión. El rol de negocio corresponde a hoteles y restaurantes.

Para subir portadas en desarrollo, inicia también el servicio local con Node 22 o superior y define IMGBB_KEY_FILE con la ruta de un archivo privado fuera del proyecto que contenga solo la clave. Ejecuta `node tools/cover-server.mjs`. Acepta imágenes de hasta 8 MB. El servicio comprueba el usuario de Firebase y su rol antes de enviarlas. Guarda el enlace de ImgBB en coverImageUrl. El álbum de organización manual es https://ibb.co/album/vVjzQ8. Los enlaces de imágenes son accesibles incluso antes de publicar el evento.

Para otros dispositivos configura COVER_ENDPOINT con --dart-define al compilar y aloja el servicio bajo HTTPS con el origen permitido correspondiente. No incluyas la clave de ImgBB en Flutter.

El mapa integrado es opcional en Android. Configura GOOGLE_MAPS_API_KEY en la sesión antes de compilar según [FIREBASE_SETUP.md](./FIREBASE_SETUP.md).

## Estructura

- `lib/models/`: festividades, actividades, negocios y roles.
- `lib/views/`: inicio, festividades, detalle, mapa, exploración y perfil.
- `lib/widgets/`: componentes reutilizables de la interfaz.
- `lib/services/`: autenticación y repositorio de Firebase/Firestore.
- `lib/main.dart`: tema y punto de entrada.

## Roles propuestos

1. **Turista:** consulta eventos publicados y negocios aprobados; puede guardar
   favoritos. La consulta pública no debería exigir crear una cuenta.
2. **Organizador:** crea eventos, actividades y puntos de recorrido; envía el
   evento a revisión y modifica únicamente los que administra. Por ejemplo, la
   cuenta organizadora de Candelaria.
3. **Negocio turístico:** administra la ficha de su propio hotel o restaurante
   y solicita aparecer en eventos cercanos.
4. **Administrador:** aprueba organizadores, negocios y eventos, y modera el
   contenido publicado.

## Backend y colecciones

La app conecta Firebase Authentication y Firestore con estos datos:

```text
users/{uid}                         perfil y rol
users/{uid}/favorites/{eventId}     favoritos personales
roleRequests/{uid}                  solicitudes de organizer/business
events/{eventId}                    eventos
events/{eventId}/activities/{id}    programación del evento
events/{eventId}/routePoints/{id}   coordenadas ordenadas del recorrido
businesses/{businessId}             hoteles y restaurantes
places/{placeId}                    atractivos turísticos
```

Firestore crea las colecciones al guardar su primer documento. Registro crea el
perfil turista; otras colecciones se llenan desde la app o mediante el seed.
No se deben insertar usuarios/favoritos falsos. El admin debe inicializarse de
forma controlada desde Firebase Console. Los pasos, las reglas y el esquema
están en [FIREBASE_SETUP.md](./FIREBASE_SETUP.md).

Los turistas solicitan un rol; un administrador lo aprueba. Organizadores
crean eventos, negocios registran sus fichas y administradores revisan contenido
antes de publicarlo. Los documentos demo del seed quedan en borrador o
pendientes, y deben verificarse antes de publicarse.

## Recorridos y servicios

La línea azul une los puntos en orden. A indica la salida y B la llegada. El botón de pantalla completa amplía el mapa. Filtra los servicios a 100, 300 o 500 metros. Las distancias se calculan hasta el segmento más próximo, en línea recta. En zonas densas acerca el mapa o usa el listado para consultar cada servicio.

Los datos de calles y servicios de Puno en `lib/services/puno_data.dart` provienen de [OpenStreetMap y sus colaboradores](https://www.openstreetmap.org/copyright) bajo ODbL 1.0. Son una instantánea local complementada con lugares y negocios publicados en Firestore. El área de servicios locales abarca de -15.855 a -15.820 y de -70.040 a -69.999. La disponibilidad y los horarios pueden cambiar.

La Parada Universitaria sigue el croquis facilitado de la UNA y la [descripción del IV Festival](https://revelacion.pe/2026/08/19/festival-de-folklore-de-la-una-puno-tendra-nueva-ruta-y-mayor-control-de-seguridad-para-evitar-incidentes/). Candelaria representa la [ruta de danzas originarias de 2026](https://radioondaazul.com/trece-jurados-evaluaran-el-concurso-de-danzas-originarias-en-honor-a-la-santisima-virgen-maria-de-la-candelaria/). Los trazos de San Juan y del aniversario son ilustrativos. Las guías locales se muestran cuando falta una publicación con el mismo nombre o ID. Los cambios de rutas y horarios deben verificarse con el organizador.

## Carga de datos demo

El script inicial de Firestore se ejecuta con `npm --prefix tools/seed run seed`.
Usa IDs fijos, no accede a Authentication ni escribe en `users/`; carga eventos,
actividades, puntos de ruta, negocios y lugares turísticos. Las fichas demo
llevan `organizerId`/`ownerId: "seed"` y no deben publicarse como datos reales.
Revisa [FIREBASE_SETUP.md](./FIREBASE_SETUP.md) antes de usarlo.
