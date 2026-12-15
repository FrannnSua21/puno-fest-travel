import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:apk/main.dart';
import 'package:apk/models/app_user.dart';
import 'package:apk/models/festival.dart';
import 'package:apk/services/puno_fest_service.dart';
import 'package:apk/views/festival_detail_view.dart';
import 'package:apk/views/festivals_view.dart';
import 'package:apk/views/home_view.dart';
import 'package:apk/views/map_view.dart';
import 'package:apk/views/places_view.dart';
import 'package:apk/views/profile_view.dart';

void main() {
  testWidgets('muestra la portada y permite explorar una festividad', (
    tester,
  ) async {
    await tester.pumpWidget(const PunoFestApp(home: _TestHarness()));
    expect(find.text('PUNO FEST'), findsOneWidget);
    expect(find.text('¡Hola, viajero!'), findsOneWidget);

    await tester.tap(find.text('Fiestas'));
    await tester.pumpAndSettle();
    expect(find.text('Festividades'), findsOneWidget);

    await tester.tap(find.text('Virgen de la Candelaria').first);
    await tester.pumpAndSettle();
    expect(find.text('Actividades destacadas'), findsOneWidget);
    final detailScroll = find.ancestor(
      of: find.text('Actividades destacadas'),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Pasacalle de conjuntos'),
      240,
      scrollable: detailScroll.first,
    );
    expect(find.text('Pasacalle de conjuntos'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Ver recorrido en el mapa'),
      240,
      scrollable: detailScroll.first,
    );
    await tester.tap(find.text('Ver recorrido en el mapa'));
    await tester.pumpAndSettle();
    expect(find.text('Mapa y recorridos'), findsOneWidget);
    final mapScroll = find.descendant(
      of: find.byType(MapView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Puntos del recorrido'),
      240,
      scrollable: mapScroll.first,
    );
    expect(find.text('Puntos del recorrido'), findsOneWidget);
  });

  testWidgets('guarda y quita festividades de favoritos', (tester) async {
    await tester.pumpWidget(const PunoFestApp(home: _TestHarness()));
    await tester.tap(find.text('Fiestas'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Guardar en favoritos').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('1 guardados'), findsOneWidget);

    await tester.tap(find.byTooltip('Quitar de favoritos').first);
    await tester.pumpAndSettle();
    expect(find.text('Aún no tienes favoritos'), findsOneWidget);
  });

  testWidgets('busca lugares y filtra servicios turísticos', (tester) async {
    await tester.pumpWidget(const PunoFestApp(home: _TestHarness()));
    await tester.enterText(find.byType(TextField), 'Uros');
    expect(find.text('Islas de los Uros'), findsOneWidget);

    await tester.ensureVisible(find.text('Islas de los Uros'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Islas de los Uros'));
    await tester.pumpAndSettle();
    expect(find.text('Explora Puno'), findsOneWidget);

    await tester.tap(find.text('Hospedajes'));
    await tester.pumpAndSettle();
    expect(find.text('Tierra Viva Puno Plaza'), findsOneWidget);

    await tester.tap(find.text('Restaurantes'));
    await tester.pumpAndSettle();
    expect(find.text('Mojsa Restaurant'), findsOneWidget);
  });

  testWidgets('muestra negocios relacionados y el detalle del servicio', (
    tester,
  ) async {
    await tester.pumpWidget(const PunoFestApp(home: _TestHarness()));
    await tester.tap(find.text('Fiestas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Virgen de la Candelaria').first);
    await tester.pumpAndSettle();

    final detailScroll = find.ancestor(
      of: find.text('Actividades destacadas'),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Hospedajes cercanos'),
      240,
      scrollable: detailScroll.first,
    );
    expect(find.text('Tierra Viva Puno Plaza'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Mojsa Restaurant'),
      240,
      scrollable: detailScroll.first,
    );
    await tester.ensureVisible(find.text('Mojsa Restaurant'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mojsa Restaurant'));
    await tester.pumpAndSettle();
    expect(find.text('Horario por confirmar'), findsOneWidget);
    expect(find.text('No publicado'), findsOneWidget);
    expect(find.text('Cerrar'), findsOneWidget);
  });
}

class _TestHarness extends StatefulWidget {
  const _TestHarness();

  @override
  State<_TestHarness> createState() => _TestHarnessState();
}

class _TestHarnessState extends State<_TestHarness> {
  final _user = const AppUser(
    uid: 'test-user',
    name: 'viajero',
    email: 'test@example.com',
    role: AppRole.tourist,
  );
  final Set<String> _favorites = {};
  int _selectedIndex = 0;
  Festival? _activeFestival;

  void _toggleFavorite(String id) {
    setState(() {
      if (!_favorites.add(id)) _favorites.remove(id);
    });
  }

  void _openFestival(Festival festival) {
    setState(() => _activeFestival = festival);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FestivalDetailView(
          festival: festival,
          isFavorite: _favorites.contains(festival.id),
          onFavorite: () => _toggleFavorite(festival.id),
          businessesFuture: Future.value(
            PunoFestService.businesses
                .where(
                  (business) => business.relatedEventIds.contains(festival.id),
                )
                .toList(),
          ),
          onShowRoute: () {
            setState(() => _selectedIndex = 2);
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final events = PunoFestService.festivals;
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomeView(
            user: _user,
            events: events,
            favorites: _favorites,
            onFavorite: _toggleFavorite,
            onOpenFestival: _openFestival,
            onNavigate: (index) => setState(() => _selectedIndex = index),
            places: PunoFestService.places,
          ),
          FestivalsView(
            events: events,
            favorites: _favorites,
            onFavorite: _toggleFavorite,
            onOpenFestival: _openFestival,
          ),
          MapView(
            festival: _activeFestival ?? events.first,
            events: events,
            mapBuilder: (_, _) => const ColoredBox(
              color: Color(0xFFE9F0F5),
              child: Center(child: Text('Mapa de prueba')),
            ),
          ),
          PlacesView(
            businesses: PunoFestService.businesses,
            places: PunoFestService.places,
          ),
          ProfileView(
            user: _user,
            events: events,
            favorites: _favorites,
            onFavorite: _toggleFavorite,
            onNavigate: (index) => setState(() => _selectedIndex = index),
            onOpenFestival: _openFestival,
            onManage: () {},
            onSignOut: () async {},
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Inicio'),
          NavigationDestination(
            icon: Icon(Icons.celebration),
            label: 'Fiestas',
          ),
          NavigationDestination(icon: Icon(Icons.map), label: 'Mapa'),
          NavigationDestination(icon: Icon(Icons.explore), label: 'Explorar'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}
