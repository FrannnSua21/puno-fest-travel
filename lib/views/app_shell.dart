import 'dart:async';

import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/festival.dart';
import '../models/local_business.dart';
import '../models/tourist_place.dart';
import '../services/auth_service.dart';
import '../services/firestore_repository.dart';
import '../theme/app_colors.dart';
import 'festival_detail_view.dart';
import 'festivals_view.dart';
import 'home_view.dart';
import 'map_view.dart';
import 'management_view.dart';
import 'places_view.dart';
import 'profile_view.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.user, required this.authService});

  final AppUser user;
  final AuthService authService;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _repository = FirestoreRepository();
  int _selectedIndex = 0;
  Festival? _activeFestival;

  void _toggleFavorite(String id, Set<String> favorites) {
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
          stream: _repository.watchFavorites(),
          builder: (context, favoriteSnapshot) => FestivalDetailView(
            festival: festival,
            isFavorite: favoriteSnapshot.data?.contains(festival.id) ?? false,
            onFavorite: () =>
                _toggleFavorite(festival.id, favoriteSnapshot.data ?? const {}),
            businessesFuture: _repository.getBusinessesForEvent(festival),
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
      stream: _repository.watchPublishedEvents(),
      builder: (context, eventSnapshot) {
        return StreamBuilder<List<LocalBusiness>>(
          stream: _repository.watchPublishedBusinesses(),
          builder: (context, businessSnapshot) {
            return StreamBuilder<List<TouristPlace>>(
              stream: _repository.watchPublishedPlaces(),
              builder: (context, placesSnapshot) {
                return StreamBuilder<Set<String>>(
                  stream: _repository.watchFavorites(),
                  builder: (context, favoriteSnapshot) {
                    final events = eventSnapshot.data ?? const <Festival>[];
                    final businesses =
                        businessSnapshot.data ?? const <LocalBusiness>[];
                    final places =
                        placesSnapshot.data ?? const <TouristPlace>[];
                    final favorites = favoriteSnapshot.data ?? const <String>{};
                    final active =
                        _activeFestival ??
                        (events.isEmpty ? _emptyFestival : events.first);

                    return Scaffold(
                      body: IndexedStack(
                        index: _selectedIndex,
                        children: [
                          HomeView(
                            user: widget.user,
                            events: events,
                            places: places,
                            favorites: favorites,
                            onFavorite: (id) => _toggleFavorite(id, favorites),
                            onOpenFestival: _openFestival,
                            onNavigate: (index) =>
                                setState(() => _selectedIndex = index),
                            error: eventSnapshot.hasError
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
                            error: eventSnapshot.hasError
                                ? _errorMessage(eventSnapshot.error!)
                                : null,
                          ),
                          MapView(festival: active, events: events),
                          PlacesView(
                            businesses: businesses,
                            places: places,
                            error: businessSnapshot.hasError
                                ? _errorMessage(businessSnapshot.error!)
                                : placesSnapshot.hasError
                                ? _errorMessage(placesSnapshot.error!)
                                : null,
                          ),
                          ProfileView(
                            user: widget.user,
                            events: events,
                            favorites: favorites,
                            onFavorite: (id) => _toggleFavorite(id, favorites),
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
