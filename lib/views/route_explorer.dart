import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../services/corridor.dart';
import '../services/puno_data.dart';
import '../theme/app_colors.dart';
import 'route_canvas.dart';

class RouteExplorer extends StatefulWidget {
  const RouteExplorer({
    super.key,
    required this.path,
    this.extras = const [],
    this.note = '',
    this.full = false,
  });
  final List<GeoPoint> path;
  final List<RoutePOI> extras;
  final String note;
  final bool full;
  @override
  State<RouteExplorer> createState() => _RouteExplorerState();
}

class _RouteExplorerState extends State<RouteExplorer> {
  final controller = MapController();
  POIKind? filter;
  int radius = 300;
  Nearby? focus;
  bool expanded = false;
  bool hide = false;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void locate(Nearby item) {
    setState(() {
      hide = false;
      focus = item;
    });
    final p = item.place.point;
    controller.move(LatLng(p.latitude, p.longitude), 17);
  }

  void fit() {
    setState(() => focus = null);
    final pts = widget.path
        .map((p) => LatLng(p.latitude, p.longitude))
        .toList();
    if (pts.toSet().length < 2) {
      controller.move(pts.first, 16);
      return;
    }
    controller.fitCamera(
      CameraFit.coordinates(
        coordinates: pts,
        padding: const EdgeInsets.all(38),
        maxZoom: 18,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = around(widget.path, [
      ...widget.extras,
      ...punoServices,
    ], radius: radius.toDouble());
    final visible = list
        .where((p) => filter == null || filter == p.place.kind)
        .toList();
    final map = ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RouteCanvas(
            points: widget.path,
            center: widget.path.first,
            controller: controller,
            nearby: hide ? const [] : visible,
            onPlace: locate,
            highlight: focus?.place.point,
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Colors.white,
              elevation: 3,
              borderRadius: BorderRadius.circular(14),
              child: Column(
                children: [
                  IconButton(
                    tooltip: 'Centrar recorrido',
                    icon: const Icon(Icons.center_focus_strong),
                    onPressed: fit,
                  ),
                  IconButton(
                    tooltip: hide ? 'Mostrar servicios' : 'Ocultar servicios',
                    icon: Icon(
                      hide
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () => setState(() {
                      focus = null;
                      hide = !hide;
                    }),
                  ),
                  if (!widget.full)
                    IconButton(
                      tooltip: 'Ampliar mapa',
                      icon: const Icon(Icons.fullscreen),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => Scaffold(
                            appBar: AppBar(
                              title: const Text('Recorrido y servicios'),
                            ),
                            body: SafeArea(
                              child: RouteExplorer(
                                path: widget.path,
                                extras: widget.extras,
                                full: true,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (focus != null)
            Positioned(
              left: 8,
              right: 8,
              bottom: 20,
              child: Material(
                color: Colors.white,
                elevation: 3,
                borderRadius: BorderRadius.circular(14),
                child: ListTile(
                  dense: true,
                  leading: Icon(
                    focus!.place.kind.icon,
                    color: focus!.place.kind.color,
                  ),
                  title: Text(
                    focus!.place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${focus!.meters.round()} m del recorrido · ${focus!.place.kind.label} ${focus!.place.info}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    tooltip: 'Cerrar ficha',
                    icon: const Icon(Icons.close),
                    onPressed: fit,
                  ),
                  onTap: () => showGooglePlace(
                    context,
                    '${focus!.place.point.latitude},${focus!.place.point.longitude}',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    final chips = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final kind in <POIKind?>[null, ...POIKind.values])
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                showCheckmark: false,
                avatar: kind == null
                    ? null
                    : Icon(kind.icon, color: kind.color, size: 17),
                label: Text(
                  '${kind?.label ?? 'Todo'} · ${kind == null ? list.length : list.where((p) => p.place.kind == kind).length}',
                ),
                selected: filter == kind,
                onSelected: (_) {
                  setState(() {
                    hide = false;
                    filter = kind;
                    expanded = false;
                  });
                  fit();
                },
              ),
            ),
        ],
      ),
    );
    final heading = Row(
      children: [
        Expanded(
          child: Text(
            'Cerca del recorrido · ${visible.length}',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: punoNavy,
            ),
          ),
        ),
        DropdownButton<int>(
          value: radius,
          items: [
            for (final r in [100, 300, 500])
              DropdownMenuItem(value: r, child: Text('$r m')),
          ],
          onChanged: (v) {
            setState(() {
              radius = v ?? 300;
              expanded = false;
            });
            fit();
          },
        ),
      ],
    );
    if (widget.full) {
      return Column(
        children: [
          Expanded(child: map),
          heading,
          chips,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${(pathLength(widget.path) / 1000).toStringAsFixed(2)} km · ${widget.note.isEmpty ? 'Recorrido registrado' : widget.note}',
          style: const TextStyle(color: punoNavy, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: (MediaQuery.sizeOf(context).height * .51).clamp(214.0, 460.0),
          child: map,
        ),
        heading,
        chips,
        const Text(
          'Distancia en línea recta al tramo más cercano. Toca un lugar para ubicarlo.',
          style: TextStyle(fontSize: 12),
        ),
        if (visible.isEmpty)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Sin servicios registrados en este radio. Prueba otro filtro.',
            ),
          ),
        for (final p in visible.take(expanded ? visible.length : 3))
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(p.place.kind.icon, color: p.place.kind.color),
            title: Text(p.place.name),
            subtitle: Text(p.place.kind.label),
            trailing: Text('${p.meters.round()} m'),
            onTap: () {
              locate(p);
              Scrollable.ensureVisible(
                context,
                alignment: 0,
                duration: const Duration(milliseconds: 250),
              );
            },
          ),
        if (visible.length > 3)
          TextButton(
            onPressed: () => setState(() => expanded = !expanded),
            child: Text(
              expanded ? 'Mostrar menos' : 'Ver los ${visible.length} lugares',
            ),
          ),
      ],
    );
  }
}
