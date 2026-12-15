import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/festival.dart';
import '../theme/app_colors.dart';

class MapView extends StatefulWidget {
  const MapView({
    super.key,
    required this.festival,
    required this.events,
    this.mapBuilder,
  });

  final Festival festival;
  final List<Festival> events;
  final Widget Function(Set<Marker> markers, Set<Polyline> polylines)?
  mapBuilder;

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  static const _puno = LatLng(-15.8402, -70.0281);

  GoogleMapController? _controller;
  late String _selectedEventId = widget.festival.id;

  Festival get _selectedFestival {
    for (final event in widget.events) {
      if (event.id == _selectedEventId) return event;
    }
    if (widget.events.isNotEmpty) return widget.events.first;
    return widget.festival;
  }

  List<LatLng> get _routeCoordinates {
    final event = _selectedFestival;
    final routePoints = event.routePoints
        .where((point) => point.position != null)
        .map((point) => _requiredLatLng(point.position!))
        .toList(growable: false);
    if (routePoints.isNotEmpty) return routePoints;
    return event.activities
        .where((activity) => activity.position != null)
        .map((activity) => _requiredLatLng(activity.position!))
        .toList(growable: false);
  }

  @override
  void didUpdateWidget(covariant MapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.events.any((event) => event.id == _selectedEventId) &&
        widget.events.isNotEmpty) {
      _selectedEventId = widget.events.first.id;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final event = _selectedFestival;
    final coordinates = _routeCoordinates;
    final cameraTarget = coordinates.isNotEmpty
        ? coordinates.first
        : _latLng(event.locationPosition) ?? _puno;
    final markers = _markersFor(event);
    final polylines = coordinates.length > 1
        ? {
            Polyline(
              polylineId: PolylineId('route-${event.id}'),
              points: coordinates,
              color: punoBlue,
              width: 5,
              geodesic: true,
            ),
          }
        : const <Polyline>{};
    final map =
        widget.mapBuilder?.call(markers, polylines) ??
        GoogleMap(
          key: ValueKey('google-map-${event.id}'),
          initialCameraPosition: CameraPosition(
            target: cameraTarget,
            zoom: coordinates.isEmpty ? 14 : 15,
          ),
          onMapCreated: (controller) {
            _controller = controller;
            _focusRoute();
          },
          markers: markers,
          polylines: polylines,
          myLocationButtonEnabled: false,
          mapToolbarEnabled: true,
          zoomControlsEnabled: true,
          compassEnabled: true,
        );
    final stops = event.routePoints.isNotEmpty
        ? event.routePoints
              .map(
                (point) => FestivalActivity(
                  time: '',
                  title: 'Punto del recorrido',
                  location: point.name,
                  position: point.position,
                ),
              )
              .toList(growable: false)
        : event.activities;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          const Text(
            'Mapa y recorridos',
            style: TextStyle(
              color: punoNavy,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Explora el recorrido sobre el mapa de calles de Google Maps.',
            style: TextStyle(color: Color(0xFF7F8DA1)),
          ),
          const SizedBox(height: 15),
          DropdownButtonFormField<String>(
            key: ValueKey(_selectedEventId),
            initialValue: event.id.isEmpty ? null : event.id,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.celebration_rounded),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
            hint: const Text('Selecciona un evento'),
            items: [
              for (final item in widget.events)
                DropdownMenuItem(value: item.id, child: Text(item.name)),
            ],
            onChanged: (id) {
              if (id == null) return;
              setState(() => _selectedEventId = id);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _focusRoute();
              });
            },
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 360,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: map,
            ),
          ),
          if (coordinates.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Este evento no tiene coordenadas de recorrido. El mapa muestra el centro de Puno.',
                style: TextStyle(color: Color(0xFF7F8DA1), fontSize: 11),
              ),
            ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Puntos del recorrido',
                  style: TextStyle(
                    color: punoNavy,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${stops.length} puntos',
                style: const TextStyle(
                  color: punoBlue,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (stops.isEmpty)
            const Text(
              'Este evento todavía no tiene puntos de recorrido registrados.',
              style: TextStyle(color: Color(0xFF7F8DA1), fontSize: 11),
            ),
          for (var index = 0; index < stops.length; index++)
            _RouteStop(
              number: index + 1,
              activity: stops[index],
              isLast: index == stops.length - 1,
            ),
        ],
      ),
    );
  }

  Set<Marker> _markersFor(Festival event) {
    final routePoints = event.routePoints
        .where((point) => point.position != null)
        .toList(growable: false);
    if (routePoints.isNotEmpty) {
      return {
        for (final point in routePoints)
          Marker(
            markerId: MarkerId('route-${point.order}-${point.name}'),
            position: _requiredLatLng(point.position!),
            infoWindow: InfoWindow(
              title: point.name,
              snippet: point.instructions.isEmpty ? null : point.instructions,
            ),
          ),
      };
    }
    final activities = event.activities
        .where((activity) => activity.position != null)
        .toList(growable: false);
    if (activities.isNotEmpty) {
      return {
        for (var index = 0; index < activities.length; index++)
          Marker(
            markerId: MarkerId('activity-$index-${activities[index].title}'),
            position: _requiredLatLng(activities[index].position!),
            infoWindow: InfoWindow(
              title: activities[index].title,
              snippet: activities[index].location,
            ),
          ),
      };
    }
    final position = _latLng(event.locationPosition);
    return position == null
        ? const {}
        : {
            Marker(
              markerId: MarkerId('event-${event.id}'),
              position: position,
              infoWindow: InfoWindow(title: event.name),
            ),
          };
  }

  Future<void> _focusRoute() async {
    final controller = _controller;
    if (controller == null) return;
    final points = _routeCoordinates;
    if (points.length < 2) {
      final target = points.isNotEmpty
          ? points.first
          : _latLng(_selectedFestival.locationPosition) ?? _puno;
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: target, zoom: points.isEmpty ? 14 : 16),
        ),
      );
      return;
    }

    final latitudes = points.map((point) => point.latitude);
    final longitudes = points.map((point) => point.longitude);
    var minLatitude = latitudes.reduce((a, b) => a < b ? a : b);
    var maxLatitude = latitudes.reduce((a, b) => a > b ? a : b);
    var minLongitude = longitudes.reduce((a, b) => a < b ? a : b);
    var maxLongitude = longitudes.reduce((a, b) => a > b ? a : b);
    if (minLatitude == maxLatitude) {
      minLatitude -= .0005;
      maxLatitude += .0005;
    }
    if (minLongitude == maxLongitude) {
      minLongitude -= .0005;
      maxLongitude += .0005;
    }
    final bounds = LatLngBounds(
      southwest: LatLng(minLatitude, minLongitude),
      northeast: LatLng(maxLatitude, maxLongitude),
    );
    if (bounds.southwest == bounds.northeast) {
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: points.first, zoom: 16),
        ),
      );
      return;
    }
    await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 56));
  }
}

LatLng? _latLng(GeoPoint? point) =>
    point == null ? null : LatLng(point.latitude, point.longitude);

LatLng _requiredLatLng(GeoPoint point) =>
    LatLng(point.latitude, point.longitude);

class _RouteStop extends StatelessWidget {
  const _RouteStop({
    required this.number,
    required this.activity,
    required this.isLast,
  });

  final int number;
  final FestivalActivity activity;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: punoBlue.withValues(alpha: .12),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$number',
                    style: const TextStyle(
                      color: punoBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: punoBlue.withValues(alpha: .18),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activity.title,
                          style: const TextStyle(
                            color: punoNavy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          activity.location,
                          style: const TextStyle(
                            color: Color(0xFF7F8DA1),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (activity.time.isNotEmpty)
                    Text(
                      activity.time,
                      style: const TextStyle(
                        color: punoBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
