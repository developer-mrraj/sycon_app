import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'login_screen.dart';

/// Matches the exact animation choreography from SYCON_AGRO_UI's
/// `national_splash_screen_custom_farm_background/code.html`:
/// - Ambient sunrise radial glow
/// - 5 floating sunlight / water-mist particles (`floatParticle`)
/// - 5 staggered `fadeInUp` (22px -> 0, cubic-bezier(0.16, 1, 0.3, 1)) entrances
/// - Eased red-gradient spinner ring with pulsing `softGlow`
/// - Pulsing `Loading...` label
class SplashScreen extends StatefulWidget {
  final Duration duration;

  const SplashScreen({
    super.key,
    this.duration = const Duration(milliseconds: 2400),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  Timer? _navTimer;
  bool _navigated = false;

  late final AnimationController _introController;
  late final AnimationController _spinController;
  late final AnimationController _glowController;
  late final AnimationController _particleController;

  // Staggered animations matching .animate-in-1 .. .animate-in-5
  static const _entranceCurve = Cubic(0.16, 1.0, 0.3, 1.0);
  late final Animation<double> _anim1; // Logo card
  late final Animation<double> _anim2; // Brand name & app title
  late final Animation<double> _anim3; // Red divider
  late final Animation<double> _anim4; // Subtitle
  late final Animation<double> _anim5; // Spinner & Loading...

  late final Animation<double> _spinAnim;

  @override
  void initState() {
    super.initState();

    // Total staggered timeline: 0.75s max delay + 0.80s duration = 1.55s
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..forward();

    _anim1 = _stagger(0.15 / 1.60, 0.95 / 1.60);
    _anim2 = _stagger(0.30 / 1.60, 1.10 / 1.60);
    _anim3 = _stagger(0.45 / 1.60, 1.25 / 1.60);
    _anim4 = _stagger(0.60 / 1.60, 1.40 / 1.60);
    _anim5 = _stagger(0.75 / 1.60, 1.55 / 1.60);

    // Spinner rotation: 1.1s cubic-bezier(0.5, 0.1, 0.4, 0.9)
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
    _spinAnim = CurvedAnimation(
      parent: _spinController,
      curve: const Cubic(0.5, 0.1, 0.4, 0.9),
    );

    // Soft glow & Loading... pulse: 2.4s ease-in-out
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    // Ambient floating particles: 3.5s loop
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    )..repeat();

    _navTimer = Timer(widget.duration, _goToLogin);
  }

  Animation<double> _stagger(double begin, double end) {
    return CurvedAnimation(
      parent: _introController,
      curve: Interval(begin, end, curve: _entranceCurve),
    );
  }

  void _goToLogin() {
    if (_navigated || !mounted) return;
    _navigated = true;
    _navTimer?.cancel();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => const LoginScreen(),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 420),
      ),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _introController.dispose();
    _spinController.dispose();
    _glowController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  Widget _fadeInUp(Animation<double> anim, Widget child) {
    return AnimatedBuilder(
      animation: anim,
      builder: (_, c) {
        final v = anim.value.clamp(0.0, 1.0);
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, 22.0 * (1.0 - v)),
            child: c,
          ),
        );
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _goToLogin,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Scenic agricultural pump background photo (downsampled for instant decode)
            Image.asset(
              'assets/images/farm_bg.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,
              cacheWidth: 960,
              gaplessPlayback: true,
            ),

            // Gradient overlay matching `.hero-gradient-overlay`
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.20, 0.36, 0.50, 0.75, 1.0],
                  colors: [
                    Colors.white.withValues(alpha: 0.92),
                    Colors.white.withValues(alpha: 0.82),
                    Colors.white.withValues(alpha: 0.45),
                    Colors.white.withValues(alpha: 0.05),
                    Colors.black.withValues(alpha: 0.10),
                    Colors.black.withValues(alpha: 0.65),
                  ],
                ),
              ),
            ),

            // Subtle top sunrise radiance glow (`.ambient-sun-glow`)
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0.0, -0.64),
                    radius: 0.9,
                    colors: [
                      Color(0x99FFF0D2),
                      Color(0x40FFDCA0),
                      Color(0x00FFDCA0),
                    ],
                    stops: [0.0, 0.35, 0.70],
                  ),
                ),
              ),
            ),

            // 5 Floating sunlight / water-mist particles (isolated repaint boundary)
            RepaintBoundary(
              child: IgnorePointer(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const specs = <(double, double, double, double)>[
                      // (leftFrac, topFrac, size, phaseDelayFrac)
                      (0.62, 0.58, 8.0, 0.2 / 3.5),
                      (0.54, 0.65, 12.0, 1.1 / 3.5),
                      (0.70, 0.60, 6.0, 1.8 / 3.5),
                      (0.48, 0.72, 8.0, 2.3 / 3.5),
                      (0.65, 0.52, 10.0, 0.7 / 3.5),
                    ];
                    return AnimatedBuilder(
                      animation: _particleController,
                      builder: (_, _) {
                        return Stack(
                          children: specs.map((s) {
                            final t = (_particleController.value + s.$4) % 1.0;
                            final dy = -40.0 * t;
                            final scale = t < 0.5
                                ? 0.9 + (0.2 * (t / 0.5))
                                : 1.1 - (0.2 * ((t - 0.5) / 0.5));
                            final opacity = t < 0.5
                                ? 0.2 + (0.55 * (t / 0.5))
                                : 0.75 * (1.0 - ((t - 0.5) / 0.5));
                            return Positioned(
                              left: constraints.maxWidth * s.$1,
                              top: constraints.maxHeight * s.$2 + dy,
                              child: Opacity(
                                opacity: opacity.clamp(0.0, 1.0),
                                child: Transform.scale(
                                  scale: scale,
                                  child: Container(
                                    width: s.$3,
                                    height: s.$3,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          Color(0xE6FFFFFF),
                                          Color(0x00FFFFFF),
                                        ],
                                        stops: [0.0, 0.70],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    );
                  },
                ),
              ),
            ),

            // Staggered Branding Content (Top) & Loader (Bottom)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top Branding Block
                    Padding(
                      padding: const EdgeInsets.only(top: 52),
                      child: Column(
                        children: [
                          // .animate-in-1: Logo card
                          _fadeInUp(
                            _anim1,
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 16),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.95),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.14),
                                    blurRadius: 28,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Image.asset(
                                'assets/images/sycon-logo.png',
                                width: 158,
                                fit: BoxFit.contain,
                                cacheWidth: 380,
                                gaplessPlayback: true,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // .animate-in-2: Brand name & app title
                          _fadeInUp(
                            _anim2,
                            const Column(
                              children: [
                                Text(
                                  'SYCON AGRO CONTROLS',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.0,
                                    color: Color(0xFFD91D24),
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Smart Motor Control\n& Monitoring Application',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    height: 1.25,
                                    letterSpacing: -0.3,
                                    color: Color(0xFF0D2040),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // .animate-in-3: Red gradient accent divider
                          _fadeInUp(
                            _anim3,
                            Container(
                              width: 44,
                              height: 3,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFD91D24),
                                    Color(0xFFF02D35),
                                    Color(0xFFD91D24),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(999),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFD91D24)
                                        .withValues(alpha: 0.25),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // .animate-in-4: Subtitle
                          _fadeInUp(
                            _anim4,
                            const Text(
                              'Powering Agriculture, Simplifying Control',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF4B586E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // .animate-in-5: Bottom Gradient Spinner with softGlow & pulsing Loading...
                    Padding(
                      padding: const EdgeInsets.only(bottom: 40),
                      child: _fadeInUp(
                        _anim5,
                        RepaintBoundary(
                          child: Column(
                            children: [
                              AnimatedBuilder(
                                animation: _glowController,
                                builder: (_, child) {
                                  final g = _glowController.value;
                                  return Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFFD91D24)
                                              .withValues(
                                                  alpha: 0.35 + (g * 0.35)),
                                          blurRadius: 8 + (g * 12),
                                          spreadRadius: g * 1.5,
                                        ),
                                      ],
                                    ),
                                    child: child,
                                  );
                                },
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.4),
                                          width: 3.5,
                                        ),
                                      ),
                                    ),
                                    AnimatedBuilder(
                                      animation: _spinAnim,
                                      builder: (_, _) => Transform.rotate(
                                        angle: _spinAnim.value * 2 * math.pi,
                                        child: CustomPaint(
                                          size: const Size(48, 48),
                                          painter: _SpinnerArcPainter(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              AnimatedBuilder(
                                animation: _glowController,
                                builder: (_, child) => Opacity(
                                  opacity: 0.65 + (_glowController.value * 0.35),
                                  child: child,
                                ),
                                child: Text(
                                  'Loading...',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 0.4,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.85),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpinnerArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(2, 2, size.width - 4, size.height - 4);
    final paint = Paint()
      ..strokeWidth = 3.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..shader = const SweepGradient(
        colors: [
          Color(0x00D91D24),
          Color(0x99E5232B),
          AppColors.primary,
        ],
      ).createShader(rect);

    canvas.drawArc(rect, -math.pi / 2, math.pi * 1.45, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
