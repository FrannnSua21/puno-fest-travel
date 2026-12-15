import 'package:flutter/material.dart';

import 'lake_scene.dart';
import '../theme/app_colors.dart';

class ArtworkCard extends StatelessWidget {
  const ArtworkCard({
    super.key,
    required this.colors,
    required this.icon,
    this.height = 140,
    this.child,
    this.imageUrl,
  });

  final List<Color> colors;
  final IconData icon;
  final double height;
  final Widget? child;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final variant = icon == Icons.local_fire_department_rounded
        ? 1
        : icon == Icons.nightlight_round
        ? 2
        : icon == Icons.school_rounded
        ? 3
        : icon == Icons.celebration_rounded
        ? 4
        : 0;
    final service =
        height <= 90 || (height == 120 && icon != Icons.sailing_rounded);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (service)
              ColoredBox(
                color: Color.lerp(colors.first, punoBackground, .83)!,
                child: Icon(icon, color: punoBlue, size: height * .35),
              )
            else
              LakeScene(variant: variant),
            if (imageUrl != null && imageUrl!.isNotEmpty)
              Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            if (child != null) ...[
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0x55102E32)],
                  ),
                ),
              ),
              child!,
            ],
          ],
        ),
      ),
    );
  }
}
