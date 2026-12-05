import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../content/recipes.dart';

/// A dish seen from above, painted (no photos needed): a beyaynetu platter
/// on injera, a clay bowl of stew, or a cup of buna with beans. Shapes are
/// a little irregular, from a fixed seed, so each dish looks hand-made and
/// is the same every time.
class DishArtView extends StatelessWidget {
  const DishArtView({super.key, required this.art, required this.seed});

  final DishArt art;

  /// Keeps each dish's random details stable (use the recipe id).
  final String seed;

  @override
  Widget build(BuildContext context) {
    // Own layer: painted once, then reused while the page scrolls, a card
    // ripples or the search list rebuilds.
    return RepaintBoundary(
      child: ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: 1,
          child: CustomPaint(painter: _DishPainter(art, _stableHash(seed))),
        ),
      ),
    );
  }
}

class _DishPainter extends CustomPainter {
  _DishPainter(this.art, this.seed);

  final DishArt art;
  final int seed;

  static const _injera = Color(0xFFD9BE90);
  static const _injeraEye = Color(0xFFBF9F6E);
  static const _clay = Color(0xFF8B5A3C);
  static const _clayLight = Color(0xFFA8714E);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final o = size.center(Offset.zero);
    final rnd = math.Random(seed);

    // Soft shadow under whatever sits on the table.
    canvas.drawCircle(
      o + Offset(0, s * 0.03),
      s * 0.45,
      Paint()
        ..color = const Color(0x30000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.035),
    );

    switch (art.style) {
      case DishStyle.platter:
        _platter(canvas, o, s, rnd);
      case DishStyle.bowl:
        _bowl(canvas, o, s, rnd);
      case DishStyle.coffee:
        _coffee(canvas, o, s, rnd);
    }
  }

  void _platter(Canvas c, Offset o, double s, math.Random rnd) {
    // Plate with a thin rim line.
    c.drawCircle(o, s * 0.47, Paint()..color = const Color(0xFFFBF7F0));
    c.drawCircle(
      o,
      s * 0.44,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.006
        ..color = const Color(0xFFEADFCC),
    );
    // Injera with its little "eyes".
    c.drawCircle(o, s * 0.41, Paint()..color = _injera);
    final eye = Paint()..color = _injeraEye.withValues(alpha: 0.55);
    for (var i = 0; i < 170; i++) {
      final a = rnd.nextDouble() * math.pi * 2;
      final r = math.sqrt(rnd.nextDouble()) * s * 0.395;
      c.drawCircle(
        o + Offset(math.cos(a) * r, math.sin(a) * r),
        s * (0.003 + rnd.nextDouble() * 0.004),
        eye,
      );
    }
    // Stews in a ring, the last one in the middle.
    final colors = art.colors;
    final ring = colors.length - 1;
    for (var i = 0; i < ring; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / ring;
      final p = o + Offset(math.cos(a), math.sin(a)) * (s * 0.24);
      _dollop(c, p, s * 0.122, colors[i], rnd);
    }
    _dollop(c, o, s * 0.105, colors.last, rnd);
  }

  void _bowl(Canvas c, Offset o, double s, math.Random rnd) {
    // Clay bowl: outer rim, lighter lip, then the stew.
    c.drawCircle(o, s * 0.44, Paint()..color = _clay);
    c.drawCircle(o, s * 0.405, Paint()..color = _clayLight);
    final stew = art.colors.first;
    c.drawCircle(o, s * 0.36, Paint()..color = stew);
    // Darker edge where the stew meets the bowl.
    c.drawCircle(
      o,
      s * 0.35,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.02
        ..color = _shade(stew, 0.22).withValues(alpha: 0.5),
    );

    if (art.injeraBits) {
      for (var i = 0; i < 11; i++) {
        final a = rnd.nextDouble() * math.pi * 2;
        final r = math.sqrt(rnd.nextDouble()) * s * 0.25;
        _blob(
          c,
          o + Offset(math.cos(a) * r, math.sin(a) * r),
          s * (0.045 + rnd.nextDouble() * 0.025),
          Paint()..color = Color.lerp(_injera, stew, 0.35)!,
          rnd,
          wobble: 0.35,
        );
      }
    }
    if (art.flecks != null) {
      final fleck = Paint()..color = art.flecks!;
      for (var i = 0; i < 46; i++) {
        final a = rnd.nextDouble() * math.pi * 2;
        final r = math.sqrt(rnd.nextDouble()) * s * 0.31;
        final p = o + Offset(math.cos(a) * r, math.sin(a) * r);
        c.drawOval(
          Rect.fromCenter(
            center: p,
            width: s * (0.012 + rnd.nextDouble() * 0.018),
            height: s * (0.008 + rnd.nextDouble() * 0.01),
          ),
          fleck,
        );
      }
    }
    if (art.eggs) {
      for (final dx in const [-0.11, 0.12]) {
        final p = o + Offset(s * dx, s * (dx < 0 ? 0.04 : -0.06));
        c.drawOval(
          Rect.fromCenter(center: p, width: s * 0.17, height: s * 0.14),
          Paint()..color = const Color(0xFFF7F1E6),
        );
        c.drawCircle(p, s * 0.04, Paint()..color = const Color(0xFFF0B030));
      }
    }
    // Oil sheen.
    _sheen(c, o + Offset(-s * 0.12, -s * 0.14), s * 0.16, s * 0.07);
  }

  void _coffee(Canvas c, Offset o, double s, math.Random rnd) {
    // Saucer.
    c.drawCircle(o, s * 0.45, Paint()..color = const Color(0xFFF5EFE5));
    c.drawCircle(
      o,
      s * 0.41,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.006
        ..color = const Color(0xFFE6DACA),
    );
    // Roasted beans around the cup.
    final bean = Paint()..color = const Color(0xFF5B3A26);
    final seam = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.004
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF2E1C12);
    for (var i = 0; i < 9; i++) {
      final a = i * 2 * math.pi / 9 + rnd.nextDouble() * 0.3;
      final p = o + Offset(math.cos(a), math.sin(a)) * (s * 0.355);
      c.save();
      c.translate(p.dx, p.dy);
      c.rotate(a + rnd.nextDouble());
      final w = s * 0.05;
      final h = s * 0.034;
      c.drawOval(
        Rect.fromCenter(center: Offset.zero, width: w, height: h),
        bean,
      );
      c.drawLine(Offset(-w * 0.32, 0), Offset(w * 0.32, 0), seam);
      c.restore();
    }
    // Small handle-less cup (sini) with coffee and crema.
    c.drawCircle(o, s * 0.25, Paint()..color = Colors.white);
    c.drawCircle(
      o,
      s * 0.25,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.008
        ..color = const Color(0xFFE6DACA),
    );
    final coffee = art.colors.first;
    c.drawCircle(o, s * 0.205, Paint()..color = coffee);
    c.drawCircle(
      o,
      s * 0.19,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.014
        ..color = const Color(0xFF8A5A38).withValues(alpha: 0.7),
    );
    _sheen(c, o + Offset(-s * 0.07, -s * 0.08), s * 0.09, s * 0.035);
  }

  /// A spoonful of stew: an irregular blob with a highlight.
  void _dollop(Canvas c, Offset p, double r, Color color, math.Random rnd) {
    // A soft contact shadow gives the mound some height.
    c.drawCircle(
      p + Offset(r * 0.06, r * 0.12),
      r * 0.95,
      Paint()
        ..color = const Color(0x2A3B2A20)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.12),
    );
    _blob(c, p, r, Paint()..color = color, rnd);
    _blob(
      c,
      p,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.07
        ..color = _shade(color, 0.2).withValues(alpha: 0.55),
      rnd,
    );
    _sheen(c, p + Offset(-r * 0.3, -r * 0.35), r * 0.55, r * 0.28);
  }

  void _blob(
    Canvas c,
    Offset p,
    double r,
    Paint paint,
    math.Random rnd, {
    double wobble = 0.22,
  }) {
    const n = 9;
    final pts = [
      for (var i = 0; i < n; i++)
        () {
          final a = i * 2 * math.pi / n;
          final rr = r * (1 - wobble / 2 + rnd.nextDouble() * wobble);
          return p + Offset(math.cos(a), math.sin(a)) * rr;
        }(),
    ];
    final path = Path();
    Offset mid(Offset a, Offset b) =>
        Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    path.moveTo(mid(pts.last, pts.first).dx, mid(pts.last, pts.first).dy);
    for (var i = 0; i < n; i++) {
      final cur = pts[i];
      final next = pts[(i + 1) % n];
      final m = mid(cur, next);
      path.quadraticBezierTo(cur.dx, cur.dy, m.dx, m.dy);
    }
    path.close();
    c.drawPath(path, paint);
  }

  void _sheen(Canvas c, Offset p, double w, double h) {
    c.drawOval(
      Rect.fromCenter(center: p, width: w, height: h),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, h * 0.25),
    );
  }

  static Color _shade(Color c, double amount) =>
      Color.lerp(c, Colors.black, amount)!;

  @override
  bool shouldRepaint(_DishPainter old) => old.art != art || old.seed != seed;
}

/// Same number for the same text on every platform (String.hashCode may
/// differ between web and phones).
int _stableHash(String s) =>
    s.codeUnits.fold(7, (h, c) => (h * 31 + c) & 0x7fffffff);
