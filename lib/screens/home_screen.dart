import 'dart:math' as math;
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import '../auth.dart';
import '../data/destinations.dart';
import '../theme.dart';
import '../widgets/destination_card.dart';
import '../widgets/scenery.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _ambient =
      AnimationController(vsync: this, duration: const Duration(seconds: 30))..repeat();
  late final AnimationController _intro =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..forward();
  String _query = '';
  SceneStyle? _filter;

  @override
  void dispose() {
    _ambient.dispose();
    _intro.dispose();
    super.dispose();
  }

  List<Destination> get _items => destinations
      .where((d) =>
          (_filter == null || d.style == _filter) &&
          ('${d.name} ${d.country}').toLowerCase().contains(_query.toLowerCase()))
      .toList();

  Widget _rise(double start, Widget child) {
    final a = _intro.drive(CurveTween(
        curve: Interval(start, math.min(1.0, start + .5), curve: Curves.easeOutCubic)));
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: a.drive(Tween(begin: const Offset(0, .3), end: Offset.zero)),
        child: child,
      ),
    );
  }

  Future<void> _book(Destination d) async {
    if (!AuthState.loggedIn.value) {
      final ok = await Navigator.of(context).push<bool>(loginRoute());
      if (ok != true || !mounted) return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.mint,
        content: Text('✈️  ${d.name} is booked! Pack your bags.',
            style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w700)),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _banner()),
          SliverToBoxAdapter(child: _chips()),
          if (items.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: Text('No journeys found 🌫', style: TextStyle(color: Colors.white54))),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => DestinationCard(
                  key: ValueKey(items[i].name),
                  d: items[i],
                  ambient: _ambient,
                  index: i,
                  onBook: () => _book(items[i]),
                ),
                childCount: items.length,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  Widget _banner() {
    return SizedBox(
      height: 400,
      child: Stack(fit: StackFit.expand, children: [
        AnimatedBuilder(
          animation: _ambient,
          builder: (_, __) => CustomPaint(
            painter: SceneryPainter(
              style: SceneStyle.mountains,
              skyTop: const Color(0xFF1B1146),
              skyBottom: const Color(0xFFFF7E5F),
              sun: AppColors.sun,
              t: _ambient.value,
              seed: 3,
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(0, .2),
              end: Alignment.bottomCenter,
              colors: [Color(0x000B1437), AppColors.navy],
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _ambient,
          builder: (ctx, _) {
            final w = MediaQuery.of(ctx).size.width;
            final p = (_ambient.value * 6) % 1.0; // a lap every 5 seconds
            return Positioned(
              left: -40 + p * (w + 80),
              top: 170 - p * 60,
              child: Transform.rotate(
                angle: math.pi / 2 - .2,
                child: const Icon(Icons.flight, size: 34, color: Colors.white),
              ),
            );
          },
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _rise(0, _searchBar()),
              const Spacer(),
              _rise(.25, const Text('Where to\nnext?',
                  style: TextStyle(fontSize: 44, height: 1, fontWeight: FontWeight.w900, letterSpacing: -1.5))),
              const SizedBox(height: 10),
              _rise(.4, const Text('Escape to places that feel like paintings.',
                  style: TextStyle(color: Colors.white70, fontSize: 15))),
              const SizedBox(height: 28),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _searchBar() => ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white.withValues(alpha: .3)),
            ),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Search Santorini, Tokyo, Alps…',
                prefixIcon: Icon(Icons.search_rounded),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ),
      );

  Widget _chips() {
    final opts = <(String, SceneStyle?)>[
      ('All ✨', null),
      ('Mountains 🏔', SceneStyle.mountains),
      ('Sea 🌊', SceneStyle.sea),
      ('Cities 🌃', SceneStyle.city),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text('Trending journeys', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              for (final o in opts)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(o.$1),
                    selected: _filter == o.$2,
                    selectedColor: AppColors.coral,
                    onSelected: (_) => setState(() => _filter = o.$2),
                  ),
                ),
            ],
          ),
        ),
      ]),
    );
  }
}
