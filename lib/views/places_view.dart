import 'package:flutter/material.dart';

import '../models/local_business.dart';
import '../models/tourist_place.dart';
import '../theme/app_colors.dart';
import '../widgets/artwork_card.dart';
import 'route_canvas.dart';

import 'package:flutter/foundation.dart';

class PlacesView extends StatefulWidget {
  const PlacesView({
    super.key,
    required this.businesses,
    required this.places,
    this.error,
  });

  final List<LocalBusiness> businesses;
  final List<TouristPlace> places;
  final String? error;

  @override
  State<PlacesView> createState() => _PlacesViewState();
}

class _PlacesViewState extends State<PlacesView> {
  int _selectedCategory = 0;
  final _search = TextEditingController();
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  final _categories = const ['Lugares', 'Hospedajes', 'Restaurantes'];

  @override
  Widget build(BuildContext context) {
    final term = _search.text.toLowerCase().trim();
    final filteredPlaces = widget.places
        .where((p) => p.name.toLowerCase().contains(term))
        .toList();
    final filteredBusinesses = widget.businesses
        .where((p) => p.name.toLowerCase().contains(term))
        .where(
          (business) => _selectedCategory == 1
              ? business.type == BusinessType.hospedaje
              : business.type == BusinessType.restaurante,
        )
        .toList();
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 22, 20, 4),
            child: Text(
              'Explora Puno',
              style: TextStyle(
                color: punoNavy,
                fontFamily: 'Lora',
                letterSpacing: -.45,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (widget.error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                widget.error!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 12),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: const Icon(Icons.search_rounded),
                hintText:
                    'Buscar en ${_categories[_selectedCategory].toLowerCase()}',
                suffixIcon: term.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Borrar búsqueda',
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(_search.clear),
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SegmentedButton<int>(
              segments: [
                for (var index = 0; index < _categories.length; index++)
                  ButtonSegment(value: index, label: Text(_categories[index])),
              ],
              selected: {_selectedCategory},
              showSelectedIcon: false,
              onSelectionChanged: (selection) => setState(() {
                _selectedCategory = selection.first;
                _search.clear();
              }),
              style: SegmentedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: punoNavy,
                selectedBackgroundColor: punoBlue,
                selectedForegroundColor: Colors.white,
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child:
                (_selectedCategory == 0
                    ? filteredPlaces.isEmpty
                    : filteredBusinesses.isEmpty)
                ? const Center(
                    child: Text('No hay resultados en esta categoría.'),
                  )
                : _selectedCategory == 0
                ? ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: filteredPlaces.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final place = filteredPlaces[index];
                      return InkWell(
                        onTap: !kIsWeb || place.position == null
                            ? null
                            : () => showGooglePlace(
                                context,
                                '${place.position!.latitude},${place.position!.longitude}',
                              ),
                        child: _PlaceCard(place: place),
                      );
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: filteredBusinesses.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = filteredBusinesses[index];
                      return InkWell(
                        onTap: !kIsWeb || item.position == null
                            ? null
                            : () => showGooglePlace(
                                context,
                                '${item.position!.latitude},${item.position!.longitude}',
                              ),
                        child: _BusinessCard(business: item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.place});

  final TouristPlace place;

  @override
  Widget build(BuildContext context) {
    return _ExploreCard(
      colors: place.colors,
      icon: place.icon,
      imageUrl: place.imageUrl,
      title: place.name,
      subtitle: place.subtitle,
      detail: place.description,
      location: '${place.distance} del centro',
      trailing: place.rating == 0
          ? const Icon(Icons.pin_drop_outlined, color: punoBlue, size: 18)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: Color(0xFFB86B24),
                  size: 16,
                ),
                Text(
                  place.rating.toStringAsFixed(1),
                  style: const TextStyle(
                    color: punoNavy,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
    );
  }
}

class _BusinessCard extends StatelessWidget {
  const _BusinessCard({required this.business});

  final LocalBusiness business;

  @override
  Widget build(BuildContext context) {
    return _ExploreCard(
      colors: business.colors,
      icon: business.icon,
      imageUrl: business.imageUrl,
      title: business.name,
      subtitle: business.category,
      detail:
          '${business.neighborhood}  ·  ${business.price}  ·  ${business.distanceFromEvent}',
      location: business.position == null
          ? business.neighborhood
          : 'Ver ubicación',
      trailing: business.rating == 0
          ? const Icon(Icons.pin_drop_outlined, color: punoBlue, size: 18)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: Color(0xFFB86B24),
                  size: 16,
                ),
                Text(
                  business.rating.toStringAsFixed(1),
                  style: const TextStyle(
                    color: punoNavy,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({
    required this.colors,
    required this.icon,
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    required this.detail,
    required this.location,
    required this.trailing,
  });

  final List<Color> colors;
  final IconData icon;
  final String? imageUrl;
  final String title;
  final String subtitle;
  final String detail;
  final String location;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          SizedBox(
            width: MediaQuery.sizeOf(context).width < 420 ? 86 : 110,
            height: 120,
            child: ArtworkCard(
              colors: colors,
              icon: icon,
              imageUrl: imageUrl,
              height: 120,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: punoNavy,
                          fontFamily: 'Lora',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    trailing,
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: punoBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF566D6C),
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 14, color: punoBlue),
                    SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        location,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Color(0xFF566D6C),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
