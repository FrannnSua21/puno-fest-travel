import 'package:flutter/material.dart';

import '../models/festival.dart';
import '../models/local_business.dart';
import '../models/tourist_place.dart';

class PunoFestService {
  static const festivals = <Festival>[
    Festival(
      id: 'candelaria',
      name: 'Virgen de la Candelaria',
      date: '1–15 de febrero',
      location: 'Centro de Puno',
      category: 'Tradición',
      description: 'Una de las celebraciones culturales más grandes del Perú. La ciudad se llena de música, danzas y coloridas comparsas en honor a la Virgen de la Candelaria.',
      icon: Icons.local_fire_department_rounded,
      colors: [Color(0xFF2C8FF5), Color(0xFF75C8FF)],
      activities: [
        FestivalActivity(
          time: '09:00',
          title: 'Misa y homenaje a la Virgen',
          location: 'Santuario de la Candelaria',
        ),
        FestivalActivity(
          time: '11:00',
          title: 'Pasacalle de conjuntos',
          location: 'Jr. Lima y Plaza de Armas',
        ),
        FestivalActivity(
          time: '15:00',
          title: 'Danza y música en vivo',
          location: 'Parque Pino',
        ),
      ],
    ),
    Festival(
      id: 'san-juan',
      name: 'Fiesta de San Juan',
      date: '24 de junio',
      location: 'Región de Puno',
      category: 'Cultura',
      description: 'Una fecha especial para descubrir las tradiciones, la música y la gastronomía de las comunidades de la región.',
      icon: Icons.nightlight_round,
      colors: [Color(0xFF7058D8), Color(0xFFB79CFF)],
      activities: [
        FestivalActivity(
          time: '08:00',
          title: 'Encuentro de comunidades',
          location: 'Plaza principal',
        ),
        FestivalActivity(
          time: '12:00',
          title: 'Feria de gastronomía local',
          location: 'Parque de la ciudad',
        ),
        FestivalActivity(
          time: '17:00',
          title: 'Presentación de danzas',
          location: 'Explanada cultural',
        ),
      ],
    ),
    Festival(
      id: 'aniversario',
      name: 'Aniversario de Puno',
      date: '4 de noviembre',
      location: 'Ciudad de Puno',
      category: 'Celebración',
      description: 'Desfiles, expresiones artísticas y actividades para celebrar la historia y la identidad de la ciudad lacustre.',
      icon: Icons.celebration_rounded,
      colors: [Color(0xFFFF9B52), Color(0xFFFFCE72)],
      activities: [
        FestivalActivity(
          time: '09:00',
          title: 'Desfile cívico',
          location: 'Avenida La Torre',
        ),
        FestivalActivity(
          time: '13:00',
          title: 'Feria de sabores puneños',
          location: 'Parque Pino',
        ),
        FestivalActivity(
          time: '18:00',
          title: 'Concierto de aniversario',
          location: 'Plaza de Armas',
        ),
      ],
    ),
  ];

  static const places = <TouristPlace>[
    TouristPlace(
      id: 'uros',
      name: 'Islas de los Uros',
      subtitle: 'Lago Titicaca · Cultura viva',
      description: 'Conoce las islas flotantes de totora y las tradiciones de las familias que habitan el lago Titicaca.',
      distance: '6 km',
      rating: 4.9,
      icon: Icons.sailing_rounded,
      colors: [Color(0xFF25A9A1), Color(0xFF8AD9C6)],
    ),
    TouristPlace(
      id: 'sillustani',
      name: 'Chullpas de Sillustani',
      subtitle: 'Historia · Mirador',
      description: 'Un impresionante complejo arqueológico junto a la laguna Umayo, famoso por sus torres funerarias de piedra.',
      distance: '34 km',
      rating: 4.8,
      icon: Icons.account_balance_rounded,
      colors: [Color(0xFFAA7656), Color(0xFFE2B58B)],
    ),
    TouristPlace(
      id: 'plaza',
      name: 'Plaza de Armas',
      subtitle: 'Centro histórico · Ciudad',
      description: 'El corazón de Puno, rodeado por arquitectura histórica y a pocos pasos de los principales puntos culturales.',
      distance: '1 km',
      rating: 4.7,
      icon: Icons.location_city_rounded,
      colors: [Color(0xFF4386D8), Color(0xFF93C1F3)],
    ),
  ];

  static const businesses = <LocalBusiness>[
    LocalBusiness(
      id: 'tierra-viva',
      name: 'Tierra Viva Puno Plaza',
      neighborhood: 'Centro de Puno',
      category: 'Hotel · Desayuno incluido',
      price: 'Desde S/ 180',
      rating: 4.8,
      type: BusinessType.hospedaje,
      icon: Icons.hotel_rounded,
      colors: [Color(0xFF4475B7), Color(0xFF9DC8F0)],
      description: 'Alojamiento céntrico con desayuno incluido y atención para visitantes de Puno.',
      address: 'Centro de Puno',
      hours: 'Horario por confirmar',
      phone: 'No publicado',
      distanceFromEvent: 'Cercanía referencial',
      relatedEventIds: ['candelaria', 'aniversario'],
    ),
    LocalBusiness(
      id: 'casa-andina',
      name: 'Casa Andina Premium',
      neighborhood: 'A orillas del Titicaca',
      category: 'Hotel · Vista al lago',
      price: 'Desde S/ 260',
      rating: 4.9,
      type: BusinessType.hospedaje,
      icon: Icons.bed_rounded,
      colors: [Color(0xFF467F9B), Color(0xFF9AD6D1)],
      description: 'Hotel con vista al lago Titicaca y espacios para descansar durante tu visita.',
      address: 'Zona del lago Titicaca, Puno',
      hours: 'Horario por confirmar',
      phone: 'No publicado',
      distanceFromEvent: 'Cercanía referencial',
      relatedEventIds: ['candelaria', 'aniversario'],
    ),
    LocalBusiness(
      id: 'mojsa',
      name: 'Mojsa Restaurant',
      neighborhood: 'Plaza de Armas',
      category: 'Comida peruana · Trucha',
      price: 'S/ 35–70',
      rating: 4.7,
      type: BusinessType.restaurante,
      icon: Icons.restaurant_rounded,
      colors: [Color(0xFFD5794E), Color(0xFFFFC480)],
      description: 'Restaurante de cocina peruana con especialidades de trucha y productos de la región.',
      address: 'Centro histórico de Puno',
      hours: 'Horario por confirmar',
      phone: 'No publicado',
      distanceFromEvent: 'Cercanía referencial',
      relatedEventIds: ['candelaria', 'aniversario'],
    ),
    LocalBusiness(
      id: 'la-table',
      name: 'La Table del Inca',
      neighborhood: 'Centro de Puno',
      category: 'Cocina local · Vegetariano',
      price: 'S/ 30–65',
      rating: 4.6,
      type: BusinessType.restaurante,
      icon: Icons.dining_rounded,
      colors: [Color(0xFF8C6CBA), Color(0xFFCAB2EB)],
      description:
          'Cocina local con alternativas vegetarianas en un ambiente acogedor.',
      address: 'Centro de Puno',
      hours: 'Horario por confirmar',
      phone: 'No publicado',
      distanceFromEvent: 'Cercanía referencial',
      relatedEventIds: ['candelaria', 'aniversario'],
    ),
  ];
}
