import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class Wordmark extends StatelessWidget {
  const Wordmark({super.key});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const SizedBox.square(
        dimension: 36,
        child: CustomPaint(painter: _Seal()),
      ),
      const SizedBox(width: 11),
      const Text(
        'PUNO FEST',
        style: TextStyle(
          color: punoNavy,
          letterSpacing: 2.3,
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}

class _Seal extends CustomPainter {
  const _Seal();
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = punoBlue;
    c.drawCircle(const Offset(18, 18), 18, p);
    c.drawCircle(const Offset(18, 13), 5, p..color = const Color(0xffF4C078));
    p
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (final y in [20.0, 24.0]) {
      c.drawPath(
        Path()
          ..moveTo(7, y)
          ..cubicTo(14, y - 5, 21, y + 5, 29, y - 1),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_Seal old) => false;
}

class LakeScene extends StatelessWidget {
  const LakeScene({super.key, this.variant = 0});
  final int variant;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _Landscape(variant), size: Size.infinite);
}

class _Landscape extends CustomPainter {
  const _Landscape(this.variant);
  final int variant;
  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height, u = math.min(w, h);
    if (u <= 0) return;
    final rng = math.Random(314 + variant);
    final p = Paint();
    final warm = variant == 1 || variant == 4;
    final dusk = variant == 2;
    final sky = dusk
        ? 0xFF466375
        : warm
        ? 0xFFEAB082
        : 0xFF8DC5C2;
    final horizon = dusk
        ? 0xFFE2B19B
        : warm
        ? 0xFFFDE5B7
        : 0xFFFFE6B9;
    void gradient(double y, double bottom, int a, int b) {
      final r = Rect.fromLTRB(0, y, w, bottom);
      c.drawRect(
        r,
        p
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(a), Color(b)],
          ).createShader(r),
      );
      p.shader = null;
    }

    gradient(0, h * .61, sky, horizon);
    final sx = w * (variant.isOdd ? 0.32 : .68);
    c.drawCircle(
      Offset(sx, h * .35),
      u * .135,
      p..color = Color(dusk ? 0xffFFF3CC : 0xffFFE4A1),
    );
    void ridge(double y, double amplitude, int col, int seed) {
      final path = Path()..moveTo(0, h);
      for (var i = 0; i <= 72; i++) {
        final x = i / 72;
        final value =
            math.sin(x * 10 + seed) * .42 +
            math.sin(x * 26 + seed) * .17 +
            math.sin(x * 5 + seed) * .4 +
            rng.nextDouble() * .09;
        path.lineTo(w * x, (y + amplitude * value) * h);
      }
      c.drawPath(
        path
          ..lineTo(w, h)
          ..close(),
        p..color = Color(col),
      );
    }

    ridge(.475, .115, warm ? 0xffCA896D : 0xff789D9C, 1);
    ridge(.534, .095, warm ? 0xff9E6560 : 0xff426F76, 4);
    ridge(.58, .067, dusk ? 0xff223E51 : 0xff235662, 6);
    gradient(
      h * .60,
      h,
      warm ? 0xff7CABB0 : 0xff80BAB5,
      dusk ? 0xff1B394C : 0xff13606B,
    );
    for (var i = 0; i < 110; i++) {
      final x = rng.nextDouble() * w, y = h * (.61 + rng.nextDouble() * .39);
      c.drawLine(
        Offset(x, y),
        Offset(x + u * (.01 + rng.nextDouble() * .12), y),
        p
          ..strokeWidth = u * .003
          ..color = Colors.white.withValues(alpha: .22),
      );
    }
    for (int i = 0; i < 17; i++) {
      final y = h * (.61 + i * .017), l = u * (.025 + rng.nextDouble() * .084);
      c.drawLine(
        Offset(sx - l, y),
        Offset(sx + l, y),
        p
          ..color = const Color(0x88FFE1A0)
          ..strokeWidth = u * .004,
      );
    }
    if (variant == 1 || variant == 6) {
      // Twin bell towers and a stepped stone facade.
      c.save();
      c.translate(w * .66, h * .88);
      c.scale(u / 310);
      void box(double x, double y, double width, double height, int color) {
        c.drawRect(Rect.fromLTWH(x, y, width, height), p..color = Color(color));
      }

      void arch(double x, double top, double width, double height, int color) {
        c.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(x - width / 2, top, width, height),
            topLeft: Radius.circular(width / 2),
            topRight: Radius.circular(width / 2),
          ),
          p..color = Color(color),
        );
      }

      const wall = 0xffF4D4A2,
          shadow = 0xffAD6645,
          stone = 0xffD89B63,
          door = 0xff4A3834;
      c.drawOval(
        const Rect.fromLTWH(-128, -10, 256, 23),
        p..color = const Color(0xff775344),
      );
      box(-53, -95, 106, 95, wall);
      arch(0, -128, 90, 60, wall);
      arch(0, -121, 68, 56, stone);
      arch(0, -63, 38, 63, shadow);
      arch(0, -56, 26, 56, door);
      c.drawCircle(
        const Offset(0, -92),
        13,
        p..color = const Color(0xffFFE6B9),
      );
      c.drawCircle(const Offset(0, -92), 8, p..color = const Color(0xff704234));
      for (final dx in [-60.0, 60.0]) {
        box(dx - 20, -132, 40, 132, stone);
        box(dx - 17, -132, 26, 132, wall);
        box(dx - 23, -118, 46, 6, shadow);
        box(dx - 22, -78, 44, 5, shadow);
        box(dx - 16, -161, 32, 32, wall);
        arch(dx, -156, 13, 22, door);
        arch(dx, -110, 16, 26, shadow);
        arch(dx, -184, 32, 23, shadow);
        box(dx - 1, -198, 2, 16, door);
        box(dx - 5, -193, 10, 2, door);
        box(dx - 19, -165, 38, 4, stone);
        box(dx - 21, -134, 42, 5, shadow);
        box(dx * .5, -75, 5, 75, stone);
        box(dx - 14, -62, 4, 62, stone);
      }
      box(-86, -3, 172, 5, shadow);
      box(-94, 2, 188, 5, stone);
      c.restore();
    } else if (variant == 2) {
      c.save();
      c.translate(w * .39, h * .82);
      c.scale(u / 290);
      c.drawOval(
        const Rect.fromLTWH(-112, -13, 224, 31),
        p..color = const Color(0xff244349),
      );
      for (final i in [-1, 1]) {
        c.save();
        c.rotate(i * .24);
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-49, -9, 98, 13),
            const Radius.circular(5),
          ),
          p..color = const Color(0xff965139),
        );
        c.restore();
      }
      c.drawPath(
        Path()
          ..moveTo(-22, -10)
          ..cubicTo(-50, -42, -8, -60, -14, -112)
          ..quadraticBezierTo(16, -92, 13, -56)
          ..lineTo(29, -74)
          ..quadraticBezierTo(48, -14, 15, -9)
          ..close(),
        p..color = const Color(0xffEC7941),
      );
      c.drawPath(
        Path()
          ..moveTo(-9, -9)
          ..quadraticBezierTo(-23, -30, 1, -62)
          ..quadraticBezierTo(26, -13, 10, -9)
          ..close(),
        p..color = const Color(0xffFFDA78),
      );
      for (int i = 0; i < 12; i++) {
        c.drawCircle(
          Offset(rng.nextDouble() * 65 - 32, -90 - rng.nextDouble() * 58),
          1 + rng.nextDouble() * 1.5,
          p,
        );
      }
      c.restore();
    } else {
      // A lateen sail and a curved reed hull.
      c.save();
      c.translate(w * (variant.isOdd ? 0.66 : .39), h * .775);
      c.scale(u / 300);
      c.drawPath(
        Path()
          ..moveTo(-48, -12)
          ..quadraticBezierTo(-25, 1, 32, -7)
          ..quadraticBezierTo(43, -8, 50, -24)
          ..quadraticBezierTo(45, 4, 18, 5)
          ..lineTo(-26, 5)
          ..quadraticBezierTo(-42, 3, -48, -12),
        p..color = const Color(0xff163C43),
      );
      c.drawLine(
        const Offset(-6, -7),
        const Offset(-6, -89),
        p..strokeWidth = 2,
      );
      c.drawPath(
        Path()
          ..moveTo(-3, -85)
          ..quadraticBezierTo(26, -50, 26, -17)
          ..lineTo(-3, -11)
          ..close(),
        p..color = const Color(0xffFFF0CD),
      );
      c.drawPath(
        Path()
          ..moveTo(-10, -71)
          ..lineTo(-10, -14)
          ..lineTo(-35, -18)
          ..close(),
        p..color = const Color(0xffD88851),
      );
      c.restore();
    }
    for (int j = 0; j < 3; j++) {
      final x = w * .48 + j * u * .058,
          y = h * .26 + math.sin(j * 4) * u * .035;
      c.drawPath(
        Path()
          ..moveTo(x - u * .018, y)
          ..quadraticBezierTo(x - u * .008, y - u * .004, x, y + u * .009)
          ..quadraticBezierTo(
            x + u * .009,
            y - u * .006,
            x + u * .018,
            y - u * .005,
          ),
        p
          ..style = PaintingStyle.stroke
          ..color = const Color(0xff31515B)
          ..strokeWidth = u * .004,
      );
    }
    p.style = PaintingStyle.fill;
    for (final side in [0, 1]) {
      c.save();
      if (side == 1) {
        c.translate(w, 0);
        c.scale(-1, 1);
      }
      for (int i = 0; i < 33; i++) {
        final x = rng.nextDouble() * u * .23,
            y =
                h -
                u *
                    (.035 + rng.nextDouble() * (side == 1 ? 0.29 : .18)) *
                    (1 - x / u * 3);
        c.drawPath(
          Path()
            ..moveTo(x - 3, h)
            ..quadraticBezierTo(x, y, x + u * .032, y - u * .02)
            ..lineTo(x + 2, h)
            ..close(),
          p..color = Color(i % 4 == 0 ? 0xffAB8850 : 0xff174951),
        );
      }
      c.restore();
    }
    if (variant == 3 || variant == 4) {
      for (int i = 0; i < 16; i++) {
        final x = i * w / 15, y = h * (.025 + .12 * math.sin(math.pi * i / 15));
        final k = math.min(w / 36, h * .055);
        c.drawPath(
          Path()
            ..moveTo(x - k, y)
            ..lineTo(x + k, y)
            ..lineTo(x, y + k * 1.9)
            ..close(),
          p
            ..color = Color(
              [0xffA64035, 0xffF9CF77, 0xff18585B, 0xffF9EBD0][(i + variant) %
                  4],
            ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Landscape old) => variant != old.variant;
}
