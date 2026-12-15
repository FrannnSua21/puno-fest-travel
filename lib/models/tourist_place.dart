import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class TouristPlace {
  const TouristPlace({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.description,
    required this.distance,
    required this.rating,
    required this.icon,
    required this.colors,
    this.imageUrl,
    this.position,
  });

  final String id;
  final String name;
  final String subtitle;
  final String description;
  final String distance;
  final double rating;
  final IconData icon;
  final List<Color> colors;
  final String? imageUrl;
  final GeoPoint? position;

  factory TouristPlace.fromFirestore(String id, Map<String, dynamic> data) {
    const palette = [Color(0xFF25A9A1), Color(0xFF8AD9C6)];
    return TouristPlace(
      id: id,
      name: data['name'] as String? ?? 'Lugar turístico',
      subtitle:
          data['subtitle'] as String? ??
          data['category'] as String? ??
          'Atractivo turístico',
      description: data['description'] as String? ?? '',
      distance: data['distance'] as String? ?? 'Consultar distancia',
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      icon: Icons.place_rounded,
      colors: palette,
      imageUrl: data['imageUrl'] as String?,
      position: data['location'] is GeoPoint
          ? data['location'] as GeoPoint
          : null,
    );
  }
}
