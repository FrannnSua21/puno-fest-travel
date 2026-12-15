import 'package:flutter/material.dart';

import '../models/festival.dart';
import '../theme/app_colors.dart';
import '../widgets/festival_tile.dart';

class FestivalsView extends StatefulWidget {
  const FestivalsView({
    super.key,
    required this.events,
    required this.favorites,
    required this.onFavorite,
    required this.onOpenFestival,
    this.error,
  });

  final List<Festival> events;
  final Set<String> favorites;
  final ValueChanged<String> onFavorite;
  final ValueChanged<Festival> onOpenFestival;
  final String? error;

  @override
  State<FestivalsView> createState() => _FestivalsViewState();
}

class _FestivalsViewState extends State<FestivalsView> {
  String _category = 'Todas';
  List<String> get _categories =>
      {'Todas', ...widget.events.map((e) => e.category)}.toList();

  @override
  Widget build(BuildContext context) {
    final festivals = widget.events
        .where(
          (festival) => _category == 'Todas' || festival.category == _category,
        )
        .toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 22, 20, 4),
            child: Text(
              'Festividades',
              style: TextStyle(
                color: punoNavy,
                fontFamily: 'Lora',
                letterSpacing: -.45,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Text(
              'Encuentra una fiesta y conoce su recorrido.',
              style: TextStyle(color: Color(0xFF566D6C)),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final selected = category == _category;
                return ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  onSelected: (_) => setState(() => _category = category),
                  selectedColor: punoBlue,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : punoNavy,
                    fontWeight: FontWeight.w700,
                  ),
                  side: BorderSide.none,
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          if (widget.error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Text(
                widget.error!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 12),
              ),
            ),
          Expanded(
            child: festivals.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        widget.error == null
                            ? 'No hay festividades publicadas todavía.'
                            : 'No se pudo consultar Firestore.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFF566D6C)),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: festivals.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final festival = festivals[index];
                      return SizedBox(
                        height: 178,
                        child: FestivalTile(
                          festival: festival,
                          isFavorite: widget.favorites.contains(festival.id),
                          onTap: () => widget.onOpenFestival(festival),
                          onFavorite: () => widget.onFavorite(festival.id),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
