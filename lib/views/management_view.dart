import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/firestore_repository.dart';
import '../theme/app_colors.dart';
import 'route_canvas.dart';
import 'map_view.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

bool validCover(String input) {
  final uri = Uri.tryParse(input.trim());
  return uri != null &&
      uri.scheme == 'https' &&
      uri.host == 'i.ibb.co' &&
      uri.userInfo.isEmpty &&
      !uri.hasPort &&
      uri.pathSegments.length >= 2 &&
      RegExp(
        r'\.(png|jpe?g|webp|gif|avif)$',
        caseSensitive: false,
      ).hasMatch(uri.path);
}

class ManagementView extends StatelessWidget {
  const ManagementView({
    super.key,
    required this.user,
    required this.repository,
  });

  final AppUser user;
  final FirestoreRepository repository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            if (user.role == AppRole.tourist)
              _RoleRequestPanel(user: user, repository: repository),
            if (user.role == AppRole.organizer || user.role == AppRole.admin)
              _EventManagementPanel(user: user, repository: repository),
            if (user.role == AppRole.business || user.role == AppRole.admin)
              _BusinessManagementPanel(user: user, repository: repository),
            if (user.role == AppRole.admin)
              _PlaceManagementPanel(user: user, repository: repository),
            if (user.role == AppRole.admin)
              _RoleReviewPanel(repository: repository),
          ],
        ),
      ),
    );
  }

  String get _title => switch (user.role) {
    AppRole.tourist => 'Solicitar acceso',
    AppRole.organizer => 'Mis eventos',
    AppRole.business => 'Mi negocio',
    AppRole.admin => 'Administración',
  };
}

class _RoleRequestPanel extends StatefulWidget {
  const _RoleRequestPanel({required this.user, required this.repository});

  final AppUser user;
  final FirestoreRepository repository;

  @override
  State<_RoleRequestPanel> createState() => _RoleRequestPanelState();
}

class _RoleRequestPanelState extends State<_RoleRequestPanel> {
  final _organization = TextEditingController();
  final _notes = TextEditingController();
  AppRole _role = AppRole.organizer;
  String _kind = 'Persona natural';
  late final _request = widget.repository.watchRoleRequest();
  bool _busy = false;

  @override
  void dispose() {
    _organization.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Panel(
    title: 'Solicitar rol de organizador o negocio',
    subtitle: 'Un administrador revisará tu solicitud. Hasta su aprobación, tu cuenta seguirá como turista.',
    child: StreamBuilder<Map<String, dynamic>?>(
      stream: _request,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _LoadError(message: _friendlyError(snapshot.error!));
        }
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const _Loading();
        }
        final request = snapshot.data;
        if (request?['status'] == 'pending') {
          return _RequestStatus(
            message:
                'Tu solicitud para ${AppRole.fromValue(request?['requestedRole']).label.toLowerCase()} está pendiente de revisión.',
          );
        }
        if (request?['status'] == 'approved') {
          return const _RequestStatus(message: 'Tu solicitud fue aprobada.');
        }
        return Column(
          children: [
            if (request?['status'] == 'rejected') ...[
              const _RequestStatus(
                message: 'Tu solicitud fue rechazada. Revisa tus datos y envíala otra vez.',
              ),
              const SizedBox(height: 10),
            ],
            DropdownButtonFormField<AppRole>(
              initialValue: _role,
              decoration: const InputDecoration(labelText: 'Tipo de solicitud'),
              items: const [
                DropdownMenuItem(
                  value: AppRole.organizer,
                  child: Text('Organizador de eventos'),
                ),
                DropdownMenuItem(
                  value: AppRole.business,
                  child: Text('Hotel o restaurante'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _role = value);
              },
            ),
            const SizedBox(height: 10),
            if (_role == AppRole.organizer)
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _kind,
                decoration: const InputDecoration(
                  labelText: 'Quién organiza el recorrido',
                ),
                items: [
                  for (final kind in [
                    'Persona natural',
                    'Empresa organizadora',
                    'Comité de festividad',
                    'Comparsa o asociación',
                  ])
                    DropdownMenuItem(value: kind, child: Text(kind)),
                ],
                onChanged: (s) {
                  if (s != null) setState(() => _kind = s);
                },
              ),
            TextField(
              controller: _organization,
              decoration: InputDecoration(
                labelText: _role == AppRole.business
                    ? 'Nombre comercial'
                    : _kind == 'Persona natural'
                    ? 'Nombre completo'
                    : 'Nombre de la organización',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notes,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Festividad o servicio y tu responsabilidad',
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: Text(_busy ? 'Enviando...' : 'Enviar solicitud'),
            ),
          ],
        );
      },
    ),
  );

  Future<void> _submit() async {
    if (_organization.text.trim().isEmpty) {
      _notify(context, 'Indica tu nombre o el de tu organización.');
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.repository.requestRole(
        role: _role,
        organizationName: _organization.text,
        notes: _role == AppRole.organizer
            ? '$_kind · Responsable: ${widget.user.name} · ${_notes.text.trim()}'
            : _notes.text,
      );
      if (!mounted) return;
      _notify(context, 'Solicitud enviada para revisión.');
    } catch (error) {
      if (mounted) _notify(context, _friendlyError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _EventManagementPanel extends StatelessWidget {
  const _EventManagementPanel({required this.user, required this.repository});

  final AppUser user;
  final FirestoreRepository repository;

  @override
  Widget build(BuildContext context) => _Panel(
    title: user.role == AppRole.admin ? 'Eventos' : 'Mis eventos',
    subtitle: user.role == AppRole.admin
        ? 'Revisa borradores y publica los eventos verificados.'
        : 'Crea el evento, agrega actividades y puntos de recorrido, y envíalo a revisión.',
    action: FilledButton.icon(
      onPressed: () async {
        final created = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (_) => _EventEditor(user: user, repository: repository),
          ),
        );
        if (created == true && context.mounted) {
          _notify(context, 'Borrador del evento creado.');
        }
      },
      icon: const Icon(Icons.add_rounded),
      label: const Text('Crear evento'),
    ),
    child: StreamBuilder(
      stream: repository.watchManageableEvents(user),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _LoadError(message: _friendlyError(snapshot.error!));
        }
        if (!snapshot.hasData) return const _Loading();
        final events = snapshot.data!;
        if (events.isEmpty) {
          return const _Empty(message: 'Todavía no hay eventos.');
        }
        return Column(
          children: [
            for (final event in events)
              _DocumentCard(
                title: event.name,
                subtitle: '${event.date} · ${event.location}',
                status: event.status,
                actions: [
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => Scaffold(
                          appBar: AppBar(title: Text(event.name)),
                          body: MapView(festival: event, events: [event]),
                        ),
                      ),
                    ),
                    child: const Text('Ver recorrido'),
                  ),
                  if (event.status == 'draft' || event.status == 'rejected')
                    TextButton(
                      onPressed: () async {
                        final route =
                            await Navigator.push<List<EventRouteInput>>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TraceEditor(
                                  initial: [
                                    for (final p in event.routePoints)
                                      if (p.position != null)
                                        EventRouteInput(
                                          name: p.name,
                                          position: p.position!,
                                          instructions: p.instructions,
                                        ),
                                  ],
                                  center:
                                      event.locationPosition ??
                                      const GeoPoint(-15.8402, -70.0281),
                                ),
                              ),
                            );
                        if (route != null && context.mounted) {
                          await _runAction(
                            context,
                            () => repository.replaceRoute(event.id, route),
                            'Recorrido actualizado en el borrador.',
                          );
                        }
                      },
                      child: const Text('Editar recorrido'),
                    ),
                  if (user.role == AppRole.organizer &&
                      (event.status == 'draft' || event.status == 'rejected'))
                    TextButton(
                      onPressed: () => _runAction(
                        context,
                        () => repository.updateEventStatus(event.id, 'pending'),
                        'Evento enviado a revisión.',
                      ),
                      child: const Text('Enviar a revisión'),
                    ),
                  if (user.role == AppRole.admin && event.status != 'published')
                    TextButton(
                      onPressed: () => _runAction(
                        context,
                        () =>
                            repository.updateEventStatus(event.id, 'published'),
                        'Evento publicado.',
                      ),
                      child: const Text('Publicar'),
                    ),
                  if (user.role == AppRole.admin && event.status != 'rejected')
                    TextButton(
                      onPressed: () => _runAction(
                        context,
                        () =>
                            repository.updateEventStatus(event.id, 'rejected'),
                        'Evento marcado para correcciones.',
                      ),
                      child: const Text('Rechazar'),
                    ),
                ],
              ),
          ],
        );
      },
    ),
  );
}

class _BusinessManagementPanel extends StatelessWidget {
  const _BusinessManagementPanel({
    required this.user,
    required this.repository,
  });

  final AppUser user;
  final FirestoreRepository repository;

  @override
  Widget build(BuildContext context) => _Panel(
    title: user.role == AppRole.admin ? 'Negocios' : 'Mis negocios',
    subtitle: user.role == AppRole.admin
        ? 'Aprueba solo fichas cuyos datos y ubicación hayan sido verificados.'
        : 'Las fichas nuevas quedan pendientes hasta que el administrador las apruebe.',
    action: FilledButton.icon(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => _BusinessEditor(user: user, repository: repository),
        ),
      ),
      icon: const Icon(Icons.add_business_rounded),
      label: const Text('Crear ficha'),
    ),
    child: StreamBuilder(
      stream: repository.watchBusinessApplications(user: user),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _LoadError(message: _friendlyError(snapshot.error!));
        }
        if (!snapshot.hasData) return const _Loading();
        final businesses = snapshot.data!;
        if (businesses.isEmpty) {
          return const _Empty(message: 'Todavía no hay fichas de negocio.');
        }
        return Column(
          children: [
            for (final business in businesses)
              _DocumentCard(
                title: business['name'] as String? ?? 'Negocio',
                subtitle:
                    '${business['type'] ?? 'Negocio'} · ${business['address'] ?? 'Sin dirección'}',
                status: business['status'] as String? ?? 'pending',
                actions: [
                  if (user.role == AppRole.admin &&
                      business['status'] != 'published')
                    TextButton(
                      onPressed: () => _runAction(
                        context,
                        () => repository.reviewBusiness(
                          business['id'] as String,
                          'published',
                        ),
                        'Negocio aprobado y publicado.',
                      ),
                      child: const Text('Aprobar'),
                    ),
                  if (user.role == AppRole.admin &&
                      business['status'] != 'rejected')
                    TextButton(
                      onPressed: () => _runAction(
                        context,
                        () => repository.reviewBusiness(
                          business['id'] as String,
                          'rejected',
                        ),
                        'Negocio rechazado.',
                      ),
                      child: const Text('Rechazar'),
                    ),
                ],
              ),
          ],
        );
      },
    ),
  );
}

class _RoleReviewPanel extends StatelessWidget {
  const _RoleReviewPanel({required this.repository});

  final FirestoreRepository repository;

  @override
  Widget build(BuildContext context) => _Panel(
    title: 'Solicitudes de rol',
    subtitle: 'Aprobar asigna el rol; no se debe confiar en el rol solicitado.',
    child: StreamBuilder<List<Map<String, dynamic>>>(
      stream: repository.watchRoleRequests(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _LoadError(message: _friendlyError(snapshot.error!));
        }
        if (!snapshot.hasData) return const _Loading();
        if (snapshot.data!.isEmpty) {
          return const _Empty(message: 'No hay solicitudes pendientes.');
        }
        return Column(
          children: [
            for (final request in snapshot.data!)
              _DocumentCard(
                title:
                    request['organizationName'] as String? ??
                    request['id'] as String,
                subtitle:
                    '${AppRole.fromValue(request['requestedRole']).label} · ${request['notes'] ?? ''}',
                status: request['status'] as String? ?? 'pending',
                actions: [
                  TextButton(
                    onPressed: () => _runAction(
                      context,
                      () => repository.reviewRoleRequest(
                        uid: request['id'] as String,
                        role: request['requestedRole'] as String,
                        approve: true,
                      ),
                      'Rol aprobado.',
                    ),
                    child: const Text('Aprobar'),
                  ),
                  TextButton(
                    onPressed: () => _runAction(
                      context,
                      () => repository.reviewRoleRequest(
                        uid: request['id'] as String,
                        role: request['requestedRole'] as String,
                        approve: false,
                      ),
                      'Solicitud rechazada.',
                    ),
                    child: const Text('Rechazar'),
                  ),
                ],
              ),
          ],
        );
      },
    ),
  );
}

class _PlaceManagementPanel extends StatelessWidget {
  const _PlaceManagementPanel({required this.user, required this.repository});

  final AppUser user;
  final FirestoreRepository repository;

  @override
  Widget build(BuildContext context) => _Panel(
    title: 'Lugares turísticos',
    subtitle: 'Crea fichas y publícalas después de verificar información y coordenadas.',
    action: FilledButton.icon(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              _TouristPlaceEditor(user: user, repository: repository),
        ),
      ),
      icon: const Icon(Icons.add_location_alt_rounded),
      label: const Text('Agregar lugar'),
    ),
    child: StreamBuilder<List<Map<String, dynamic>>>(
      stream: repository.watchManageablePlaces(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _LoadError(message: _friendlyError(snapshot.error!));
        }
        if (!snapshot.hasData) return const _Loading();
        if (snapshot.data!.isEmpty) {
          return const _Empty(message: 'No hay lugares turísticos.');
        }
        return Column(
          children: [
            for (final place in snapshot.data!)
              _DocumentCard(
                title: place['name'] as String? ?? 'Lugar turístico',
                subtitle: place['subtitle'] as String? ?? '',
                status: place['status'] as String? ?? 'draft',
                actions: [
                  if (place['status'] != 'published')
                    TextButton(
                      onPressed: () => _runAction(
                        context,
                        () => repository.reviewTouristPlace(
                          user: user,
                          placeId: place['id'] as String,
                          status: 'published',
                        ),
                        'Lugar publicado.',
                      ),
                      child: const Text('Publicar'),
                    ),
                  if (place['status'] != 'rejected')
                    TextButton(
                      onPressed: () => _runAction(
                        context,
                        () => repository.reviewTouristPlace(
                          user: user,
                          placeId: place['id'] as String,
                          status: 'rejected',
                        ),
                        'Lugar marcado para correcciones.',
                      ),
                      child: const Text('Rechazar'),
                    ),
                ],
              ),
          ],
        );
      },
    ),
  );
}

class _EventEditor extends StatefulWidget {
  const _EventEditor({required this.user, required this.repository});

  final AppUser user;
  final FirestoreRepository repository;

  @override
  State<_EventEditor> createState() => _EventEditorState();
}

class _EventEditorState extends State<_EventEditor> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _category = TextEditingController(text: 'Cultura');
  final _location = TextEditingController();
  final _latitude = TextEditingController(text: '-15.8402');
  final _longitude = TextEditingController(text: '-70.0281');
  final _image = TextEditingController();
  final _activities = <EventActivityInput>[];
  List<EventRouteInput> _points = [];
  Uint8List? _photo;
  Future<void> _choose() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null || !mounted) return;
      if (await file.length() > 8388608) {
        if (mounted) _notify(context, 'Máximo 8 MB.');
        return;
      }
      final bytes = await file.readAsBytes();
      if (mounted) {
        setState(() {
          _photo = bytes;
          _image.clear();
        });
      }
    } catch (_) {
      if (mounted) _notify(context, 'No se pudo leer la imagen.');
    }
  }

  Future<bool> _upload() async {
    if (_image.text.isNotEmpty) return true;
    try {
      final token = await FirebaseAuth.instance.currentUser?.getIdToken();
      if (token == null) throw StateError('session');
      const target = String.fromEnvironment(
        'COVER_ENDPOINT',
        defaultValue: 'http://127.0.0.1:53822/cover',
      );
      final response = await http
          .post(
            Uri.parse(target),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/octet-stream',
            },
            body: _photo!,
          )
          .timeout(const Duration(seconds: 65));
      if (response.statusCode != 201) {
        if (mounted) {
          _notify(context, switch (response.statusCode) {
            403 => 'Tu cuenta debe ser organizadora o administradora.',
            415 => 'Elige una imagen JPG, PNG o WebP.',
            429 => 'Espera un minuto antes de reintentar.',
            _ => 'ImgBB no respondió. Vuelve a intentarlo.',
          });
        }
        return false;
      }
      final url = jsonDecode(response.body)['url'] as String;
      if (!validCover(url)) throw const FormatException();
      if (!mounted) return false;
      _image.text = url;
      return true;
    } catch (_) {
      if (mounted) {
        _notify(
          context,
          'No se pudo subir la portada. Verifica el servidor de imágenes.',
        );
      }
      return false;
    }
  }

  DateTime? _startsAt;
  DateTime? _endsAt;
  bool _busy = false;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _description,
      _category,
      _location,
      _latitude,
      _longitude,
      _image,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Crear evento')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _text(_name, 'Nombre del evento'),
          _text(_description, 'Descripción', maxLines: 3),
          _text(_category, 'Categoría'),
          _text(_location, 'Lugar principal'),
          OutlinedButton.icon(
            icon: const Icon(Icons.gesture),
            label: Text(
              _points.isEmpty
                  ? 'Trazar recorrido en el mapa'
                  : 'Editar recorrido · ${_points.length} puntos',
            ),
            onPressed: () async {
              final result = await Navigator.push<List<EventRouteInput>>(
                context,
                MaterialPageRoute(
                  builder: (_) => TraceEditor(
                    initial: _points,
                    center: const GeoPoint(-15.8402, -70.0281),
                  ),
                ),
              );
              if (result != null && mounted) {
                setState(() {
                  _points = result;
                  _latitude.text = result.first.position.latitude.toString();
                  _longitude.text = result.first.position.longitude.toString();
                });
              }
            },
          ),
          if (_points.isNotEmpty) ...[
            SizedBox(
              height: 185,
              child: RouteCanvas(
                key: ObjectKey(_points),
                center: _points.first.position,
                points: _points.map((e) => e.position).toList(),
              ),
            ),
            Text('${_points.first.name} → ${_points.last.name}'),
          ] else
            ExpansionTile(
              title: const Text('Ubicación fija sin recorrido'),
              children: [
                _text(_latitude, 'Latitud'),
                _text(_longitude, 'Longitud'),
              ],
            ),
          FormField<bool>(
            validator: (_) => _photo == null ? 'Selecciona una portada.' : null,
            builder: (field) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  onPressed: _busy
                      ? null
                      : () async {
                          await _choose();
                          if (field.mounted) field.didChange(_photo != null);
                        },
                  label: Text(
                    _photo == null
                        ? 'Seleccionar foto de portada'
                        : 'Cambiar foto',
                  ),
                ),
                if (_photo != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.memory(
                      _photo!,
                      height: 175,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          const Text('Formato no compatible'),
                    ),
                  ),
                const Text(
                  'JPG, PNG o WebP · Máximo 8 MB. Al guardar, la imagen se subirá a ImgBB y será accesible con su enlace, incluso si el evento es un borrador.',
                ),
                if (field.hasError)
                  Text(
                    field.errorText!,
                    style: const TextStyle(color: Colors.red),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _dateButton('Inicio del evento', _startsAt, (value) {
            setState(() => _startsAt = value);
          }),
          _dateButton('Fin del evento', _endsAt, (value) {
            setState(() => _endsAt = value);
          }),
          const SizedBox(height: 16),
          const Text(
            'Programa de la festividad',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          for (final item in _activities)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(item.title),
              subtitle: Text(
                '${item.locationName} · ${item.startsAt.toString().substring(0, 16)}',
              ),
              trailing: IconButton(
                tooltip: 'Quitar actividad',
                onPressed: () => setState(() => _activities.remove(item)),
                icon: const Icon(Icons.close),
              ),
            ),
          OutlinedButton.icon(
            onPressed: _addActivity,
            icon: const Icon(Icons.event_available),
            label: const Text('Añadir actividad'),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: Text(_busy ? 'Guardando...' : 'Guardar borrador'),
          ),
        ],
      ),
    ),
  );

  Widget _text(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    bool required = true,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label),
      validator: (value) => required && (value == null || value.trim().isEmpty)
          ? 'Este campo es obligatorio.'
          : null,
    ),
  );

  Widget _dateButton(
    String label,
    DateTime? value,
    ValueChanged<DateTime> onSelected,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: OutlinedButton.icon(
      onPressed: () async {
        final now = DateTime.now();
        final date = await showDatePicker(
          context: context,
          initialDate: value ?? now,
          firstDate: DateTime(now.year - 1),
          lastDate: DateTime(now.year + 10),
        );
        if (date == null || !mounted) return;
        final time = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(value ?? now),
        );
        if (time == null || !mounted) return;
        onSelected(
          DateTime(date.year, date.month, date.day, time.hour, time.minute),
        );
      },
      icon: const Icon(Icons.calendar_month_rounded),
      label: Text(
        value == null
            ? label
            : '$label: ${value.day}/${value.month}/${value.year} ${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}',
      ),
    ),
  );

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_startsAt == null ||
        _endsAt == null ||
        !_startsAt!.isBefore(_endsAt!)) {
      _notify(context, 'Selecciona fechas válidas para el evento.');
      return;
    }
    final latitude = double.tryParse(_latitude.text.trim());
    final longitude = double.tryParse(_longitude.text.trim());
    if (!_validCoordinates(latitude, longitude)) {
      _notify(context, 'Las coordenadas no son válidas.');
      return;
    }
    try {
      final activities = [..._activities]
        ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
      if (activities.any(
        (a) => a.startsAt.isBefore(_startsAt!) || a.startsAt.isAfter(_endsAt!),
      )) {
        _notify(
          context,
          'Revisa las actividades fuera de las fechas de la festividad.',
        );
        return;
      }
      final points = _points;
      if (points.length + activities.length > 490) {
        _notify(context, 'Reduce el total de actividades y puntos a 490.');
        return;
      }
      setState(() => _busy = true);
      if (!await _upload() || !mounted) return;
      await widget.repository.createEvent(
        user: widget.user,
        name: _name.text,
        description: _description.text,
        category: _category.text,
        startsAt: _startsAt!,
        endsAt: _endsAt!,
        locationName: _location.text,
        position: GeoPoint(latitude!, longitude!),
        activities: activities,
        routePoints: points,
        coverImageUrl: _image.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) _notify(context, _friendlyError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addActivity() async {
    final start = _startsAt, end = _endsAt;
    if (start == null || end == null || !start.isBefore(end)) {
      _notify(context, 'Elige primero las fechas de la festividad.');
      return;
    }
    final lat = double.tryParse(_latitude.text),
        lng = double.tryParse(_longitude.text);
    if (!_validCoordinates(lat, lng) || _location.text.trim().isEmpty) {
      _notify(context, 'Completa el lugar principal.');
      return;
    }
    final locations = [
      EventRouteInput(
        name: _location.text.trim(),
        position: GeoPoint(lat!, lng!),
      ),
      ..._points,
    ];
    var title = '';
    var selected = 0;
    var date = start;
    final item = await showDialog<EventActivityInput>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => AlertDialog(
          title: const Text('Nueva actividad'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: 'Actividad'),
                  onChanged: (v) => update(() => title = v.trim()),
                ),
                DropdownButtonFormField<int>(
                  initialValue: 0,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Lugar o parada',
                  ),
                  items: [
                    for (int i = 0; i < locations.length; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text(
                          i == 0
                              ? locations[i].name
                              : '$i · ${locations[i].name}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => update(() => selected = v ?? 0),
                ),
                _dateButton('Fecha y hora', date, (value) {
                  if (ctx.mounted) update(() => date = value);
                }),
                if (date.isBefore(start) || date.isAfter(end))
                  const Text('Elige una hora dentro de la festividad.'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed:
                  title.isEmpty || date.isBefore(start) || date.isAfter(end)
                  ? null
                  : () => Navigator.pop(
                      ctx,
                      EventActivityInput(
                        title: title,
                        locationName: locations[selected].name,
                        position: locations[selected].position,
                        startsAt: date,
                      ),
                    ),
              child: const Text('Añadir'),
            ),
          ],
        ),
      ),
    );
    if (item != null && mounted) setState(() => _activities.add(item));
  }
}

class _TouristPlaceEditor extends StatefulWidget {
  const _TouristPlaceEditor({required this.user, required this.repository});

  final AppUser user;
  final FirestoreRepository repository;

  @override
  State<_TouristPlaceEditor> createState() => _TouristPlaceEditorState();
}

class _TouristPlaceEditorState extends State<_TouristPlaceEditor> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _subtitle = TextEditingController();
  final _description = TextEditingController();
  final _distance = TextEditingController();
  final _rating = TextEditingController(text: '0');
  final _latitude = TextEditingController(text: '-15.8402');
  final _longitude = TextEditingController(text: '-70.0281');
  final _image = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _subtitle,
      _description,
      _distance,
      _rating,
      _latitude,
      _longitude,
      _image,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Agregar lugar turístico')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _field(_name, 'Nombre'),
          _field(_subtitle, 'Categoría o subtítulo'),
          _field(_description, 'Descripción', maxLines: 3),
          _field(_distance, 'Distancia desde Puno (texto)'),
          _field(_rating, 'Calificación (0 a 5)'),
          Row(
            children: [
              Expanded(child: _field(_latitude, 'Latitud')),
              const SizedBox(width: 10),
              Expanded(child: _field(_longitude, 'Longitud')),
            ],
          ),
          _field(_image, 'URL directa de imagen (opcional)', required: false),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: Text(_busy ? 'Guardando...' : 'Guardar como borrador'),
          ),
        ],
      ),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    bool required = true,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label),
      validator: (value) => required && (value == null || value.trim().isEmpty)
          ? 'Este campo es obligatorio.'
          : null,
    ),
  );

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final latitude = double.tryParse(_latitude.text.trim());
    final longitude = double.tryParse(_longitude.text.trim());
    final rating = double.tryParse(_rating.text.trim());
    if (!_validCoordinates(latitude, longitude) ||
        rating == null ||
        rating < 0 ||
        rating > 5) {
      _notify(context, 'Revisa las coordenadas y la calificación (0 a 5).');
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.repository.createTouristPlace(
        user: widget.user,
        name: _name.text,
        subtitle: _subtitle.text,
        description: _description.text,
        distance: _distance.text,
        rating: rating,
        position: GeoPoint(latitude!, longitude!),
        imageUrl: _image.text,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) _notify(context, _friendlyError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _BusinessEditor extends StatefulWidget {
  const _BusinessEditor({required this.user, required this.repository});

  final AppUser user;
  final FirestoreRepository repository;

  @override
  State<_BusinessEditor> createState() => _BusinessEditorState();
}

class _BusinessEditorState extends State<_BusinessEditor> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _hours = TextEditingController();
  final _price = TextEditingController();
  final _latitude = TextEditingController(text: '-15.8402');
  final _longitude = TextEditingController(text: '-70.0281');
  final _images = TextEditingController();
  String _type = 'hotel';
  bool _busy = false;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _description,
      _address,
      _phone,
      _hours,
      _price,
      _latitude,
      _longitude,
      _images,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Nueva ficha de negocio')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: const InputDecoration(labelText: 'Tipo de negocio'),
            items: const [
              DropdownMenuItem(value: 'hotel', child: Text('Hotel')),
              DropdownMenuItem(value: 'restaurant', child: Text('Restaurante')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _type = value);
            },
          ),
          const SizedBox(height: 10),
          _field(_name, 'Nombre'),
          _field(_description, 'Descripción', maxLines: 3),
          _field(_address, 'Dirección'),
          _field(_phone, 'Teléfono', required: false),
          _field(_hours, 'Horario', required: false),
          _field(_price, 'Precios / rango', required: false),
          Row(
            children: [
              Expanded(child: _field(_latitude, 'Latitud')),
              const SizedBox(width: 10),
              Expanded(child: _field(_longitude, 'Longitud')),
            ],
          ),
          _field(
            _images,
            'URLs directas de imágenes, separadas por coma',
            required: false,
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: Text(_busy ? 'Guardando...' : 'Enviar para aprobación'),
          ),
        ],
      ),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    bool required = true,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label),
      validator: (value) => required && (value == null || value.trim().isEmpty)
          ? 'Este campo es obligatorio.'
          : null,
    ),
  );

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final latitude = double.tryParse(_latitude.text.trim());
    final longitude = double.tryParse(_longitude.text.trim());
    if (!_validCoordinates(latitude, longitude)) {
      _notify(context, 'Las coordenadas no son válidas.');
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.repository.createBusiness(
        user: widget.user,
        type: _type,
        name: _name.text,
        description: _description.text,
        address: _address.text,
        position: GeoPoint(latitude!, longitude!),
        phone: _phone.text,
        openingHours: _hours.text,
        priceDescription: _price.text,
        imageUrls: _images.text
            .split(',')
            .map((url) => url.trim())
            .where((url) => url.isNotEmpty)
            .toList(),
      );
      if (mounted) {
        _notify(context, 'Ficha enviada. El admin debe aprobarla.');
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) _notify(context, _friendlyError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.subtitle,
    required this.child,
    this.action,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: punoNavy,
            fontFamily: 'Lora',
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: Color(0xFF566D6C), fontSize: 12),
        ),
        if (action != null) ...[const SizedBox(height: 12), action!],
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.actions,
  });

  final String title;
  final String subtitle;
  final String status;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: punoBackground,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: punoNavy,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _StatusBadge(status: status),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: Color(0xFF566D6C), fontSize: 12),
        ),
        if (actions.isNotEmpty)
          Wrap(alignment: WrapAlignment.end, children: actions),
      ],
    ),
  );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'published' || 'approved' => const Color(0xFF17815D),
      'rejected' => const Color(0xFFB64040),
      'pending' => const Color(0xFFB57517),
      _ => const Color(0xFF56708E),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        switch (status) {
          'published' => 'Publicado',
          'approved' => 'Aprobado',
          'rejected' => 'Por corregir',
          'draft' => 'Borrador',
          'pending' => 'En revisión',
          _ => status,
        },
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _RequestStatus extends StatelessWidget {
  const _RequestStatus({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFE3F0EB),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      message,
      style: const TextStyle(color: punoNavy, fontWeight: FontWeight.w600),
    ),
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(18),
    child: Center(child: CircularProgressIndicator()),
  );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: Text(message, style: const TextStyle(color: Color(0xFF566D6C))),
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Text(
    message,
    style: const TextStyle(color: Colors.redAccent, fontSize: 12),
  );
}

bool _validCoordinates(double? latitude, double? longitude) =>
    latitude != null &&
    longitude != null &&
    latitude >= -90 &&
    latitude <= 90 &&
    longitude >= -180 &&
    longitude <= 180;

String _friendlyError(Object error) {
  if (error is FormatException) {
    return 'Revisa el formato de actividades y recorrido indicado en el formulario.';
  }
  if (error.toString().contains('permission-denied')) {
    return 'Permiso denegado. Verifica tu rol y las reglas de Firestore.';
  }
  return 'No se pudo completar la operación. Revisa la conexión y los permisos.';
}

Future<void> _runAction(
  BuildContext context,
  Future<void> Function() action,
  String success,
) async {
  try {
    await action();
    if (context.mounted) _notify(context, success);
  } catch (error) {
    if (context.mounted) _notify(context, _friendlyError(error));
  }
}

void _notify(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
