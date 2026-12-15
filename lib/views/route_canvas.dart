import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../services/firestore_repository.dart';
import '../theme/app_colors.dart';
import '../services/corridor.dart';

import 'package:flutter/foundation.dart';

import 'map_frame_stub.dart' if (dart.library.js_interop) 'map_frame_web.dart';

LatLng _coord(GeoPoint p) => LatLng(p.latitude, p.longitude);

class RouteCanvas extends StatelessWidget {
  const RouteCanvas({
    super.key,
    required this.points,
    required this.center,
    this.controller,
    this.nearby = const [],
    this.onPlace,
    this.highlight,
    this.add,
    this.select,
    this.selected,
  });
  final MapController? controller;
  final List<Nearby> nearby;
  final ValueChanged<Nearby>? onPlace;
  final GeoPoint? highlight;
  final List<GeoPoint> points;
  final GeoPoint center;
  final ValueChanged<GeoPoint>? add;
  final ValueChanged<int>? select;
  final int? selected;
  @override
  Widget build(BuildContext context) {
    final path = points.map(_coord).toList();
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: path.isEmpty ? _coord(center) : path.first,
        initialZoom: 16,
        initialCameraFit: path.toSet().length > 1
            ? CameraFit.coordinates(
                coordinates: path,
                padding: const EdgeInsets.all(36),
                maxZoom: 18,
              )
            : null,
        onTap: (_, p) {
          if (p.latitude.abs() <= 90 && p.longitude.abs() <= 180) {
            add?.call(GeoPoint(p.latitude, p.longitude));
          }
        },
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.apk',
          maxNativeZoom: 19,
        ),
        if (path.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(
                points: path,
                strokeWidth: 6,
                color: const Color(0xFF2266BB),
                borderStrokeWidth: 2,
                borderColor: Colors.white,
              ),
            ],
          ),
        if (nearby.isNotEmpty)
          Builder(
            builder: (ctx) {
              final camera = MapCamera.of(ctx);
              final used = <Offset>[
                for (final p in [path.first, path.last])
                  camera.latLngToScreenOffset(p),
              ];
              final markers = <Marker>[];
              final line = path.map(camera.latLngToScreenOffset).toList();
              final links = <Polyline>[];

              final queues = [
                for (final k in POIKind.values)
                  nearby.where((p) => p.place.kind == k).toList(),
              ];
              for (int j = 0; j < nearby.length; j++) {
                for (final q in queues) {
                  if (j >= q.length) continue;
                  final item = q[j], poi = item.place;
                  final location = _coord(poi.point);
                  if (!camera.visibleBounds.contains(location)) continue;
                  final pos = camera.latLngToScreenOffset(location);
                  var closest = line.first;
                  for (int i = 1; i < line.length; i++) {
                    final a = line[i - 1], delta = line[i] - a, v = pos - a;
                    if (delta.distanceSquared == 0) continue;
                    final t =
                        ((v.dx * delta.dx + v.dy * delta.dy) /
                                delta.distanceSquared)
                            .clamp(0.0, 1.0);
                    final pt = a + delta * t;
                    if ((pos - pt).distanceSquared <
                        (pos - closest).distanceSquared) {
                      closest = pt;
                    }
                  }
                  final diff = pos - closest;
                  final pin = diff.distance >= 21
                      ? pos
                      : closest +
                            (diff.distance < 0.01
                                ? const Offset(21, 0)
                                : diff * (21 / diff.distance));
                  if (used.any((o) => (pin - o).distance < 35)) continue;
                  if (pin.dx < 14 ||
                      pin.dy < 14 ||
                      pin.dx > camera.nonRotatedSize.width - 14 ||
                      pin.dy > camera.nonRotatedSize.height - 18) {
                    continue;
                  }
                  used.add(pin);
                  final anchor = camera.screenOffsetToLatLng(pin);
                  if ((pin - pos).distance > 4) {
                    links.add(
                      Polyline(
                        points: [location, anchor],
                        color: poi.kind.color,
                        strokeWidth: 1.3,
                      ),
                    );
                  }
                  markers.add(
                    Marker(
                      point: anchor,
                      width: 28,
                      height: 28,
                      child: Tooltip(
                        message: '${poi.name} · ${item.meters.round()} m',
                        child: GestureDetector(
                          onTap: () => onPlace?.call(item),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: poi.kind.color,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: const [
                                BoxShadow(color: Colors.black26, blurRadius: 3),
                              ],
                            ),
                            child: Icon(
                              poi.kind.icon,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }
              }
              if (highlight != null) {
                markers.add(
                  Marker(
                    point: _coord(highlight!),
                    width: 42,
                    height: 42,
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 42,
                    ),
                  ),
                );
              }
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (links.isNotEmpty)
                    IgnorePointer(child: PolylineLayer(polylines: links)),
                  MarkerLayer(markers: markers),
                ],
              );
            },
          ),
        MarkerLayer(
          markers: [
            if (path.isEmpty && add == null)
              Marker(
                point: _coord(center),
                child: const Icon(Icons.location_on, color: punoBlue),
              ),
            for (int i = 0; i < path.length; i++)
              if (add != null || i == 0 || i == path.length - 1)
                Marker(
                  point: path[i],
                  width: 32,
                  height: 32,
                  child: GestureDetector(
                    onTap: select == null ? null : () => select!(i),
                    child: CircleAvatar(
                      backgroundColor: selected == i
                          ? Colors.deepOrange
                          : i == 0
                          ? Colors.teal
                          : punoNavy,
                      child: Text(
                        add == null ? (i == 0 ? 'A' : 'B') : '${i + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        ),
        const Align(
          alignment: Alignment.bottomRight,
          child: ColoredBox(
            color: Colors.white,
            child: Text(
              ' © OpenStreetMap contributors ',
              style: TextStyle(fontSize: 11),
            ),
          ),
        ),
      ],
    );
  }
}

Future<void> showGooglePlace(BuildContext context, String query) => !kIsWeb
    ? Future.value()
    : showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          insetPadding: const EdgeInsets.all(14),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              ListTile(
                title: const Text('Google Maps'),
                subtitle: Text(
                  query,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  tooltip: 'Cerrar',
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close),
                ),
              ),
              Expanded(child: mapFrame(query)),
            ],
          ),
        ),
      );

class TraceEditor extends StatefulWidget {
  const TraceEditor({super.key, required this.initial, required this.center});
  final List<EventRouteInput> initial;
  final GeoPoint center;
  @override
  State<TraceEditor> createState() => _TraceEditorState();
}

class _TraceEditorState extends State<TraceEditor> {
  late final points = [...widget.initial];
  int? moving;
  final history = <List<EventRouteInput>>[];
  void change(VoidCallback action) => setState(() {
    history.add([...points]);
    action();
    moving = null;
  });
  Future<void> label(int i) async {
    String name = points[i].name;
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Parada ${i + 1}'),
        content: TextFormField(
          autofocus: true,
          initialValue: name,
          decoration: const InputDecoration(labelText: 'Calle o referencia'),
          onChanged: (v) => name = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, name.trim()),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
    if (mounted && result != null && result.isNotEmpty) {
      change(
        () => points[i] = EventRouteInput(
          name: result,
          position: points[i].position,
          instructions: points[i].instructions,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('Trazar · ${points.length}'),
      actions: [
        IconButton(
          tooltip: 'Deshacer',
          onPressed: history.isEmpty
              ? null
              : () => setState(() {
                  points
                    ..clear()
                    ..addAll(history.removeLast());
                  moving = null;
                }),
          icon: const Icon(Icons.undo),
        ),
        TextButton(
          onPressed: points.length < 2
              ? null
              : () => Navigator.pop(context, points),
          child: const Text('Usar ruta'),
        ),
      ],
    ),
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              moving == null
                  ? 'Toca cada esquina en orden. Arrastra para desplazarte.'
                  : 'Toca la nueva posición del punto ${moving! + 1}.',
            ),
          ),
          Expanded(
            flex: 3,
            child: RouteCanvas(
              center: widget.center,
              points: points.map((e) => e.position).toList(),
              selected: moving,
              select: label,
              add: (p) {
                if (moving == null && points.length >= 400) return;
                change(() {
                  final i = moving;
                  if (i == null) {
                    points.add(
                      EventRouteInput(
                        name: 'Punto ${points.length + 1}',
                        position: p,
                      ),
                    );
                  } else {
                    points[i] = EventRouteInput(
                      name: points[i].name,
                      position: p,
                      instructions: points[i].instructions,
                    );
                  }
                });
              },
            ),
          ),
          Expanded(
            flex: 2,
            child: ReorderableListView.builder(
              buildDefaultDragHandles: false,
              itemCount: points.length,
              onReorderItem: (a, b) => change(() {
                final item = points.removeAt(a);
                points.insert(b, item);
              }),
              itemBuilder: (ctx, i) => ListTile(
                key: ObjectKey(points[i]),
                leading: ReorderableDragStartListener(
                  index: i,
                  child: const Icon(Icons.drag_handle),
                ),
                title: Text(
                  '${i + 1}. ${points[i].name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => label(i),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Mover punto',
                      icon: const Icon(Icons.open_with),
                      onPressed: () =>
                          setState(() => moving = moving == i ? null : i),
                    ),
                    IconButton(
                      tooltip: 'Quitar punto',
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () => change(() => points.removeAt(i)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
