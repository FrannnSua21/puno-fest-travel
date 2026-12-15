import 'package:flutter/material.dart';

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
    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Stack(
        children: [
          if (imageUrl != null && imageUrl!.isNotEmpty)
            Positioned.fill(
              child: Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          Positioned(
            right: -24,
            top: -50,
            child: _Circle(size: height * 1.15, opacity: .14),
          ),
          Positioned(
            right: height * .15,
            bottom: -height * .6,
            child: _Circle(size: height * .9, opacity: .16),
          ),
          Positioned(
            right: 24,
            bottom: 12,
            child: Icon(icon, size: height * .56, color: Colors.white24),
          ),
          if (child != null) Positioned.fill(child: child!),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }
}
