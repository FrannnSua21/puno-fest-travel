import 'package:flutter/material.dart';

import '../models/festival.dart';
import '../models/local_business.dart';
import '../theme/app_colors.dart';
import '../widgets/artwork_card.dart';

class FestivalDetailView extends StatefulWidget {
  const FestivalDetailView({
    super.key,
    required this.festival,
    required this.isFavorite,
    required this.onFavorite,
    required this.onShowRoute,
    required this.businessesFuture,
  });

  final Festival festival;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onShowRoute;
  final Future<List<LocalBusiness>> businessesFuture;

  @override
  State<FestivalDetailView> createState() => _FestivalDetailViewState();
}

class _FestivalDetailViewState extends State<FestivalDetailView> {
  late bool _isFavorite = widget.isFavorite;

  @override
  void didUpdateWidget(covariant FestivalDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFavorite != widget.isFavorite) {
      _isFavorite = widget.isFavorite;
    }
  }

  void _toggleFavorite() {
    setState(() => _isFavorite = !_isFavorite);
    widget.onFavorite();
  }

  @override
  Widget build(BuildContext context) {
    final festival = widget.festival;
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: punoBackground,
              leading: IconButton(
                tooltip: 'Volver',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              actions: [
                IconButton(
                  tooltip: _isFavorite
                      ? 'Quitar de favoritos'
                      : 'Guardar en favoritos',
                  onPressed: _toggleFavorite,
                  icon: Icon(
                    _isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: _isFavorite ? const Color(0xFFB24339) : punoNavy,
                  ),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  ArtworkCard(
                    colors: festival.colors,
                    icon: festival.icon,
                    imageUrl: festival.imageUrl,
                    height: 215,
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Text(
                          festival.category.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    festival.name,
                    style: const TextStyle(
                      color: punoNavy,
                      fontFamily: 'Lora',
                      letterSpacing: -.45,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.calendar_month_rounded,
                    text: festival.date,
                  ),
                  const SizedBox(height: 7),
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    text: festival.location,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    festival.description,
                    style: const TextStyle(
                      color: Color(0xFF496564),
                      height: 1.55,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Actividades destacadas',
                    style: TextStyle(
                      color: punoNavy,
                      fontFamily: 'Lora',
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final activity in festival.activities)
                    _ActivityTile(activity: activity),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: widget.onShowRoute,
                    icon: const Icon(Icons.route_rounded),
                    label: const Text('Ver recorrido en el mapa'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      backgroundColor: punoBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  _BusinessRecommendations(
                    businessesFuture: widget.businessesFuture,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'La cercanía se calcula con las ubicaciones registradas. Confirma los datos con cada negocio.',
                    style: TextStyle(
                      color: Color(0xFF566D6C),
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BusinessRecommendations extends StatelessWidget {
  const _BusinessRecommendations({required this.businessesFuture});

  final Future<List<LocalBusiness>> businessesFuture;

  @override
  Widget build(BuildContext context) => FutureBuilder<List<LocalBusiness>>(
    future: businessesFuture,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Text(
          'No se pudieron cargar los negocios asociados.',
          style: TextStyle(color: Colors.redAccent, fontSize: 12),
        );
      }
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      final businesses = snapshot.data ?? const <LocalBusiness>[];
      final hotels = businesses
          .where((business) => business.type == BusinessType.hospedaje)
          .toList();
      final restaurants = businesses
          .where((business) => business.type == BusinessType.restaurante)
          .toList();
      return Column(
        children: [
          _BusinessSection(
            title: 'Hospedajes cercanos',
            subtitle: 'Descansa cerca del evento',
            businesses: hotels,
          ),
          const SizedBox(height: 22),
          _BusinessSection(
            title: 'Restaurantes cercanos',
            subtitle: 'Sabores para disfrutar en Puno',
            businesses: restaurants,
          ),
        ],
      );
    },
  );
}

class _BusinessSection extends StatelessWidget {
  const _BusinessSection({
    required this.title,
    required this.subtitle,
    required this.businesses,
  });

  final String title;
  final String subtitle;
  final List<LocalBusiness> businesses;

  @override
  Widget build(BuildContext context) {
    return Column(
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
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(color: Color(0xFF566D6C), fontSize: 12),
        ),
        const SizedBox(height: 10),
        if (businesses.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Aún no hay negocios asociados a este evento.',
              style: TextStyle(color: Color(0xFF566D6C), fontSize: 12),
            ),
          )
        else
          for (final business in businesses)
            _BusinessCard(
              business: business,
              onTap: () => _showBusinessDetails(context, business),
            ),
      ],
    );
  }

  void _showBusinessDetails(BuildContext context, LocalBusiness business) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _BusinessDetailsSheet(business: business),
    );
  }
}

class _BusinessCard extends StatelessWidget {
  const _BusinessCard({required this.business, required this.onTap});

  final LocalBusiness business;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                SizedBox(
                  width: 82,
                  height: 82,
                  child: ArtworkCard(
                    colors: business.colors,
                    icon: business.icon,
                    imageUrl: business.imageUrl,
                    height: 82,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        business.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: punoNavy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        business.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF566D6C),
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (business.rating > 0) ...[
                            const Icon(
                              Icons.star_rounded,
                              color: Color(0xFFB86B24),
                              size: 15,
                            ),
                            Text(
                              ' ${business.rating.toStringAsFixed(1)}',
                              style: const TextStyle(
                                color: punoNavy,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          const Icon(
                            Icons.directions_walk_rounded,
                            color: punoBlue,
                            size: 14,
                          ),
                          Expanded(
                            child: Text(
                              ' ${business.distanceFromEvent}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF566D6C),
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        business.price,
                        style: const TextStyle(
                          color: punoBlue,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF9AA7B7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BusinessDetailsSheet extends StatelessWidget {
  const _BusinessDetailsSheet({required this.business});

  final LocalBusiness business;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: punoBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDBE4DF),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ArtworkCard(
                colors: business.colors,
                icon: business.icon,
                imageUrl: business.imageUrl,
                height: 145,
              ),
              const SizedBox(height: 16),
              Text(
                business.name,
                style: const TextStyle(
                  color: punoNavy,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                business.category,
                style: const TextStyle(color: Color(0xFF566D6C)),
              ),
              const SizedBox(height: 12),
              Text(
                business.description,
                style: const TextStyle(color: Color(0xFF496564), height: 1.5),
              ),
              const SizedBox(height: 16),
              _BusinessInfoRow(
                icon: Icons.location_on_outlined,
                text: business.address,
              ),
              const SizedBox(height: 10),
              _BusinessInfoRow(
                icon: Icons.schedule_rounded,
                text: business.hours,
              ),
              const SizedBox(height: 10),
              _BusinessInfoRow(
                icon: Icons.phone_outlined,
                text: business.phone,
              ),
              const SizedBox(height: 10),
              _BusinessInfoRow(
                icon: Icons.directions_walk_rounded,
                text: '${business.distanceFromEvent} del evento (referencial)',
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('Cerrar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BusinessInfoRow extends StatelessWidget {
  const _BusinessInfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: punoBlue),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Color(0xFF496564), fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: punoBlue),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: Color(0xFF566D6C))),
      ],
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity});

  final FestivalActivity activity;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              color: punoBlue.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text(
              activity.time,
              style: const TextStyle(
                color: punoBlue,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  style: const TextStyle(
                    color: punoNavy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  activity.location,
                  style: const TextStyle(
                    color: Color(0xFF566D6C),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
