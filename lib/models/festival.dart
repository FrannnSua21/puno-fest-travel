import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class FestivalActivity {
  const FestivalActivity({
    required this.time,
    required this.title,
    required this.location,
    this.startsAt,
    this.position,
  });

  final String time;
  final String title;
  final String location;
  final DateTime? startsAt;
  final GeoPoint? position;

  factory FestivalActivity.fromMap(Map<String, dynamic> data) {
    final startsAt = data['startsAt'];
    return FestivalActivity(
      time: startsAt is Timestamp
          ? _formatTime(startsAt.toDate())
          : data['time'] as String? ?? '',
      title: data['title'] as String? ?? 'Actividad',
      location: data['locationName'] as String? ?? '',
      startsAt: startsAt is Timestamp ? startsAt.toDate() : null,
      position: data['position'] is GeoPoint
          ? data['position'] as GeoPoint
          : null,
    );
  }
}

class Festival {
  const Festival({
    required this.id,
    required this.name,
    required this.date,
    required this.location,
    required this.category,
    required this.description,
    required this.icon,
    required this.colors,
    required this.activities,
    this.imageUrl,
    this.status = 'published',
    this.organizerId = '',
    this.startsAt,
    this.endsAt,
    this.locationPosition,
    this.businessIds = const [],
    this.routePoints = const [],
    this.geometry = const [],
    this.routeNote = '',
  });

  final String id;
  final String name;
  final String date;
  final String location;
  final String category;
  final String description;
  final IconData icon;
  final List<Color> colors;
  final List<FestivalActivity> activities;
  final String? imageUrl;
  final String status;
  final String organizerId;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final GeoPoint? locationPosition;
  final List<String> businessIds;
  final List<FestivalRoutePoint> routePoints;
  final String routeNote;
  final List<GeoPoint> geometry;
  List<GeoPoint> get path {
    if (geometry.isNotEmpty) return geometry;
    final route = routePoints
        .map((p) => p.position)
        .whereType<GeoPoint>()
        .toList();
    if (route.isNotEmpty) return route;
    return activities.map((a) => a.position).whereType<GeoPoint>().toList();
  }

  factory Festival.fromFirestore(
    String id,
    Map<String, dynamic> data,
    List<Map<String, dynamic>> activityData,
    List<Map<String, dynamic>> routeData,
  ) {
    final location = data['location'];
    final start = data['startsAt'];
    final end = data['endsAt'];
    final position = location is Map<String, dynamic>
        ? location['position']
        : null;
    return Festival(
      id: id,
      name: data['name'] as String? ?? 'Evento',
      date: _formatEventDates(start, end),
      location: location is Map<String, dynamic>
          ? location['name'] as String? ?? 'Puno'
          : 'Puno',
      category: data['category'] as String? ?? 'Cultura',
      description: data['description'] as String? ?? '',
      icon: Icons.celebration_rounded,
      colors: _eventColors(id),
      activities: activityData.map(FestivalActivity.fromMap).toList(),
      imageUrl: data['coverImageUrl'] as String?,
      status: data['status'] as String? ?? 'draft',
      organizerId: data['organizerId'] as String? ?? '',
      startsAt: start is Timestamp ? start.toDate() : null,
      endsAt: end is Timestamp ? end.toDate() : null,
      locationPosition: position is GeoPoint ? position : null,
      businessIds:
          (data['businessIds'] as List<dynamic>?)
              ?.whereType<String>()
              .toList() ??
          const [],
      routePoints: routeData.map(FestivalRoutePoint.fromMap).toList(),
    );
  }
}

class FestivalRoutePoint {
  const FestivalRoutePoint({
    required this.name,
    required this.position,
    required this.order,
    this.instructions = '',
  });

  final String name;
  final GeoPoint? position;
  final int order;
  final String instructions;

  factory FestivalRoutePoint.fromMap(Map<String, dynamic> data) =>
      FestivalRoutePoint(
        name: data['name'] as String? ?? 'Punto del recorrido',
        position: data['position'] is GeoPoint
            ? data['position'] as GeoPoint
            : null,
        order: data['order'] as int? ?? 0,
        instructions: data['instructions'] as String? ?? '',
      );
}

String _formatEventDates(Object? start, Object? end) {
  final startDate = start is Timestamp ? start.toDate() : null;
  final endDate = end is Timestamp ? end.toDate() : null;
  if (startDate == null) return 'Fecha por confirmar';
  final startText =
      '${startDate.day.toString().padLeft(2, '0')}/${startDate.month.toString().padLeft(2, '0')}/${startDate.year}';
  if (endDate == null ||
      startDate.day == endDate.day && startDate.month == endDate.month) {
    return startText;
  }
  final endText =
      '${endDate.day.toString().padLeft(2, '0')}/${endDate.month.toString().padLeft(2, '0')}/${endDate.year}';
  return '$startText – $endText';
}

String _formatTime(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

List<Color> _eventColors(String id) {
  const palettes = [
    [Color(0xFF2C8FF5), Color(0xFF75C8FF)],
    [Color(0xFF7058D8), Color(0xFFB79CFF)],
    [Color(0xFFFF9B52), Color(0xFFFFCE72)],
  ];
  return palettes[id.hashCode.abs() % palettes.length];
}
