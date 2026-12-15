'use strict';

const fs = require('node:fs');
const path = require('node:path');
const admin = require('firebase-admin');

const PROJECT_ID = 'punofesttravel';
const SEED_OWNER_ID = 'seed';
const KEY_PATH = path.join(__dirname, 'serviceAccountKey.json');
const SEED_SOURCE = 'puno-fest-initial-seed';
const APPROXIMATE_PUNO_LOCATION = new admin.firestore.GeoPoint(
  -15.8402,
  -70.0281,
);
const SERVER_TIMESTAMP = admin.firestore.FieldValue.serverTimestamp();

if (!fs.existsSync(KEY_PATH)) {
  throw new Error(
    `No se encontró ${KEY_PATH}. Descarga la clave privada de Firebase y guárdala en esa ruta; no la compartas ni la subas a Git.`,
  );
}

const serviceAccount = JSON.parse(fs.readFileSync(KEY_PATH, 'utf8'));
if (serviceAccount.project_id !== PROJECT_ID) {
  throw new Error(
    `La clave pertenece al proyecto "${serviceAccount.project_id}", no a "${PROJECT_ID}". No se realizaron cambios.`,
  );
}

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  projectId: PROJECT_ID,
});

const db = admin.firestore();
const { Timestamp } = admin.firestore;

const businesses = [
  {
    id: 'tierra-viva',
    type: 'hotel',
    name: 'Tierra Viva Puno Plaza',
    address: 'Centro de Puno',
    priceDescription: 'Desde S/ 180 (dato de prueba)',
    description: 'Dato de prueba; verificar con el negocio antes de publicar.',
  },
  {
    id: 'mojsa',
    type: 'restaurant',
    name: 'Mojsa Restaurant',
    address: 'Centro histórico de Puno',
    priceDescription: 'S/ 35–70 (dato de prueba)',
    description: 'Dato de prueba; verificar con el negocio antes de publicar.',
  },
];

const activities = [
  {
    id: 'misa-homenaje',
    title: 'Misa y homenaje a la Virgen',
    locationName: 'Santuario de la Candelaria',
    hour: 9,
  },
  {
    id: 'pasacalle-conjuntos',
    title: 'Pasacalle de conjuntos',
    locationName: 'Jr. Lima y Plaza de Armas',
    hour: 11,
  },
  {
    id: 'danza-musica',
    title: 'Danza y música en vivo',
    locationName: 'Parque Pino',
    hour: 15,
  },
];

const routePoints = [
  {
    id: 'plaza-de-armas',
    name: 'Plaza de Armas',
    latitude: -15.8408,
    longitude: -70.0278,
  },
  {
    id: 'jirón-lima',
    name: 'Jirón Lima',
    latitude: -15.8402,
    longitude: -70.0267,
  },
  {
    id: 'parque-pino',
    name: 'Parque Pino',
    latitude: -15.8368,
    longitude: -70.0278,
  },
];

const places = [
  {
    id: 'uros',
    name: 'Islas de los Uros',
    subtitle: 'Lago Titicaca · Cultura viva',
    description:
      'Atractivo turístico de Puno. Verificar información, accesos, tarifas y coordenadas antes de publicar.',
    distance: 'Por verificar',
    latitude: -15.815,
    longitude: -69.999,
  },
  {
    id: 'sillustani',
    name: 'Chullpas de Sillustani',
    subtitle: 'Historia · Mirador',
    description:
      'Atractivo arqueológico de la región. Verificar información, accesos, tarifas y coordenadas antes de publicar.',
    distance: 'Por verificar',
    latitude: -15.72,
    longitude: -70.15,
  },
  {
    id: 'plaza',
    name: 'Plaza de Armas',
    subtitle: 'Centro histórico · Ciudad',
    description:
      'Plaza principal de Puno. Verificar descripción y coordenadas antes de publicar.',
    distance: 'Centro de Puno',
    latitude: -15.8408,
    longitude: -70.0278,
  },
];

function isOwnedSeed(document) {
  return document.exists && document.data().seedSource === SEED_SOURCE;
}

async function main() {
  const eventRef = db.doc('events/candelaria');
  const businessRefs = businesses.map((business) =>
    db.doc(`businesses/${business.id}`),
  );
  const activityRefs = activities.map((activity) =>
    db.doc(`events/candelaria/activities/${activity.id}`),
  );
  const routePointRefs = routePoints.map((point) =>
    db.doc(`events/candelaria/routePoints/${point.id}`),
  );
  const placeRefs = places.map((place) => db.doc(`places/${place.id}`));
  const refs = [
    eventRef,
    ...businessRefs,
    ...activityRefs,
    ...routePointRefs,
    ...placeRefs,
  ];
  const snapshots = await db.getAll(...refs);

  const eventSnapshot = snapshots[0];
  const seedDocuments = snapshots.slice(1);
  const businessOffset = 0;
  const activityOffset = businessRefs.length;
  const routePointOffset = businessRefs.length + activityRefs.length;
  const placeOffset =
    businessRefs.length + activityRefs.length + routePointRefs.length;

  const protectedDocuments = [
    { path: eventRef.path, snapshot: eventSnapshot },
    ...businessRefs.map((ref, index) => ({
      path: ref.path,
      snapshot: seedDocuments[index],
    })),
    ...activityRefs.map((ref, index) => ({
      path: ref.path,
      snapshot: seedDocuments[activityOffset + index],
    })),
    ...routePointRefs.map((ref, index) => ({
      path: ref.path,
      snapshot: seedDocuments[routePointOffset + index],
    })),
    ...placeRefs.map((ref, index) => ({
      path: ref.path,
      snapshot: seedDocuments[placeOffset + index],
    })),
  ];

  const conflicts = protectedDocuments
    .filter(({ snapshot }) => snapshot.exists && !isOwnedSeed(snapshot))
    .map(({ path: documentPath }) => documentPath);

  if (conflicts.length > 0) {
    throw new Error(
      `No se modificaron datos porque ya existen documentos no creados por este seed: ${conflicts.join(', ')}. Inspecciónalos antes de continuar.`,
    );
  }

  const batch = db.batch();
  const now = SERVER_TIMESTAMP;

  businesses.forEach((business, index) => {
    const ref = businessRefs[index];
    batch.set(
      ref,
      {
        type: business.type,
        name: business.name,
        address: business.address,
        priceDescription: business.priceDescription,
        description: business.description,
        ownerId: SEED_OWNER_ID,
        location: APPROXIMATE_PUNO_LOCATION,
        status: 'pending',
        seedSource: SEED_SOURCE,
        createdAt: isOwnedSeed(seedDocuments[businessOffset + index])
          ? seedDocuments[businessOffset + index].data().createdAt || now
          : now,
        updatedAt: now,
      },
      { merge: true },
    );
  });

  batch.set(
    eventRef,
    {
      name: 'Virgen de la Candelaria',
      description:
        'Celebración cultural con música, danzas y comparsas. Datos iniciales de demostración.',
      category: 'Tradición',
      organizerId: SEED_OWNER_ID,
      status: 'draft',
      startsAt: Timestamp.fromDate(
        new Date('2027-02-01T09:00:00-05:00'),
      ),
      endsAt: Timestamp.fromDate(
        new Date('2027-02-15T22:00:00-05:00'),
      ),
      location: {
        name: 'Centro de Puno',
        position: APPROXIMATE_PUNO_LOCATION,
      },
      businessIds: businesses.map((business) => business.id),
      seedSource: SEED_SOURCE,
      createdAt: isOwnedSeed(eventSnapshot)
        ? eventSnapshot.data().createdAt || now
        : now,
      updatedAt: now,
    },
    { merge: true },
  );

  activities.forEach((activity, index) => {
    const ref = activityRefs[index];
    const snapshot = seedDocuments[activityOffset + index];
    batch.set(
      ref,
      {
        title: activity.title,
        locationName: activity.locationName,
        startsAt: Timestamp.fromDate(
          new Date(
            `2027-02-02T${String(activity.hour).padStart(2, '0')}:00:00-05:00`,
          ),
        ),
        position: APPROXIMATE_PUNO_LOCATION,
        order: index + 1,
        seedSource: SEED_SOURCE,
        createdAt: isOwnedSeed(snapshot) ? snapshot.data().createdAt || now : now,
        updatedAt: now,
      },
      { merge: true },
    );
  });

  routePoints.forEach((point, index) => {
    const ref = routePointRefs[index];
    const snapshot = seedDocuments[routePointOffset + index];
    batch.set(
      ref,
      {
        name: point.name,
        position: new admin.firestore.GeoPoint(point.latitude, point.longitude),
        instructions: '',
        order: index + 1,
        seedSource: SEED_SOURCE,
        createdAt: isOwnedSeed(snapshot) ? snapshot.data().createdAt || now : now,
        updatedAt: now,
      },
      { merge: true },
    );
  });

  places.forEach((place, index) => {
    const ref = placeRefs[index];
    const snapshot = seedDocuments[placeOffset + index];
    batch.set(
      ref,
      {
        name: place.name,
        subtitle: place.subtitle,
        description: place.description,
        distance: place.distance,
        location: new admin.firestore.GeoPoint(
          place.latitude,
          place.longitude,
        ),
        rating: 0,
        status: 'draft',
        seedSource: SEED_SOURCE,
        createdAt: isOwnedSeed(snapshot) ? snapshot.data().createdAt || now : now,
        updatedAt: now,
      },
      { merge: true },
    );
  });

  await batch.commit();

  console.log(`Seed completado en el proyecto ${PROJECT_ID}.`);
  console.log('No se consultó Authentication ni se modificó users/.');
  console.log('Evento creado como borrador; negocios quedan pendientes.');
  console.log('Los lugares turísticos quedan como borradores para verificación.');
  console.log(
    `Evento y negocios usan organizerId/ownerId="${SEED_OWNER_ID}" como propietario de demostración.`,
  );
  console.log(
    'Colecciones con datos seed: events (activities y routePoints), businesses y places.',
  );
  console.log(
    'Coordenadas, fechas, actividades y precios son de demostración; verifica antes de publicar.',
  );
}

main()
  .catch((error) => {
    console.error('Falló el seed:', error.message);
    process.exitCode = 1;
  })
  .finally(async () => {
    if (admin.apps.length > 0) {
      await admin.app().delete();
    }
  });
