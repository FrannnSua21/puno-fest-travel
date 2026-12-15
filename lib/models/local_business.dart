import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum BusinessType { hospedaje, restaurante }

class LocalBusiness {
  const LocalBusiness({
    required this.id,
    required this.name,
    required this.neighborhood,
    required this.category,
    required this.price,
    required this.rating,
    required this.type,
    required this.icon,
    required this.colors,
    required this.description,
    required this.address,
    required this.hours,
    required this.phone,
    required this.distanceFromEvent,
    required this.relatedEventIds,
    this.imageUrl,
    this.position,
  });

  final String id;
  final String name;
  final String neighborhood;
  final String category;
  final String price;
  final double rating;
  final BusinessType type;
  final IconData icon;
  final List<Color> colors;
  final String description;
  final String address;
  final String hours;
  final String phone;
  final String distanceFromEvent;
  final List<String> relatedEventIds;
  final String? imageUrl;
  final GeoPoint? position;

  factory LocalBusiness.fromFirestore(
    String id,
    Map<String, dynamic> data, {
    String? distanceFromEvent,
  }) {
    final type = data['type'] == 'restaurant'
        ? BusinessType.restaurante
        : BusinessType.hospedaje;
    final images = data['imageUrls'] as List<dynamic>?;
    final neighborhood = data['address'] as String? ?? '';
    return LocalBusiness(
      id: id,
      position: data['location'] is GeoPoint
          ? data['location'] as GeoPoint
          : null,
      name: data['name'] as String? ?? 'Negocio',
      neighborhood: neighborhood,
      category:
          data['category'] as String? ??
          (type == BusinessType.hospedaje ? 'Hospedaje' : 'Restaurante'),
      price: data['priceDescription'] as String? ?? 'Consultar precio',
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      type: type,
      icon: type == BusinessType.hospedaje
          ? Icons.hotel_rounded
          : Icons.restaurant_rounded,
      colors: type == BusinessType.hospedaje
          ? const [Color(0xFF4475B7), Color(0xFF9DC8F0)]
          : const [Color(0xFFD5794E), Color(0xFFFFC480)],
      description: data['description'] as String? ?? '',
      address: data['address'] as String? ?? 'Dirección por confirmar',
      hours: data['openingHours'] as String? ?? 'Horario por confirmar',
      phone: data['phone'] as String? ?? 'No publicado',
      distanceFromEvent: distanceFromEvent ?? 'Ubicación registrada',
      relatedEventIds:
          (data['eventIds'] as List<dynamic>?)?.whereType<String>().toList() ??
          const [],
      imageUrl: images?.whereType<String>().firstOrNull,
    );
  }
}
