# PUNO FEST

Prototipo Flutter de una guía cultural y turística para descubrir festividades,
recorridos de comparsas, atractivos y servicios de Puno.

## Ejecutar

```shell
flutter pub get
$env:GOOGLE_MAPS_API_KEY = "TU_API_KEY_RESTRINGIDA"
flutter run
```

La clave de Google Maps se configura solo en la sesión de PowerShell; consulta
[FIREBASE_SETUP.md](./FIREBASE_SETUP.md) para activar y restringir la API.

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

El mapa usa Google Maps para Android. La polilínea conecta los `routePoints` en
orden; se deben cargar suficientes coordenadas para representar fielmente el
recorrido por las calles. La app no consulta Google Directions ni importa KML.

## Imágenes

Las vistas aceptan `imageUrl`/`imageUrls` y muestran una ilustración si no hay
imagen. La dirección `https://franco-rl.imgbb.com/` es una galería, no el enlace
directo de una imagen; copia el URL individual de cada imagen y guárdalo en el
documento correspondiente de Firestore. Para empezar, ImgBB sirve para imágenes
públicas. No incluyas una clave de subida privada dentro de la app; si automatizas
subidas, usa una función de servidor o Firebase Storage con reglas por usuario.

## Carga de datos demo

El script inicial de Firestore se ejecuta con `npm --prefix tools/seed run seed`.
Usa IDs fijos, no accede a Authentication ni escribe en `users/`; carga eventos,
actividades, puntos de ruta, negocios y lugares turísticos. Las fichas demo
llevan `organizerId`/`ownerId: "seed"` y no deben publicarse como datos reales.
Revisa [FIREBASE_SETUP.md](./FIREBASE_SETUP.md) antes de usarlo.
