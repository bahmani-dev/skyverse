import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme.dart';
import 'home_screen.dart';

/// A plane flies bottom-left -> top-right and drags coloured fabric
/// across the screen behind it. The last layer matches the home background.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3600));

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(_next);
  }

  void _next() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: Duration.zero,
      pageBuilder: (_, __, ___) => const HomeScreen(),
    ));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          final size = MediaQuery.of(context).size;
          final d = math.sqrt(size.width * size.width + size.height * size.height);
          double ease(double a, double b) => Curves.easeInOutCubic
              .transform(((t - a) / (b - a)).clamp(0.0, 1.0).toDouble());
          final p = [ease(.22, .80), ease(.30, .88), ease(.38, 1.0)];
          final logo = Curves.easeOut.transform((t / .25).clamp(0.0, 1.0).toDouble());

          // plane rides just ahead of the first fabric layer's front edge
          final planeX = (-d / 2 - 90) + (d + 180) * p[0] + 60;
          final dx = planeX * math.cos(math.pi / 4);
          final dy = -planeX * math.sin(math.pi / 4);

          return Stack(children: [
            Center(
              child: Opacity(
                opacity: logo,
                child: Transform.scale(
                  scale: .9 + .1 * logo,
                  child: const Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.flight_takeoff_rounded, size: 64, color: AppColors.coral),
                    SizedBox(height: 12),
                    Text('SkyVerse',
                        style: TextStyle(fontSize: 44, fontWeight: FontWeight.w800, color: AppColors.navy, letterSpacing: -1)),
                    Text('fly through art', style: TextStyle(fontSize: 16, color: AppColors.navy)),
                  ]),
                ),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _FabricPainter(
                  progress: p,
                  colors: const [AppColors.coral, AppColors.violet, AppColors.navy],
                  d: d,
                  phase: t * 12,
                ),
              ),
            ),
            Positioned(
              left: size.width / 2 + dx - 30,
              top: size.height / 2 + dy - 30,
              child: Transform.rotate(
                angle: math.pi / 4, // Icons.flight points up; turn it to up-right
                child: const Icon(Icons.flight, size: 60, color: AppColors.navy),
              ),
            ),
          ]);
        },
      ),
    );
  }
}

class _FabricPainter extends CustomPainter {
  _FabricPainter({required this.progress, required this.colors, required this.d, required this.phase});
  final List<double> progress;
  final List<Color> colors;
  final double d, phase;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-math.pi / 4); // +x now points to the top-right of the screen
    final top = -d / 2 - 20, bottom = d / 2 + 20;

    for (var i = 0; i < progress.length; i++) {
      final p = progress[i];
      if (p <= 0) continue;
      final front = (-d / 2 - 90) + (d + 180) * p;
      final amp = 38 * math.sin(math.pi * p); // ripples calm down at the end
      final path = Path()..moveTo(-d, top);
      for (double y = top; y <= bottom; y += 6) {
        path.lineTo(front + amp * math.sin(y / 70 + phase * (1 + i * .4) + i), y);
      }
      path.lineTo(-d, bottom);
      path.close();
      final c = colors[i];
      canvas.drawPath(
          path,
          Paint()
            ..shader = LinearGradient(
              colors: [c, c, Color.lerp(c, Colors.white, .28)!],
              stops: const [0, .8, 1],
            ).createShader(Rect.fromLTRB(front - 300, top, front + amp + 1, bottom)));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FabricPainter old) => true;
}
