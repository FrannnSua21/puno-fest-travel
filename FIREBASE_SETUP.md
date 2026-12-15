# Configurar Firebase y Firestore para PUNO FEST

## Lo que ya está listo en el proyecto

- FlutterFire está configurado para las plataformas del proyecto y la app llama
  `Firebase.initializeApp` al arrancar.
- Ya están las dependencias `firebase_core`, `firebase_auth` y
  `cloud_firestore`.
- `firestore.rules` y `firestore.indexes.json` se desplegaron anteriormente;
  vuelve a desplegarlos tras revisar los cambios de seguridad locales.
- La app ya incluye inicio de sesión/registro y conexión con Firestore para
  eventos, negocios, favoritos y solicitudes de rol. Comprueba los flujos en un
  dispositivo conectado a Firebase antes de publicar la app.

El proyecto tiene cuatro tipos de cuenta: `tourist`, `organizer`, `business` y
`admin`. Una cuenta nueva no debe poder asignarse a sí misma un rol privilegiado.
Al listar eventos o negocios desde la app, filtra la consulta por
`status == 'published'`: las reglas de Firestore no eliminan de los resultados
los documentos a los que no se debe acceder; rechazan la consulta completa si
esta no respeta las condiciones de lectura.

## Firestore no usa tablas

Firestore es una base NoSQL. En vez de tablas, se crean **colecciones** con
**documentos** y, si conviene, **subcolecciones**. No hace falta crear las
colecciones vacías antes de programar: Firestore las muestra después de guardar
el primer documento. Las rutas que usará la app son:

```text
users/{uid}
users/{uid}/favorites/{eventId}
roleRequests/{uid}
events/{eventId}
events/{eventId}/activities/{activityId}
events/{eventId}/routePoints/{pointId}
businesses/{businessId}
places/{placeId}
```

`{uid}`, `{eventId}` y `{activityId}` son identificadores; no escribas las
llaves `{}` en la consola. Estas colecciones no se crean manualmente vacías:
Firestore las muestra al guardar el primer documento. Registro crea `users`,
las solicitudes crean `roleRequests`, guardar un favorito crea su documento en
`users/{uid}/favorites`, y el seed llena `events`, sus subcolecciones,
`businesses` y `places`. No se deben crear documentos falsos para usuarios o
favoritos.

## Paso 1: comprobar la consola de Firebase

1. Abre el proyecto Firebase que ya vinculaste a Flutter.
2. En **Authentication → Sign-in method**, habilita **Correo/contraseña**.
   Puedes añadir Google más adelante.
3. En **Firestore Database**, pulsa **Crear base de datos** si aún no existe.
   Elige **modo de producción**. Selecciona con cuidado la ubicación más cercana
   disponible a tus usuarios: la región de la base de datos no se cambia después
   de crearla.
4. No uses reglas abiertas para “probar” (`allow read, write: if true`).

## Paso 2: crear el primer administrador

El rol se autoriza en el documento `users`, no en un selector editable de la
app.

1. En **Authentication → Users**, crea una cuenta con un correo que controles y
   copia su **UID**.
2. En **Firestore → Datos → Iniciar colección**, crea `users`. Usa el UID como
   ID del documento.
3. Agrega estos campos. `createdAt` y `updatedAt` deben ser de tipo **timestamp**:

   ```text
   name       string     Administrador PUNO FEST
   email      string     el mismo correo de Authentication
   role       string     admin
   createdAt  timestamp  fecha/hora actual
   updatedAt  timestamp  fecha/hora actual
   ```

4. Este alta inicial se hace desde la consola, que requiere acceso al proyecto.
   No permitas que un usuario cree o cambie su rol desde la aplicación.

## Paso 3: estructura y documentos de ejemplo

Firestore permite crear estos documentos con **Iniciar colección → Agregar
documento**. Los nombres de campos son sensibles a mayúsculas/minúsculas.

### `users/{uid}`

Un perfil mínimo para el usuario autenticado:

```text
name       string     Nombre visible
email      string     correo@example.com
role       string     tourist
phone      string     (opcional)
photoUrl   string     (opcional; URL directa de la imagen)
createdAt  timestamp
updatedAt  timestamp
```

Las cuentas nuevas empiezan como `tourist`. Desde el perfil pueden solicitar el
rol de organizador o negocio; un administrador debe aprobar la solicitud. El
rol no es editable por el usuario desde la app.

### `roleRequests/{uid}`

Solicitud de acceso de una cuenta turista. El ID del documento es el UID:

```text
requestedRole  string     organizer o business
status         string     pending
createdAt      timestamp
organizationName string   (opcional: nombre de comparsa/negocio)
notes          string     (opcional)
```

La aprobación consiste en verificar la solicitud y cambiar `users/{uid}.role`
desde el panel administrativo protegido. Solo un administrador puede aprobar
o rechazar solicitudes; una solicitud rechazada se puede volver a enviar.

### `events/{eventId}`

Ejemplo de `events/candelaria`:

```text
name          string      Virgen de la Candelaria
description   string      Descripción del evento
category      string      Tradición
organizerId   string      UID de la cuenta organizadora
status        string      draft
startsAt      timestamp   inicio del evento
endsAt        timestamp   fin del evento
location      map
  name        string      Centro de Puno
  position    geopoint    latitud y longitud del evento
coverImageUrl string      (opcional: URL directa de portada)
businessIds   array       (opcional: IDs de negocios relacionados)
createdAt     timestamp
updatedAt     timestamp
```   

Estados: `draft` (borrador), `pending` (en revisión), `published` (visible al
público) y `rejected` (requiere cambios). El organizador crea borradores y envía
el evento a revisión; solo el administrador lo publica. No anuncies un evento
como real mientras sus datos estén sin verificar.

### `events/{eventId}/activities/{activityId}`

Una actividad dentro del evento:

```text
title        string      Pasacalle de conjuntos
startsAt     timestamp   fecha y hora de inicio
locationName string      Jr. Lima y Plaza de Armas
position     geopoint    latitud y longitud del punto
order        number      1
```

### `events/{eventId}/routePoints/{pointId}`

Un punto ordenado de la ruta de comparsas:

```text
name         string      Plaza de Armas
position     geopoint    latitud y longitud
order        number      1
instructions string      (opcional)
```

Guarda suficientes puntos para dibujar la ruta en el mapa. No guardes una ruta
como texto si luego necesitas dibujarla como línea.

### `businesses/{businessId}`

Ejemplo de ficha de hotel o restaurante:

```text
ownerId         string    UID del dueño/representante
type            string    hotel o restaurant
name            string    Nombre público
description     string    Descripción
address         string    Dirección
location        geopoint  latitud y longitud del negocio
phone           string    (opcional)
openingHours    string    (opcional; luego conviene estructurarlo por día)
priceDescription string   (opcional)
imageUrls       array     (opcional; URLs directas)
status          string    pending
createdAt       timestamp
updatedAt       timestamp
```

El negocio permanece en `pending` hasta que el administrador lo aprueba y pone
`status: published`. En el detalle del evento se muestran los negocios
publicados asociados por ID o ubicados a un máximo de 10 km de sus coordenadas.
El cálculo descarga los negocios publicados y es adecuado para un catálogo
pequeño; para un catálogo grande, conviene indexar por geohash. Verifica las
direcciones, teléfonos y precios antes de publicarlos.

### `users/{uid}/favorites/{eventId}`

El ID del documento es el ID del evento:

```text
eventId    string     ID del evento favorito
createdAt  timestamp
```

Las reglas permiten a cada persona leer y cambiar solamente sus favoritos. La
app deberá verificar que el evento exista y esté publicado antes de guardarlo.

Las búsquedas del panel organizador requieren el índice compuesto
`events(organizerId ASC, updatedAt DESC)`, incluido en
`firestore.indexes.json`.

### `places/{placeId}`

Fichas de atractivos turísticos administradas y verificadas por un admin:

```text
name        string
subtitle    string
description string
distance    string
rating      number      0 a 5
location    geopoint
imageUrl    string      opcional; URL directa
status      string      draft, published o rejected
createdAt   timestamp
updatedAt   timestamp
```

Solo documentos `published` son visibles al público. El seed crea lugares como
`draft`; desde el panel admin se revisan y publican cuando sus datos y
coordenadas estén confirmados.

Las cuentas nuevas se crean como `tourist`; no se siembran perfiles, favoritos,
solicitudes ni administradores de demostración. Cada una aparece al registrarse,
solicitar un rol o guardar su primer favorito. El primer admin se configura de
forma controlada desde Firebase Authentication y Firestore, como indica el paso
2.

## Paso 4: publicar reglas e índices

Los archivos `firestore.rules` y `firestore.indexes.json` del repositorio son
una base inicial. Las reglas hacen que los eventos y negocios publicados sean
de lectura pública, limitan borradores a sus responsables y reservan la
publicación para el administrador.

1. Instala Firebase CLI si no la tienes: `npm install -g firebase-tools`.
2. Inicia sesión en la cuenta que tiene acceso al proyecto:

   ```shell
   firebase login
   ```

3. Desde la raíz de este proyecto, revisa el contenido de `firestore.rules` y
   publica reglas e índices:

   ```shell
   firebase deploy --only firestore --project punofesttravel
   ```

4. Revisa el resultado en **Firestore → Rules** e **Indexes**. Si la consola
   muestra un índice pendiente, sigue el enlace que genera Firebase para crearlo.

No despliegues estas reglas a producción hasta revisar los accesos con las
cuentas de turista, organizador, negocio y administrador. Las reglas son el
control de seguridad del backend, no solo una validación de la interfaz.

## Seed local (opcional)

Hay un script inicial en `tools/seed/seed.js`. Usa Firebase Admin SDK y la clave
privada del service account, por eso esa clave se queda en
`tools/seed/serviceAccountKey.json`, ignorada por Git. El script:

- Solo acepta una clave del proyecto `punofesttravel`.
- No consulta Authentication ni crea, verifica o promueve cuentas.
- No escribe, modifica ni borra documentos en `users/`.
- Usa `organizerId: "seed"` y `ownerId: "seed"` como responsables de demostración.
- Usa IDs fijos e idempotentes, y se detiene si encuentra documentos previos
  que no haya creado este seed.
- Crea el evento en `draft` y los negocios en `pending`; no publica datos de
  ejemplo sin verificar. La ubicación y precios son referenciales.

El seed usa Firebase Admin SDK con una clave privada local y por ello **omite
las reglas de Firestore**. Ejecútalo únicamente con una clave propia y después
de inspeccionar el script. Desde la raíz del proyecto:

```powershell
npm --prefix tools/seed install
npm --prefix tools/seed run seed
```

Los IDs de las actividades son fijos (`misa-homenaje`,
`pasacalle-conjuntos`, `danza-musica`), por lo que repetir el seed no las duplica.
El script se detiene ante documentos que existan y no tengan su marca
`seedSource`; no modifica esos documentos. Después del seed, verifica los
documentos en Firebase Console. Los valores con `seed` son placeholders: antes de
habilitar edición, reemplázalos por UID reales de cuentas organizadoras y de
negocios aprobados.

Luego despliega reglas e índices solo después de revisarlos:

```powershell
firebase login
firebase deploy --only firestore --project punofesttravel
```

Al terminar, revoca la clave de service account que compartiste y genera una
nueva solo si necesitarás volver a ejecutar el seed. Borra
`tools/seed/serviceAccountKey.json` o muévela fuera del repositorio. El
`.gitignore` también excluye `tools/seed/node_modules/`. No compartas la clave
privada ni la guardes en el APK.

## Índice inicial

`firestore.indexes.json` incluye:

- Eventos consultados por `status == published` y ordenados por `startsAt`.
- Eventos del organizador ordenados por `updatedAt`.
- Negocios filtrados por estado y tipo.
- Los lugares turísticos se consultan por estado y se ordenan en la app.

Si una consulta posterior combina otros filtros y ordenamientos, Firestore
indicará qué índice compuesto falta y dará un enlace para generarlo.

## Imágenes de ImgBB

`https://franco-rl.imgbb.com/` es una página de galería, no el archivo de imagen.
Sube la foto y copia el enlace **directo** individual (normalmente termina en una
extensión de imagen). Guarda ese texto en `coverImageUrl` o `imageUrls`.

No pongas una clave secreta de ImgBB dentro de Flutter. Las URLs de imágenes
públicas no protegen el acceso al contenido; no subas fotos privadas ni datos
personales. Si necesitas cargas privadas o controladas, considera Firebase
Storage con reglas.

## Google Maps en Android

La app usa `google_maps_flutter`. Para que el mapa cargue, además de tener
conexión a Internet:

1. En Google Cloud habilita **Maps SDK for Android** en el proyecto vinculado a
   Firebase y configura facturación y cuotas.
2. Crea una API key restringida a la aplicación Android (`com.example.apk`) y a
   Maps SDK for Android. No reutilices una clave de servicio de Firebase.
3. En PowerShell define la variable solo en la sesión que compila/ejecuta:

   ```powershell
   $env:GOOGLE_MAPS_API_KEY = "TU_API_KEY_RESTRINGIDA"
   flutter run
   ```

   La configuración Gradle la inserta en el manifest del APK; la key no se
   guarda en Dart ni en Git. No la envíes por chat ni la incluyas en capturas.
4. Comprueba los logs de Google Cloud y limita cuotas; una key dentro de una app
   móvil puede extraerse, por eso es importante restringirla por aplicación y
   API.

El mapa centra el evento, muestra marcadores ordenados y une los `routePoints`
con una polilínea sobre el mapa real. La línea sigue exactamente los puntos
guardados: usa puntos suficientes para reproducir el trazado por calles. El
editor actual permite introducir los puntos con coordenadas; no importa KML ni
solicita rutas a Google Directions.

## Alcance de las colecciones

La app ya tiene Auth/perfil turista, favoritos, solicitudes de rol, eventos con
actividades y recorridos, negocios y lugares turísticos. La app y el seed crean
documentos en sus colecciones; no hace falta crear contenedores vacíos.
Reseñas, reservas, pagos, notificaciones y analítica no forman parte del flujo
actual y se deben añadir solo cuando se defina su comportamiento y reglas.
