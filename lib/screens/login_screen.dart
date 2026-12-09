import 'dart:math' as math;
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import '../auth.dart';
import '../theme.dart';

/// Slides up with a fade. Pops `true` on successful login.
Route<bool> loginRoute() => PageRouteBuilder<bool>(
      transitionDuration: const Duration(milliseconds: 750),
      reverseTransitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (_, __, ___) => const LoginScreen(),
      transitionsBuilder: (_, a, __, child) {
        final curved = CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeIn);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, .25), end: Offset.zero).animate(curved),
            child: child,
          ),
        );
      },
    );

enum _Btn { idle, loading, done }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  late final AnimationController _bg =
      AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();
  late final AnimationController _in =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _hide = true;
  _Btn _btn = _Btn.idle;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _in.forward();
    });
  }

  @override
  void dispose() {
    _bg.dispose();
    _in.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() => _btn = _Btn.loading);
    await Future.delayed(const Duration(milliseconds: 1400)); // fake network call
    if (!mounted) return;
    setState(() => _btn = _Btn.done);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    AuthState.email = _email.text;
    AuthState.loggedIn.value = true;
    Navigator.of(context).pop(true);
  }

  Widget _stagger(int i, Widget child) {
    final start = .15 + i * .13;
    final a = _in.drive(CurveTween(curve: Interval(start, math.min(1.0, start + .4), curve: Curves.easeOutCubic)));
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: a.drive(Tween(begin: const Offset(0, .35), end: Offset.zero)),
        child: child,
      ),
    );
  }

  InputDecoration _dec(String label, IconData icon, {Widget? suffix}) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white.withValues(alpha: .08),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(child: AnimatedBuilder(animation: _bg, builder: (ctx, _) => _background(ctx))),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
              _orbit(),
              _stagger(0, const Column(children: [
                Text('Welcome aboard', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1)),
                SizedBox(height: 6),
                Text('Sign in to book your next escape.', style: TextStyle(color: Colors.white70)),
              ])),
              const SizedBox(height: 24),
              _stagger(1, _glassCard()),
              const SizedBox(height: 16),
              _stagger(4, const Text('Demo: any email + a 4+ character password',
                  style: TextStyle(color: Colors.white38, fontSize: 12))),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _glassCard() => ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: Colors.white.withValues(alpha: .18)),
            ),
            child: Form(
              key: _form,
              child: Column(children: [
                _stagger(2, TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _dec('Email', Icons.alternate_email_rounded),
                  validator: (v) => (v ?? '').contains('@') ? null : 'Enter a valid email',
                )),
                const SizedBox(height: 14),
                _stagger(3, TextFormField(
                  controller: _pass,
                  obscureText: _hide,
                  decoration: _dec('Password', Icons.lock_rounded,
                      suffix: IconButton(
                        icon: Icon(_hide ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                        onPressed: () => setState(() => _hide = !_hide),
                      )),
                  validator: (v) => (v ?? '').length >= 4 ? null : 'At least 4 characters',
                )),
                const SizedBox(height: 22),
                _stagger(4, _button()),
              ]),
            ),
          ),
        ),
      );

  Widget _button() => LayoutBuilder(builder: (ctx, box) {
        final idle = _btn == _Btn.idle;
        return Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeInOutCubic,
            width: idle ? box.maxWidth : 58,
            height: 58,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(29),
              gradient: LinearGradient(
                colors: _btn == _Btn.done
                    ? const [AppColors.mint, Color(0xFF1FB89A)]
                    : const [AppColors.coral, AppColors.violet],
              ),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(29),
                onTap: idle ? _submit : null,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: switch (_btn) {
                      _Btn.idle => const Text('Sign in & board',
                          key: ValueKey('t'),
                          softWrap: false,
                          overflow: TextOverflow.clip,
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      _Btn.loading => const SizedBox(
                          key: ValueKey('l'),
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white)),
                      _Btn.done => const Icon(Icons.check_rounded, key: ValueKey('d'), size: 30, color: AppColors.navy),
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      });

  Widget _background(BuildContext ctx) {
    final s = MediaQuery.of(ctx).size;
    final t = _bg.value * 2 * math.pi;
    Widget blob(Color c, double x, double y, double r) => Positioned(
          left: x - r,
          top: y - r,
          child: Container(
            width: r * 2,
            height: r * 2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [c.withValues(alpha: .55), c.withValues(alpha: 0)]),
            ),
          ),
        );
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.navy, Color(0xFF1B1146)],
        ),
      ),
      child: Stack(children: [
        blob(AppColors.violet, s.width * .2 + 60 * math.cos(t), s.height * .2 + 80 * math.sin(t), 220),
        blob(AppColors.coral, s.width * .9 + 50 * math.sin(t), s.height * .55 + 60 * math.cos(t), 240),
        blob(AppColors.mint, s.width * .3 + 70 * math.cos(t + 2), s.height * .9 + 50 * math.sin(t), 200),
      ]),
    );
  }

  /// A plane orbiting a glowing globe; it slips behind the globe on the far side.
  Widget _orbit() => SizedBox(
        height: 200,
        child: AnimatedBuilder(
          animation: _bg,
          builder: (ctx, _) {
            final w = MediaQuery.of(ctx).size.width - 48;
            final th = _bg.value * 2 * math.pi * 2;
            const ry = 56.0;
            final rx = w * .38, cx = w / 2, cy = 100.0;
            final x = cx + rx * math.cos(th), y = cy + ry * math.sin(th);
            final ang = math.atan2(ry * math.cos(th), -rx * math.sin(th));
            final plane = Positioned(
              left: x - 16,
              top: y - 16,
              child: Transform.rotate(
                angle: ang + math.pi / 2,
                child: const Icon(Icons.flight, size: 32, color: Colors.white),
              ),
            );
            final globe = Positioned(
              left: cx - 44,
              top: cy - 44,
              child: Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [AppColors.mint, AppColors.violet]),
                  boxShadow: [BoxShadow(color: Color(0x667C5CFF), blurRadius: 40, spreadRadius: 6)],
                ),
                child: const Icon(Icons.public_rounded, size: 52, color: Colors.white70),
              ),
            );
            final behind = math.sin(th) < 0;
            return Stack(children: [
              CustomPaint(size: Size(w, 200), painter: _OrbitPainter(rx, ry, Offset(cx, cy))),
              if (behind) plane,
              globe,
              if (!behind) plane,
            ]);
          },
        ),
      );
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter(this.rx, this.ry, this.c);
  final double rx, ry;
  final Offset c;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withValues(alpha: .3);
    for (var i = 0; i < 64; i++) {
      final a = i / 64 * 2 * math.pi;
      canvas.drawCircle(Offset(c.dx + rx * math.cos(a), c.dy + ry * math.sin(a)), 1.4, p);
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter old) => false;
}
