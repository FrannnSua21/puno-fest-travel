import 'dart:async';

import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/festival.dart';
import '../models/local_business.dart';
import '../models/tourist_place.dart';
import '../services/auth_service.dart';
import '../services/puno_fest_service.dart';
import '../services/corridor.dart';
import '../services/firestore_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/lake_scene.dart';
import 'festival_detail_view.dart';
import 'festivals_view.dart';
import 'home_view.dart';
import 'community.dart';
import '../services/demo_catalog.dart';
import 'map_view.dart';
import 'management_view.dart';
import 'places_view.dart';
import 'profile_view.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.user,
    this.onLogin,
    required this.authService,
  });

  final AppUser user;
  final AuthService authService;
  final VoidCallback? onLogin;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _repository = FirestoreRepository();
  late final _events = _repository.watchPublishedEvents();
  late final _places = _repository.watchPublishedPlaces();
  late final _businesses = _repository.watchPublishedBusinesses();
  int _selectedIndex = 0;
  Festival? _activeFestival;
  DemoMember? _member;
  final _collections = {for (final m in members) m: m.saved.toSet()};
  Set<String> get _demoFavorites => _collections[_member] ?? const <String>{};
  void _community() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => Community(
          active: _member,
          open: (f) {
            Navigator.pop(ctx);
            _openFestival(f);
          },
          select: (m) => setState(() {
            _member = m;
            _selectedIndex = 4;
          }),
        ),
      ),
    );
  }

  void _toggleFavorite(String id, Set<String> favorites) {
    if (widget.onLogin != null && _member != null) {
      setState(() {
        final saved = _collections[_member]!;
        if (!saved.add(id)) saved.remove(id);
      });
      return;
    }
    if (widget.onLogin != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Inicia sesión desde Perfil para guardar favoritos.'),
        ),
      );
      return;
    }
    unawaited(
      _repository.toggleFavorite(id, save: !favorites.contains(id)).catchError((
        Object error,
      ) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_errorMessage(error))));
      }),
    );
  }

  void _openFestival(Festival festival) {
    setState(() => _activeFestival = festival);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StreamBuilder<Set<String>>(
          stream: widget.onLogin == null ? _repository.watchFavorites() : null,
          builder: (context, favoriteSnapshot) => FestivalDetailView(
            festival: festival,
            isFavorite: (favoriteSnapshot.data ?? _demoFavorites).contains(
              festival.id,
            ),
            onFavorite: () =>
                _toggleFavorite(festival.id, favoriteSnapshot.data ?? const {}),
            businessesFuture: DemoCatalog.events.contains(festival)
                ? Future.value(DemoCatalog.nearby(festival))
                : PunoFestService.festivals.contains(festival)
                ? Future.value(
                    <LocalBusiness>[
                          ...PunoFestService.businesses,
                          ...DemoCatalog.nearby(festival),
                        ]
                        .where(
                          (item) => item.relatedEventIds.contains(festival.id),
                        )
                        .toList(),
                  )
                : _repository.getBusinessesForEvent(festival),
            onShowRoute: () {
              setState(() => _selectedIndex = 2);
              Navigator.of(context).pop();
            },
          ),
        ),
      ),
    );
  }

  void _openManagement() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ManagementView(user: widget.user, repository: _repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Festival>>(
      stream: _events,
      builder: (context, eventSnapshot) {
        return StreamBuilder<List<LocalBusiness>>(
          stream: _businesses,
          builder: (context, businessSnapshot) {
            return StreamBuilder<List<TouristPlace>>(
              stream: _places,
              builder: (context, placesSnapshot) {
                return StreamBuilder<Set<String>>(
                  stream: widget.onLogin == null
                      ? _repository.watchFavorites()
                      : null,
                  builder: (context, favoriteSnapshot) {
                    final unavailable =
                        eventSnapshot.hasError ||
                        businessSnapshot.hasError ||
                        placesSnapshot.hasError;
                    final demo =
                        widget.onLogin != null &&
                        (eventSnapshot.hasError ||
                            eventSnapshot.hasData &&
                                eventSnapshot.data!.isEmpty);
                    final published = eventSnapshot.data ?? const <Festival>[];
                    final events = <Festival>[
                      ...published,
                      for (final guide in PunoFestService.festivals)
                        if (!published.any(
                          (e) =>
                              e.id == guide.id ||
                              e.name.trim().toLowerCase() ==
                                  guide.name.toLowerCase(),
                        ))
                          guide,
                      if (widget.onLogin != null) ...DemoCatalog.events,
                    ];
                    final businesses = <LocalBusiness>[
                      ...?businessSnapshot.data,
                      if (widget.onLogin != null) ...[
                        for (final b in [
                          ...PunoFestService.businesses,
                          ...DemoCatalog.directory,
                        ])
                          if (!(businessSnapshot.data ?? []).any(
                            (real) => real.id == b.id || real.name == b.name,
                          ))
                            b,
                      ],
                    ];
                    final places = <TouristPlace>[
                      ...?placesSnapshot.data,
                      if (widget.onLogin != null) ...[
                        for (final p in [
                          ...PunoFestService.places,
                          ...DemoCatalog.places,
                        ])
                          if (!(placesSnapshot.data ?? []).any(
                            (real) => real.id == p.id || real.name == p.name,
                          ))
                            p,
                      ],
                    ];
                    final favorites = favoriteSnapshot.data ?? _demoFavorites;
                    final active =
                        _activeFestival ??
                        (events.isEmpty ? _emptyFestival : events.first);

                    return Scaffold(
                      appBar: widget.onLogin != null
                          ? AppBar(
                              toolbarHeight: 30,
                              backgroundColor: punoMist,
                              centerTitle: true,
                              title: Text(
                                unavailable
                                    ? 'Catálogo no disponible · Datos de ejemplo'
                                    : 'Exploración · Agenda y perfiles de demostración',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: punoBlue,
                                ),
                              ),
                            )
                          : null,
                      body: IndexedStack(
                        index: _selectedIndex,
                        children: [
                          HomeView(
                            user: _member == null
                                ? widget.user
                                : AppUser(
                                    uid: '',
                                    name: _member!.name.split(' ').first,
                                    email: '',
                                    role: AppRole.tourist,
                                  ),
                            onCommunity: widget.onLogin != null
                                ? _community
                                : null,
                            events: events,
                            places: places,
                            favorites: favorites,
                            onFavorite: (id) => _toggleFavorite(id, favorites),
                            onOpenFestival: _openFestival,
                            onNavigate: (index) =>
                                setState(() => _selectedIndex = index),
                            error: demo
                                ? null
                                : eventSnapshot.hasError
                                ? _errorMessage(eventSnapshot.error!)
                                : placesSnapshot.hasError
                                ? _errorMessage(placesSnapshot.error!)
                                : null,
                          ),
                          FestivalsView(
                            events: events,
                            favorites: favorites,
                            onFavorite: (id) => _toggleFavorite(id, favorites),
                            onOpenFestival: _openFestival,
                            error: demo
                                ? null
                                : eventSnapshot.hasError
                                ? _errorMessage(eventSnapshot.error!)
                                : null,
                          ),
                          if (_selectedIndex == 2)
                            MapView(
                              festival: active,
                              events: events,
                              extras: [
                                for (final item in businesses)
                                  if (item.position != null &&
                                      !item.id.startsWith('osm-'))
                                    RoutePOI(
                                      item.name,
                                      item.type == BusinessType.restaurante
                                          ? POIKind.food
                                          : POIKind.hotel,
                                      item.position!,
                                      info: item.address,
                                    ),
                                for (final item in places)
                                  if (item.position != null &&
                                      !item.id.startsWith('osm-'))
                                    RoutePOI(
                                      item.name,
                                      POIKind.culture,
                                      item.position!,
                                      info: item.subtitle,
                                    ),
                              ],
                            )
                          else
                            const SizedBox.shrink(),
                          PlacesView(
                            businesses: businesses,
                            places: places,
                            error: demo
                                ? null
                                : businessSnapshot.hasError
                                ? _errorMessage(businessSnapshot.error!)
                                : placesSnapshot.hasError
                                ? _errorMessage(placesSnapshot.error!)
                                : null,
                          ),
                          if (widget.onLogin != null && _member != null)
                            ProfileView(
                              user: AppUser(
                                uid: '',
                                name: _member!.name,
                                role: AppRole.tourist,
                                email: '',
                              ),
                              demoLabel:
                                  '${_member!.interest} · Desde ${_member!.since}',
                              events: events,
                              favorites: favorites,
                              onFavorite: (id) =>
                                  _toggleFavorite(id, favorites),
                              onNavigate: (i) =>
                                  setState(() => _selectedIndex = i),
                              onOpenFestival: _openFestival,
                              onManage: _community,
                              onSignOut: () async {
                                setState(() => _member = null);
                              },
                            )
                          else if (widget.onLogin != null)
                            Center(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(22),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 440,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(22),
                                        child: const SizedBox(
                                          height: 152,
                                          width: double.infinity,
                                          child: LakeScene(),
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      CommunityPreview(show: _community),
                                      const SizedBox(height: 12),
                                      const Text('Tu perfil', style: editorial),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Guarda tus festividades favoritas y solicita acceso para organizar un evento.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(color: punoMuted),
                                      ),
                                      const SizedBox(height: 24),
                                      FilledButton.icon(
                                        onPressed: widget.onLogin,
                                        icon: const Icon(Icons.person_outline),
                                        label: const Text(
                                          'Iniciar sesión o crear cuenta',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          else
                            ProfileView(
                              user: widget.user,
                              events: events,
                              favorites: favorites,
                              onFavorite: (id) =>
                                  _toggleFavorite(id, favorites),
                              onNavigate: (index) =>
                                  setState(() => _selectedIndex = index),
                              onOpenFestival: _openFestival,
                              onManage: _openManagement,
                              onSignOut: widget.authService.signOut,
                            ),
                        ],
                      ),
                      bottomNavigationBar: NavigationBar(
                        selectedIndex: _selectedIndex,
                        onDestinationSelected: (index) =>
                            setState(() => _selectedIndex = index),
                        backgroundColor: Colors.white,
                        indicatorColor: punoBlue.withValues(alpha: .12),
                        destinations: const [
                          NavigationDestination(
                            icon: Icon(Icons.home_outlined),
                            selectedIcon: Icon(Icons.home_rounded),
                            label: 'Inicio',
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.celebration_outlined),
                            selectedIcon: Icon(Icons.celebration_rounded),
                            label: 'Fiestas',
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.map_outlined),
                            selectedIcon: Icon(Icons.map_rounded),
                            label: 'Mapa',
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.explore_outlined),
                            selectedIcon: Icon(Icons.explore_rounded),
                            label: 'Explorar',
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.person_outline_rounded),
                            selectedIcon: Icon(Icons.person_rounded),
                            label: 'Perfil',
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  String _errorMessage(Object error) {
    if (error.toString().contains('permission-denied')) {
      return 'No tienes permiso para consultar estos datos. Revisa las reglas de Firestore.';
    }
    return 'No se pudieron cargar los datos. Comprueba tu conexión e inténtalo de nuevo.';
  }
}

final _emptyFestival = Festival(
  id: '',
  name: 'Aún no hay eventos publicados',
  date: 'Vuelve pronto',
  location: 'Puno',
  category: 'Cultura',
  description: 'Los eventos aparecerán cuando un organizador los envíe y el administrador los publique.',
  icon: Icons.celebration_rounded,
  colors: const [Color(0xFF2C8FF5), Color(0xFF75C8FF)],
  activities: const [],
);
