import 'package:flutter/material.dart';
import '../data/destinations.dart';
import '../theme.dart';
import 'scenery.dart';

class DestinationCard extends StatelessWidget {
  const DestinationCard({
    super.key,
    required this.d,
    required this.ambient,
    required this.index,
    required this.onBook,
  });
  final Destination d;
  final Animation<double> ambient;
  final int index;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 550 + index.clamp(0, 4) * 140),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 60 * (1 - v)), child: child),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: SizedBox(
            height: 230,
            child: Stack(fit: StackFit.expand, children: [
              AnimatedBuilder(
                animation: ambient,
                builder: (_, __) => CustomPaint(
                  painter: SceneryPainter(
                    style: d.style,
                    skyTop: d.skyTop,
                    skyBottom: d.skyBottom,
                    sun: d.sun,
                    t: ambient.value,
                    seed: d.seed,
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(0, -.1),
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0xCC000000)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      _pill(Icons.schedule_rounded, '${d.days} days'),
                      _pill(Icons.payments_rounded, 'from \$${d.price}'),
                    ]),
                    Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(d.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
                          const SizedBox(height: 2),
                          Row(children: [
                            const Icon(Icons.star_rounded, size: 18, color: AppColors.sun),
                            const SizedBox(width: 4),
                            Text('${d.rating} · ${d.country}', style: const TextStyle(color: Colors.white70)),
                          ]),
                        ]),
                      ),
                      FilledButton(
                        onPressed: onBook,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.navy,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        ),
                        child: const Row(mainAxisSize: MainAxisSize.min, children: [
                          Text('Book', style: TextStyle(fontWeight: FontWeight.w700)),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward_rounded, size: 18),
                        ]),
                      ),
                    ]),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _pill(IconData icon, String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
      );
}
