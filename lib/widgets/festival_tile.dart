import 'package:flutter/material.dart';

import '../models/festival.dart';
import '../theme/app_colors.dart';
import 'artwork_card.dart';

class FestivalTile extends StatelessWidget {
  const FestivalTile({
    super.key,
    required this.festival,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
    this.compact = false,
  });

  final Festival festival;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final artwork = ArtworkCard(
      colors: festival.colors,
      icon: festival.icon,
      imageUrl: festival.imageUrl,
      height: compact ? 116 : 156,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Align(
          alignment: Alignment.topLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: punoNavy.withValues(alpha: .82),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              festival.category,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
        ),
      ),
    );
    final title = Text(
      festival.name,
      maxLines: compact ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: punoNavy,
        fontSize: compact ? 16 : 18,
        fontFamily: 'Lora',
        height: 1.25,
        fontWeight: FontWeight.w700,
      ),
    );

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: compact
              ? SizedBox(
                  width: 220,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          artwork,
                          Positioned(
                            right: 8,
                            top: 8,
                            child: _FavoriteButton(
                              isFavorite: isFavorite,
                              onTap: onFavorite,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      title,
                      const SizedBox(height: 5),
                      _Metadata(
                        icon: Icons.calendar_month_rounded,
                        text: festival.date,
                      ),
                    ],
                  ),
                )
              : Row(
                  children: [
                    Expanded(flex: 4, child: artwork),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Expanded(child: title),
                              _FavoriteButton(
                                isFavorite: isFavorite,
                                onTap: onFavorite,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _Metadata(
                            icon: Icons.calendar_month_rounded,
                            text: festival.date,
                          ),
                          const SizedBox(height: 6),
                          _Metadata(
                            icon: Icons.location_on_outlined,
                            text: festival.location,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({required this.isFavorite, required this.onTap});

  final bool isFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: .94),
      ),
      visualDensity: VisualDensity.compact,
      tooltip: isFavorite ? 'Quitar de favoritos' : 'Guardar en favoritos',
      icon: Icon(
        isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: isFavorite ? const Color(0xFFB24339) : punoNavy,
        size: 20,
      ),
    );
  }
}

class _Metadata extends StatelessWidget {
  const _Metadata({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: punoBlue),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF566D6C), fontSize: 12),
          ),
        ),
      ],
    );
  }
}
