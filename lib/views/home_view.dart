import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/festival.dart';
import '../models/tourist_place.dart';
import '../theme/app_colors.dart';
import '../widgets/lake_scene.dart';
import 'community.dart';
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
    this.onCommunity,
  });

  final AppUser user;
  final List<Festival> events;
  final List<TouristPlace> places;
  final Set<String> favorites;
  final ValueChanged<String> onFavorite;
  final ValueChanged<Festival> onOpenFestival;
  final ValueChanged<int> onNavigate;
  final String? error;
  final VoidCallback? onCommunity;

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
              const Expanded(child: Wordmark()),
              IconButton(
                tooltip: 'Tu perfil',
                onPressed: () => widget.onNavigate(4),
                icon: const Icon(
                  Icons.account_circle_outlined,
                  color: punoNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '¡Hola, ${widget.user.name}!',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: punoNavy,
              fontFamily: 'Lora',
              letterSpacing: -.6,
              fontSize: 29,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Fiestas, recorridos y rincones del Titicaca.',
            style: TextStyle(color: Color(0xFF566D6C), fontSize: 14),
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
            title: _query.isEmpty ? 'Festividad destacada' : 'Resultados',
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
          if (_query.isNotEmpty)
            for (final other in festivals.skip(1))
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: FestivalTile(
                  festival: other,
                  isFavorite: widget.favorites.contains(other.id),
                  onTap: () => widget.onOpenFestival(other),
                  onFavorite: () => widget.onFavorite(other.id),
                ),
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
            if (widget.onCommunity != null) ...[
              const SizedBox(height: 16),
              CommunityPreview(show: widget.onCommunity!),
            ],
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
              title: 'Más celebraciones',
              actionLabel: 'Ver todas',
              onAction: () => widget.onNavigate(1),
            ),
            SizedBox(
              height: 220,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: festivals.length > 1
                    ? festivals.length - 1
                    : festivals.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final festival =
                      festivals[festivals.length > 1 ? index + 1 : index];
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
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFF566D6C),
                          fontSize: 11,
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
      child: Text(message, style: TextStyle(color: Color(0xFF566D6C))),
    );
  }
}
