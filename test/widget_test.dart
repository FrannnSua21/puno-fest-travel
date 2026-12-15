import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:apk/main.dart';
import 'package:apk/services/demo_catalog.dart';
import 'package:apk/views/community.dart';
import 'package:apk/models/local_business.dart';
import 'package:apk/views/auth_view.dart';
import 'package:apk/services/auth_service.dart';
import 'package:apk/services/corridor.dart';
import 'package:apk/services/puno_data.dart';
import 'package:apk/views/route_canvas.dart';
import 'package:cloud_firestore/cloud_firestore.dart' show GeoPoint;
import 'package:apk/views/management_view.dart';
import 'package:apk/models/app_user.dart';
import 'package:apk/models/festival.dart';
import 'package:apk/services/puno_fest_service.dart';
import 'package:apk/views/festival_detail_view.dart';
import 'package:apk/views/festivals_view.dart';
import 'package:apk/views/home_view.dart';
import 'package:apk/views/map_view.dart';
import 'package:apk/views/places_view.dart';
import 'package:apk/views/profile_view.dart';

class _PreviewAuth extends Fake implements AuthService {}

void main() {
  test('Catálogo de muestra con rutas, autores y favoritos válidos', () {
    final ids = {
      for (final e in [...PunoFestService.festivals, ...DemoCatalog.events])
        e.id,
    };
    expect(ids.length, 16);
    expect(members.length, 8);
    for (final m in members) {
      expect(ids.containsAll(m.saved), isTrue);
    }
    for (final event in DemoCatalog.events) {
      expect(event.activities.length, 3);
      expect(event.path.first, event.routePoints.first.position);
      expect(event.path.last, event.routePoints.last.position);
      expect(event.id.startsWith('demo-'), isTrue);
      expect(
        DemoCatalog.nearby(event).map((b) => b.type),
        containsAll(BusinessType.values),
      );
    }
  });
  testWidgets('Se puede elegir un perfil local desde Comunidad', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    DemoMember? selected;
    await tester.pumpWidget(
      PunoFestApp(
        home: Builder(
          builder: (ctx) => TextButton(
            onPressed: () => Navigator.push(
              ctx,
              MaterialPageRoute(
                builder: (_) => Community(
                  active: null,
                  open: (_) {},
                  select: (m) => selected = m,
                ),
              ),
            ),
            child: const Text('Comunidad'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Comunidad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Probar este perfil').first);
    await tester.pumpAndSettle();
    expect(selected, members.first);
  });

  for (final size in [const Size(360, 740), const Size(1100, 620)]) {
    testWidgets('Acceso y registro a ${size.width} px', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        PunoFestApp(
          home: AuthView(authService: _PreviewAuth(), onGuest: () {}),
        ),
      );
      expect(find.text('Explorar sin cuenta'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final create = find.text('¿Primera visita? Crea tu cuenta');
      await tester.ensureVisible(create);
      await tester.tap(create);
      await tester.pumpAndSettle();
      expect(find.text('Nombre'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Secciones principales a 360 px', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 740);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PunoFestApp(home: _TestHarness()));
    expect(tester.takeException(), isNull);
    for (final tab in ['Fiestas', 'Explorar', 'Perfil']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  test('Las cuatro rutas tienen trazo y servicios de ambos tipos', () {
    expect(PunoFestService.festivals.length, 4);
    for (final event in PunoFestService.festivals) {
      expect(event.path.length, greaterThan(1));
      expect(event.path.first, event.routePoints.first.position);
      expect(event.path.last, event.routePoints.last.position);
      final near = around(event.path, punoServices, radius: 300);
      expect(
        near.map((p) => p.place.kind),
        containsAll([POIKind.food, POIKind.hotel]),
      );
      expect(near.every((p) => p.meters <= 300), isTrue);
    }
  });
  test('La distancia se mide al segmento y respeta el radio', () {
    const a = GeoPoint(-15.84, -70.03), b = GeoPoint(-15.84, -70.01);
    const place = RoutePOI('Café', POIKind.coffee, GeoPoint(-15.841, -70.02));
    expect(distanceToRoute(place.point, [a, a, b]), closeTo(111, 1));
    expect(around([a, b], [place], radius: 100), isEmpty);
    expect(around([a, b], [place], radius: 300).length, 1);
    expect(around([], [place]), isEmpty);
  });

  testWidgets('El editor añade, mueve y deshace puntos', (tester) async {
    const a = GeoPoint(-15.84, -70.02), b = GeoPoint(-15.841, -70.021);
    await tester.pumpWidget(
      const MaterialApp(
        home: TraceEditor(initial: [], center: a),
      ),
    );
    void add(GeoPoint p) =>
        tester.widget<RouteCanvas>(find.byType(RouteCanvas)).add!(p);
    add(a);
    await tester.pump();
    add(b);
    await tester.pump();
    expect(tester.widget<RouteCanvas>(find.byType(RouteCanvas)).points, [a, b]);
    await tester.tap(find.byTooltip('Mover punto').first);
    await tester.pump();
    add(b);
    await tester.pump();
    expect(tester.widget<RouteCanvas>(find.byType(RouteCanvas)).points, [b, b]);
    await tester.tap(find.byTooltip('Deshacer'));
    await tester.pump();
    expect(tester.widget<RouteCanvas>(find.byType(RouteCanvas)).points, [a, b]);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  test('Se recupera la portada y las paradas de un evento', () {
    final f = Festival.fromFirestore(
      'evt',
      {'coverImageUrl': 'https://i.ibb.co/test/foto.jpg'},
      [],
      [
        {
          'name': 'Arco',
          'position': const GeoPoint(-15.84, -70.02),
          'order': 1,
        },
      ],
    );
    expect(f.imageUrl, 'https://i.ibb.co/test/foto.jpg');
    expect(f.routePoints.single.name, 'Arco');
  });

  test('Portadas directas de ImgBB', () {
    expect(validCover('https://i.ibb.co/test/foto.jpg'), isTrue);
    expect(validCover('https://ibb.co/album/abc'), isFalse);
    expect(validCover('https://i.ibb.co.otro.com/test/foto.jpg'), isFalse);
  });

  test('Maps conserva paradas con nombres y tildes', () {
    final url = walkingMapUrl([
      'Puno, Perú',
      'Jr. Lima',
      'Parque Pino',
    ], 'Puno');
    expect(url.queryParameters['origin'], 'Puno, Perú');
    expect(url.queryParameters['waypoints'], 'Jr. Lima');
    expect(url.queryParameters['destination'], 'Parque Pino');
  });
  test('Maps abre un punto sin ruta', () {
    const p = LatLng(-15.84, -70.02);
    final url = festivalMapUrl([], p);
    expect(url.path, '/maps/search/');
    expect(url.queryParameters['query'], '-15.84,-70.02');
  });
  test('Maps conserva las paradas en orden', () {
    const a = LatLng(-15.84, -70.02);
    const b = LatLng(-15.85, -70.03);
    const c = LatLng(-15.86, -70.04);
    final url = festivalMapUrl([a, b, c], a);
    expect(url.host, 'www.google.com');
    expect(url.queryParameters, {
      'api': '1',
      'origin': '-15.84,-70.02',
      'waypoints': '-15.85,-70.03',
      'destination': '-15.86,-70.04',
      'travelmode': 'walking',
    });
  });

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
