import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'route_canvas.dart';
import 'route_explorer.dart';
import '../services/corridor.dart';
import '../services/firestore_repository.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/festival.dart';
import '../theme/app_colors.dart';

Uri festivalMapUrl(List<LatLng> points, LatLng target) {
  String pair(LatLng p) => '${p.latitude},${p.longitude}';
  return walkingMapUrl(points.map(pair).toList(), pair(target));
}

Uri walkingMapUrl(List<String> points, String fallback) {
  if (points.length < 2) {
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': points.isEmpty ? fallback : points.first,
    });
  }
  return Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    'origin': points.first,
    'destination': points.last,
    'travelmode': 'walking',
    if (points.length > 2)
      'waypoints': points.sublist(1, points.length - 1).join('|'),
  });
}

class MapView extends StatefulWidget {
  const MapView({
    super.key,
    required this.festival,
    required this.events,
    this.extras = const [],
    this.mapBuilder,
  });

  final List<RoutePOI> extras;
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
  bool _embedded = false;
  @override
  void initState() {
    super.initState();
    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        widget.mapBuilder == null) {
      _checkMaps();
    }
  }

  Future<void> _checkMaps() async {
    try {
      final ready = await const MethodChannel('punofest/maps')
          .invokeMethod<bool>('configured');
      if (mounted && ready == true) setState(() => _embedded = true);
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }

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
    return event.path.map(_requiredLatLng).toList();
  }

  @override
  void didUpdateWidget(covariant MapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.festival.id != oldWidget.festival.id) {
      _selectedEventId = widget.festival.id;
    }
    if (!widget.events.any((event) => event.id == _selectedEventId) &&
        widget.events.isNotEmpty) {
      _selectedEventId = widget.events.first.id;
    }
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
              color: const Color(0xFF2266BB),
              width: 5,
              geodesic: true,
            ),
          }
        : const <Polyline>{};
    final map =
        widget.mapBuilder?.call(markers, polylines) ??
        (!_embedded
            ? null
            : GoogleMap(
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
              ));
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

    final short =
        MediaQuery.sizeOf(context).height < 610 && widget.mapBuilder == null;
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.fromLTRB(14, short ? 3 : 16, 14, 24),
        children: [
          if (!short) ...[
            const Text(
              'Mapa y recorridos',
              style: TextStyle(
                color: punoNavy,
                fontFamily: 'Lora',
                letterSpacing: -.45,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'A · Partida      B · Llegada      Línea azul · Recorrido',
              style: TextStyle(color: Color(0xFF566D6C)),
            ),
            const SizedBox(height: 15),
          ],
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ValueKey(_selectedEventId),
                  isExpanded: true,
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
                      DropdownMenuItem(
                        value: item.id,
                        child: Text(item.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (id) {
                    if (id == null) return;
                    setState(() => _selectedEventId = id);
                  },
                ),
              ),
              if (event.id == 'parada-universitaria')
                TextButton.icon(
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Croquis'),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => Dialog.fullscreen(
                      child: Scaffold(
                        appBar: AppBar(title: const Text('Croquis de la UNA')),
                        body: Center(
                          child: InteractiveViewer(
                            maxScale: 6,
                            child: Image.asset(
                              'assets/parada-una.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: short ? 3 : 12),
          if (widget.mapBuilder == null &&
              (event.path.isNotEmpty || event.locationPosition != null))
            RouteExplorer(
              key: ValueKey(event.id),
              path: event.path.isNotEmpty
                  ? event.path
                  : [event.locationPosition!],
              extras: widget.extras,
              note: event.routeNote,
            ),
          if (map != null)
            SizedBox(
              height: 360,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: map,
              ),
            ),
          if (event.id.isNotEmpty) ...[
            if (kIsWeb)
              FilledButton.icon(
                onPressed: () => showGooglePlace(
                  context,
                  coordinates.isNotEmpty || event.locationPosition != null
                      ? '${cameraTarget.latitude},${cameraTarget.longitude}'
                      : '${event.location}, Puno, Perú',
                ),
                icon: const Icon(Icons.location_on_outlined),
                label: const Text('Ver ubicación en Google Maps'),
              ),
            if (coordinates.isEmpty)
              const Text(
                'Sin trazo geográfico. Consulta las paradas por nombre.',
              ),
            OutlinedButton.icon(
              onPressed: () async {
                final draft = await Navigator.push<List<EventRouteInput>>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TraceEditor(
                      initial: [
                        for (final stop in stops)
                          if (stop.position != null)
                            EventRouteInput(
                              name: stop.location,
                              position: stop.position!,
                            ),
                      ],
                      center: GeoPoint(
                        cameraTarget.latitude,
                        cameraTarget.longitude,
                      ),
                    ),
                  ),
                );
                if (draft != null && context.mounted) {
                  await showDialog<void>(
                    context: context,
                    builder: (ctx) => Dialog.fullscreen(
                      child: Scaffold(
                        appBar: AppBar(
                          title: const Text('Vista previa · Sin publicar'),
                        ),
                        body: RouteExplorer(
                          full: true,
                          extras: widget.extras,
                          path: draft.map((p) => p.position).toList(),
                        ),
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.gesture),
              label: const Text('Probar un trazo sin publicar'),
            ),
            if (kIsWeb && stops.isNotEmpty)
              Wrap(
                spacing: 6,
                children: [
                  for (int i = 0; i < stops.length; i++)
                    ActionChip(
                      label: Text('${i + 1} · ${stops[i].location}'),
                      onPressed: () => showGooglePlace(
                        context,
                        stops[i].position == null
                            ? '${stops[i].location}, Puno, Perú'
                            : '${stops[i].position!.latitude},${stops[i].position!.longitude}',
                      ),
                    ),
                ],
              ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Puntos del recorrido',
                  style: TextStyle(
                    color: punoNavy,
                    fontFamily: 'Lora',
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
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
              style: TextStyle(color: Color(0xFF566D6C), fontSize: 11),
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
                      fontWeight: FontWeight.w700,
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
                            color: Color(0xFF566D6C),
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
                        fontWeight: FontWeight.w700,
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
