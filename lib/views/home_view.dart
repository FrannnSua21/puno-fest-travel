import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/festival.dart';
import '../models/tourist_place.dart';
import '../theme/app_colors.dart';
import '../widgets/festival_tile.dart';
import '../widgets/section_heading.dart';

class HomeView extends StatefulWidget {
  const HomeView({
    super.key,
    required this.user,
    required this.events,
    required this.places,
    required this.favorites,
    required this.onFavorite,
    required this.onOpenFestival,
    required this.onNavigate,
    this.error,
  });

  final AppUser user;
  final List<Festival> events;
  final List<TouristPlace> places;
  final Set<String> favorites;
  final ValueChanged<String> onFavorite;
  final ValueChanged<Festival> onOpenFestival;
  final ValueChanged<int> onNavigate;
  final String? error;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.toLowerCase();
    final festivals = widget.events
        .where(
          (festival) =>
              festival.name.toLowerCase().contains(query) ||
              festival.location.toLowerCase().contains(query),
        )
        .toList();
    final places = widget.places
        .where(
          (place) =>
              place.name.toLowerCase().contains(query) ||
              place.subtitle.toLowerCase().contains(query),
        )
        .toList();
    final featured = festivals.isEmpty ? null : festivals.first;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: punoBlue.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.temple_buddhist_rounded,
                  color: punoBlue,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PUNO FEST',
                      style: TextStyle(
                        color: punoNavy,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                    Text(
                      'Tu guía cultural',
                      style: TextStyle(color: Color(0xFF7F8DA1), fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Tu perfil',
                onPressed: () => widget.onNavigate(4),
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: punoNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            '¡Hola, ${widget.user.name}!',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: punoNavy,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Descubre la cultura que vive junto al Titicaca.',
            style: TextStyle(color: Color(0xFF7F8DA1), fontSize: 14),
          ),
          const SizedBox(height: 18),
          TextField(
            onChanged: (value) => setState(() => _query = value.trim()),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Busca festividades y lugares',
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 22),
          if (widget.error != null) ...[
            _InlineError(message: widget.error!),
            const SizedBox(height: 12),
          ],
          SectionHeading(
            title: _query.isEmpty ? 'La cultura te espera' : 'Resultados',
            actionLabel: _query.isEmpty ? 'Ver todas' : null,
            onAction: () => widget.onNavigate(1),
          ),
          if (featured != null)
            FestivalTile(
              festival: featured,
              isFavorite: widget.favorites.contains(featured.id),
              onTap: () => widget.onOpenFestival(featured),
              onFavorite: () => widget.onFavorite(featured.id),
            )
          else if (places.isEmpty)
            _EmptySearch(
              message: widget.error == null
                  ? 'Aún no hay eventos publicados en Puno.'
                  : 'No se pudieron cargar los eventos.',
            ),
          if (places.isNotEmpty) ...[
            if (featured != null) const SizedBox(height: 16),
            const SectionHeading(title: 'Lugares encontrados'),
            for (final place in places)
              _PlaceSearchResult(
                name: place.name,
                subtitle: place.subtitle,
                icon: place.icon,
                onTap: () => widget.onNavigate(3),
              ),
          ],
          if (_query.isEmpty) ...[
            const SizedBox(height: 22),
            Row(
              children: [
                _QuickAccess(
                  icon: Icons.route_rounded,
                  title: 'Recorridos',
                  subtitle: 'Explora el mapa',
                  onTap: () => widget.onNavigate(2),
                ),
                const SizedBox(width: 12),
                _QuickAccess(
                  icon: Icons.place_rounded,
                  title: 'Lugares',
                  subtitle: 'Descubre Puno',
                  onTap: () => widget.onNavigate(3),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SectionHeading(
              title: 'Próximas celebraciones',
              actionLabel: 'Ver todas',
              onAction: () => widget.onNavigate(1),
            ),
            SizedBox(
              height: 220,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: festivals.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final festival = festivals[index];
                  return FestivalTile(
                    compact: true,
                    festival: festival,
                    isFavorite: widget.favorites.contains(festival.id),
                    onTap: () => widget.onOpenFestival(festival),
                    onFavorite: () => widget.onFavorite(festival.id),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF1F0),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      message,
      style: const TextStyle(color: Color(0xFF9E3029), fontSize: 12),
    ),
  );
}

class _PlaceSearchResult extends StatelessWidget {
  const _PlaceSearchResult({
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String name;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: punoBlue),
          title: Text(
            name,
            style: const TextStyle(
              color: punoNavy,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
        ),
      ),
    );
  }
}

class _QuickAccess extends StatelessWidget {
  const _QuickAccess({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(19),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(icon, color: punoBlue, size: 23),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: punoNavy,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFF7F8DA1),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  const _EmptySearch({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(message, style: TextStyle(color: Color(0xFF718096))),
    );
  }
}
