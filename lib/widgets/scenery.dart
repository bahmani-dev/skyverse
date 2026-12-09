import 'dart:math' as math;
import 'package:flutter/material.dart';

enum SceneStyle { mountains, sea, city }

/// Procedurally painted landscapes -- every "image" in the app is code,
/// so there are no assets to license or download.
class SceneryPainter extends CustomPainter {
  const SceneryPainter({
    required this.style,
    required this.skyTop,
    required this.skyBottom,
    required this.sun,
    this.t = 0,
    this.seed = 1,
  });

  final SceneStyle style;
  final Color skyTop, skyBottom, sun;
  final double t; // 0..1, loops (use integer speed multipliers)
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [skyTop, skyBottom])
              .createShader(rect));

    final rnd = math.Random(seed);
    final star = Paint()..color = Colors.white.withValues(alpha: .55);
    for (var i = 0; i < 26; i++) {
      canvas.drawCircle(Offset(rnd.nextDouble() * w, rnd.nextDouble() * h * .45),
          rnd.nextDouble() * 1.2 + .3, star);
    }

    final c = Offset(w * (.55 + .25 * ((seed % 3) / 2)), h * .42);
    canvas.drawCircle(
        c,
        h * .3,
        Paint()
          ..shader = RadialGradient(colors: [
            sun.withValues(alpha: .55),
            sun.withValues(alpha: 0)
          ]).createShader(Rect.fromCircle(center: c, radius: h * .3)));
    canvas.drawCircle(c, h * .12, Paint()..color = sun);

    for (var i = 0; i < 4; i++) {
      _cloud(canvas, size, i);
    }

    switch (style) {
      case SceneStyle.mountains:
        _ridge(canvas, size, h * .78, h * .45, 5, seed * 1.3,
            Color.lerp(skyBottom, Colors.black, .35)!);
        _ridge(canvas, size, h * .92, h * .35, 7, seed * 2.1,
            Color.lerp(skyBottom, Colors.black, .65)!);
      case SceneStyle.sea:
        _sea(canvas, size, c);
      case SceneStyle.city:
        _city(canvas, size);
    }
  }

  void _cloud(Canvas canvas, Size s, int i) {
    final x = ((i * .31 + t * (1 + i)) % 1.0) * (s.width + 200) - 100;
    final y = s.height * (.12 + .13 * i);
    final r = 14.0 + i * 4;
    final p = Paint()..color = Colors.white.withValues(alpha: .14 + .04 * i);
    canvas.drawCircle(Offset(x, y), r, p);
    canvas.drawCircle(Offset(x + r * 1.1, y - r * .4), r * 1.2, p);
    canvas.drawCircle(Offset(x + r * 2.3, y), r, p);
  }

  void _ridge(Canvas canvas, Size s, double base, double amp, double freq,
      double phase, Color col) {
    final p = Path()..moveTo(0, s.height);
    for (double x = 0; x <= s.width; x += 4) {
      final u = x / s.width * freq;
      final v = (.55 * math.sin(u + phase) + .3 * math.sin(u * 2.3 + phase * 1.7) + .85) / 1.7;
      p.lineTo(x, base - amp * v);
    }
    p.lineTo(s.width, s.height);
    p.close();
    canvas.drawPath(p, Paint()..color = col);
  }

  void _sea(Canvas canvas, Size s, Offset sunC) {
    final horizon = s.height * .64;
    final seaRect = Rect.fromLTRB(0, horizon, s.width, s.height);
    canvas.drawRect(
        seaRect,
        Paint()
          ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color.lerp(skyBottom, Colors.black, .25)!, Color.lerp(skyTop, Colors.black, .6)!])
              .createShader(seaRect));
    canvas.drawRect(
        Rect.fromLTRB(sunC.dx - s.height * .06, horizon, sunC.dx + s.height * .06, s.height),
        Paint()..color = sun.withValues(alpha: .22));
    for (var k = 0; k < 3; k++) {
      final p = Path()..moveTo(0, s.height);
      for (double x = 0; x <= s.width; x += 4) {
        p.lineTo(x, horizon + (k + 1) * s.height * .09 + 4 * math.sin(x / 30 + t * 2 * math.pi * (k + 1) + k));
      }
      p.lineTo(s.width, s.height);
      canvas.drawPath(p, Paint()..color = Colors.white.withValues(alpha: .07));
    }
  }

  void _city(Canvas canvas, Size s) {
    final r = math.Random(seed * 7);
    for (var layer = 0; layer < 2; layer++) {
      var x = -10.0;
      final col = Color.lerp(skyBottom, Colors.black, layer == 0 ? .45 : .78)!;
      while (x < s.width) {
        final bw = 18 + r.nextDouble() * 26;
        final bh = s.height * (.18 + r.nextDouble() * .28) * (layer == 0 ? 1.25 : .85);
        canvas.drawRect(Rect.fromLTWH(x, s.height - bh, bw, bh), Paint()..color = col);
        if (layer == 1) {
          for (double wy = s.height - bh + 8; wy < s.height - 6; wy += 11) {
            for (double wx = x + 5; wx < x + bw - 5; wx += 8) {
              if (r.nextDouble() > .55) {
                canvas.drawRect(Rect.fromLTWH(wx, wy, 3, 4), Paint()..color = sun.withValues(alpha: .8));
              }
            }
          }
        }
        x += bw + 2;
      }
    }
  }

  @override
  bool shouldRepaint(SceneryPainter old) => old.t != t || old.style != style;
}
