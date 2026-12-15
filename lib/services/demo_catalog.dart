import 'package:flutter/material.dart';

import '../models/festival.dart';
import '../models/local_business.dart';
import '../models/tourist_place.dart';
import 'puno_data.dart';
import 'corridor.dart';

class DemoMember {
  const DemoMember(this.name, this.interest, this.since, this.saved, this.note);
  final String name, interest, since, note;
  final List<String> saved;
  String get initials => name.split(' ').map((s) => s[0]).join();
}

const members = [
  DemoMember(
    'Mariela Quispe',
    'Bailarina',
    '2022',
    ['candelaria', 'demo-bordados', 'demo-mascaras'],
    'En la última cuadra nos turnamos para sostener el estandarte. Mi abuela reconoció el bordado que hizo para mi primera entrada.',
  ),
  DemoMember(
    'Diego Flores',
    'Fotógrafo',
    '2023',
    ['parada-universitaria', 'demo-foto', 'aniversario'],
    'Seguí a la delegación desde la Floral. Mi foto favorita fue la de los músicos descansando junto al parque.',
  ),
  DemoMember(
    'Luz Mamani',
    'Artesana',
    '2021',
    ['demo-textil', 'demo-bordados', 'demo-feria'],
    'Llevamos lana teñida con tres tonos de azul. Los niños eligieron el más oscuro para tejer el lago.',
  ),
  DemoMember(
    'Andrés Choque',
    'Músico',
    '2024',
    ['demo-sikus', 'demo-bandas', 'candelaria'],
    'En el ensayo abierto repartimos las melodías entre dos filas. Al final hasta quienes miraban desde la plaza se sumaron al ritmo.',
  ),
  DemoMember(
    'Valeria Huanca',
    'Viajera',
    '2025',
    ['san-juan', 'demo-sabores', 'demo-foto'],
    'Empecé en la plaza con una bebida caliente y terminé el recorrido anotando recetas en el reverso del programa.',
  ),
  DemoMember(
    'Renato Cruz',
    'Guía cultural',
    '2022',
    ['demo-memoria', 'aniversario', 'demo-nocturna'],
    'Comparamos postales antiguas con las fachadas del centro. Dos vecinos nos ayudaron a reconocer una tienda que ya no existe.',
  ),
  DemoMember(
    'Inés Apaza',
    'Cocinera',
    '2023',
    ['demo-sabores', 'demo-feria', 'san-juan'],
    'La mesa de la quinua se llenó primero. Intercambiamos recetas de mazamorra mientras terminaban los talleres.',
  ),
  DemoMember(
    'Mateo Condori',
    'Estudiante',
    '2024',
    ['demo-cine', 'parada-universitaria', 'demo-nocturna'],
    'Proyectamos los cortos del taller y después caminamos hasta el centro con el equipo de sonido.',
  ),
];

class DemoCatalog {
  static const _stops = {
    0: 'Acceso a la UNA',
    7: 'Av. Floral',
    35: 'Floral y El Sol',
    45: 'Av. La Torre',
    48: 'Jr. Deza',
    51: 'Deza y Lima',
    53: 'Parque Pino',
    56: 'Paseo de Lima',
    60: 'Plaza Mayor',
    63: 'Jr. del Puerto',
    65: 'Parque Mariátegui',
    68: 'Av. El Sol',
  };
  static Festival _event(
    String key,
    String name,
    String date,
    String type,
    int host,
    List<int> stops,
    int hour,
    String description,
    List<String> program,
  ) {
    final first = stops.first, last = stops.last;
    final path = first < last
        ? unaPath.sublist(first, last + 1)
        : unaPath.sublist(last, first + 1).reversed.toList();
    return Festival(
      id: 'demo-$key',
      name: name,
      date: date,
      location: _stops[first]!,
      category: type,
      organizerId: 'demo-$host',
      description:
          'Programación de ejemplo · ${members[host].name}\n\n$description',
      colors: const [Color(0xff126565), Color(0xffCA9662)],
      icon: [
        Icons.celebration_rounded,
        Icons.school_rounded,
        Icons.local_fire_department_rounded,
        Icons.nightlight_round,
      ][host % 4],
      geometry: path,
      locationPosition: path.first,
      routeNote: 'Itinerario de demostración',
      routePoints: [
        for (final (i, n) in stops.indexed)
          FestivalRoutePoint(
            name: _stops[n]!,
            position: unaPath[n],
            order: i + 1,
          ),
      ],
      activities: [
        for (final (i, title) in program.indexed)
          FestivalActivity(
            title: title,
            location: _stops[stops[i]]!,
            time: '${(hour + i).toString().padLeft(2, '0')}:00',
            position: unaPath[stops[i]],
          ),
      ],
    );
  }

  static final events = [
    _event(
      'feria',
      'Feria de manos puneñas',
      '19 dic 2026',
      'Artesanía',
      2,
      [60, 63, 65],
      10,
      'Un paseo entre puestos de cerámica, tejido y tallado. Cada estación propone una pieza pequeña para hacer en familia.',
      ['Apertura de la feria', 'Modelado en arcilla', 'Ronda de artesanos'],
    ),
    _event(
      'nocturna',
      'Puno a la luz de los faroles',
      '27 dic 2026',
      'Paseos',
      5,
      [68, 63, 60],
      18,
      'Caminata al anochecer desde El Sol, con relatos de comerciantes y músicos del centro.',
      ['Encendido de faroles', 'Historias del puerto', 'Serenata en la plaza'],
    ),
    _event(
      'mascaras',
      'Taller de máscaras de la diablada',
      '10 ene 2027',
      'Artesanía',
      0,
      [53, 56, 60],
      9,
      'Bocetos, pintura y acabados de una máscara en tres estaciones. El cierre reúne las piezas de los participantes.',
      ['Dibujo de personajes', 'Pintura de detalles', 'Muestra de máscaras'],
    ),
    _event(
      'bandas',
      'Encuentro de bandas del altiplano',
      '24 ene 2027',
      'Música',
      3,
      [7, 35, 45],
      14,
      'Un ensayo abierto con secciones de metales y percusión antes de la temporada de fiestas.',
      ['Afinación colectiva', 'Marcha de metales', 'Concierto de cierre'],
    ),
    _event(
      'bordados',
      'Bordados de la Candelaria',
      '30 ene 2027',
      'Tradición',
      0,
      [48, 53, 60],
      11,
      'Una mirada al trabajo que hay detrás de los trajes, desde el patrón hasta la última aplicación de pedrería.',
      ['Presentación de diseños', 'Taller de pedrería', 'Pasarela de trajes'],
    ),
    _event(
      'foto',
      'Retratos del Titicaca',
      '13 mar 2027',
      'Paseos',
      1,
      [0, 35, 48],
      7,
      'Salida fotográfica de mañana. Se puede participar con una cámara o un teléfono.',
      ['Luz de la mañana', 'Retrato urbano', 'Selección de fotografías'],
    ),
    _event(
      'sabores',
      'Sabores de la quinua',
      '18 abr 2027',
      'Gastronomía',
      6,
      [65, 60, 53],
      10,
      'Tres paradas para conocer distintas preparaciones de la quinua, desde una bebida de desayuno hasta un postre.',
      ['Bebidas de granos', 'Cocina en vivo', 'Degustación de postres'],
    ),
    _event(
      'memoria',
      'Memoria de las calles de Puno',
      '16 may 2027',
      'Paseos',
      5,
      [45, 51, 60],
      9,
      'Un recorrido a pie con un álbum de fotografías antiguas y testimonios de vecinos.',
      ['Lectura de postales', 'Fachadas del centro', 'Álbum colectivo'],
    ),
    _event(
      'sikus',
      'Ronda de sikuris',
      '21 jun 2027',
      'Música',
      3,
      [60, 53, 48],
      15,
      'Aprende a reconocer las voces complementarias del siku y escucha cómo dialogan las dos filas de músicos.',
      ['Presentación de instrumentos', 'Ensayo por parejas', 'Ronda abierta'],
    ),
    _event(
      'textil',
      'Tejidos y tintes del lago',
      '17 jul 2027',
      'Artesanía',
      2,
      [51, 56, 63],
      10,
      'Las tejedoras muestran cómo se prepara la fibra, se tiñe la lana y se construye una faja.',
      ['Preparación de la fibra', 'Mesa de tintes', 'Telar de cintura'],
    ),
    _event(
      'cine',
      'Cine universitario al aire libre',
      '14 ago 2027',
      'Cultura',
      7,
      [45, 35, 0],
      17,
      'Una caminata hacia la universidad para compartir cortometrajes estudiantiles y conversar con sus autores.',
      ['Punto de encuentro', 'Exposición de afiches', 'Proyección y diálogo'],
    ),
    _event(
      'canto',
      'Voces de primavera',
      '23 sep 2027',
      'Música',
      4,
      [53, 60, 68],
      16,
      'Coros vecinales y conjuntos de cuerdas se alternan en una tarde de música junto al centro histórico.',
      ['Coro juvenil', 'Dúos de guitarra', 'Canto colectivo'],
    ),
  ];
  static final places = [
    for (final p in punoServices.where(
      (e) => e.kind == POIKind.culture && e.name != 'All ways travel',
    ))
      TouristPlace(
        id: 'osm-${p.name}',
        name: p.name,
        subtitle: 'Patrimonio y cultura',
        description: 'Consulta su ubicación en el mapa y combina la visita con un paseo por Puno.',
        distance:
            '${(distanceToRoute(p.point, [unaPath[60]]) / 1000).toStringAsFixed(1)} km',
        rating: 0,
        icon: p.name.contains('Mirador')
            ? Icons.landscape_outlined
            : Icons.museum_outlined,
        colors: const [Color(0xff86B7B0), Color(0xffFBF2E1)],
        position: p.point,
      ),
  ];
  static final directory =
      <LocalBusiness>[
        for (final k in [POIKind.hotel, POIKind.food])
          for (final p in punoServices.where(
            (p) =>
                p.kind == k &&
                p.name != 'Mojsa' &&
                p.name != 'La Table del Inca' &&
                p.name.length > 4,
          ))
            LocalBusiness(
              id: 'osm-${p.kind.name}-${p.point.latitude}-${p.point.longitude}',
              name: p.name,
              neighborhood: 'Puno',
              category: k == POIKind.hotel ? 'Hospedaje' : 'Restaurante',
              price: 'Consultar precio',
              rating: 0,
              type: k == POIKind.hotel
                  ? BusinessType.hospedaje
                  : BusinessType.restaurante,
              icon: k.icon,
              colors: [k.color, Colors.white],
              description: 'Ficha de OpenStreetMap. Confirma disponibilidad y precios con el establecimiento.',
              address: 'Puno, Perú',
              hours: 'Horario por confirmar',
              phone: 'No publicado',
              distanceFromEvent:
                  '${distanceToRoute(p.point, [unaPath[60]]).round()} m de Plaza Mayor',
              relatedEventIds: const [],
              position: p.point,
            ),
      ]..sort(
        (a, b) => distanceToRoute(a.position!, [
          unaPath[60],
        ]).compareTo(distanceToRoute(b.position!, [unaPath[60]])),
      );
  static List<LocalBusiness> nearby(Festival event) {
    final sorted = [...directory]
      ..sort(
        (a, b) => distanceToRoute(
          a.position!,
          event.path,
        ).compareTo(distanceToRoute(b.position!, event.path)),
      );
    return [
      for (final type in BusinessType.values)
        for (final b
            in sorted
                .where(
                  (b) =>
                      b.type == type &&
                      distanceToRoute(b.position!, event.path) <= 500,
                )
                .take(2))
          LocalBusiness(
            id: b.id,
            name: b.name,
            neighborhood: b.neighborhood,
            category: b.category,
            price: b.price,
            rating: b.rating,
            type: type,
            icon: b.icon,
            colors: b.colors,
            description: b.description,
            address: b.address,
            hours: b.hours,
            phone: b.phone,
            distanceFromEvent:
                '${distanceToRoute(b.position!, event.path).round()} m del recorrido',
            relatedEventIds: [event.id],
            position: b.position,
          ),
    ];
  }
}
