import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum POIKind {
  hotel('Hoteles', Icons.hotel_rounded, Color(0xff7042B5)),
  food('Restaurantes', Icons.restaurant_rounded, Color(0xffC24B10)),
  coffee('Cafés', Icons.local_cafe_rounded, Color(0xff895331)),
  health('Salud', Icons.local_pharmacy_rounded, Color(0xff057D70)),
  culture('Cultura', Icons.museum_rounded, Color(0xffA31F65)),
  bank('Bancos', Icons.account_balance_rounded, Color(0xff34547B));

  const POIKind(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;
}

class RoutePOI {
  const RoutePOI(this.name, this.kind, this.point, {this.info = ''});
  final String name, info;
  final POIKind kind;
  final GeoPoint point;
}

typedef Nearby = ({RoutePOI place, double meters});

// Tangent plane in metres for local routes. Clamp projection to each segment.
double distanceToRoute(GeoPoint p, List<GeoPoint> path) {
  const y = 111195.0;
  final x = y * math.cos(p.latitude * math.pi / 180);
  var best = double.infinity;
  for (int i = 0; i < path.length; i++) {
    final a = path[i], b = path[i == 0 ? 0 : i - 1];
    final ax = (a.longitude - p.longitude) * x,
        ay = (a.latitude - p.latitude) * y;
    final dx = (b.longitude - a.longitude) * x,
        dy = (b.latitude - a.latitude) * y;
    final den = dx * dx + dy * dy;
    final t = den == 0 ? 0.0 : (-(ax * dx + ay * dy) / den).clamp(0.0, 1.0);
    final u = ax + t * dx, v = ay + t * dy;
    best = math.min(best, u * u + v * v);
  }
  return math.sqrt(best);
}
//geopoint
double pathLength(List<GeoPoint> path) {
  double total = 0;
  for (int i = 1; i < path.length; i++) {
    total += distanceToRoute(path[i], [path[i - 1]]);
  }
  return total;
}

List<Nearby> around(
  List<GeoPoint> points,
  Iterable<RoutePOI> catalog, {
  double radius = 500,
}) {
  final result = <Nearby>[];
  for (final p in catalog) {
    final dist = distanceToRoute(p.point, points);
    if (dist > radius) continue;
    if (result.any(
      (r) =>
          r.place.name.toLowerCase() == p.name.toLowerCase() &&
          distanceToRoute(p.point, [r.place.point]) < 45,
    )) {
      continue;
    }
    result.add((place: p, meters: dist));
  }
  return result..sort((a, b) => a.meters.compareTo(b.meters));
}
