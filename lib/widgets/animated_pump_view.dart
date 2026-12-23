import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Displays the hero motor pump with a live, 60fps animated water-jet effect
/// when [isRunning] is true — zero video download or APK bloat.
///
/// - OFF: calm, desaturated still pump with zero water flow.
/// - ON: smooth ramp-up to full vibrant color, subtle motor hum vibration,
///   pressurized cyan/white parabolic water jet erupting from the top flange,
///   sparkling droplets with gravity arcs, and a soft mist/glow base.
class AnimatedPumpView extends StatefulWidget {
  final bool isRunning;
  final double height;

  const AnimatedPumpView({
    super.key,
    required this.isRunning,
    this.height = 142,
  });

  @override
  State<AnimatedPumpView> createState() => _AnimatedPumpViewState();
}

class _AnimatedPumpViewState extends State<AnimatedPumpView>
    with TickerProviderStateMixin {
  late final AnimationController _flowController;
  late final AnimationController _powerRampController;

  @override
  void initState() {
    super.initState();
    _flowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _powerRampController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
      value: widget.isRunning ? 1.0 : 0.0,
    );
    if (widget.isRunning) {
      _flowController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedPumpView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isRunning != widget.isRunning) {
      if (widget.isRunning) {
        if (!_flowController.isAnimating) {
          _flowController.repeat();
        }
        _powerRampController.forward();
      } else {
        _powerRampController.reverse().whenComplete(() {
          if (mounted && !widget.isRunning) {
            _flowController.stop();
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _flowController.dispose();
    _powerRampController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        height: widget.height,
        child: AnimatedBuilder(
          animation: Listenable.merge([_flowController, _powerRampController]),
          builder: (context, _) {
            final intensity =
                Curves.easeOutCubic.transform(_powerRampController.value);
            final phase = _flowController.value;

            // Subtle high-frequency mechanical motor hum vibration when running
            final vibeX = intensity > 0.05
                ? math.sin(phase * 2 * math.pi * 12) * 0.65 * intensity
                : 0.0;
            final vibeY = intensity > 0.05
                ? math.cos(phase * 2 * math.pi * 10) * 0.35 * intensity
                : 0.0;

            return Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                // Subtle cool cyan/emerald running shadow under the baseplate
                if (intensity > 0.01)
                  Positioned(
                    left: 14,
                    right: 10,
                    bottom: 8,
                    height: 18,
                    child: Opacity(
                      opacity: (0.28 * intensity).clamp(0.0, 1.0),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          gradient: const RadialGradient(
                            colors: [
                              Color(0xFF0EA5E9),
                              Color(0x3310B981),
                              Color(0x0010B981),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                // Pump Image (vibrant when ON, calm desaturated grey when OFF)
                Transform.translate(
                  offset: Offset(vibeX, vibeY),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 350),
                    opacity: 0.72 + (0.28 * intensity),
                    child: ColorFiltered(
                      colorFilter: ColorFilter.matrix(
                        _lerpSaturationMatrix(intensity),
                      ),
                      child: Image.asset(
                        'assets/images/hero_pump_water_splash.png',
                        fit: BoxFit.contain,
                        cacheWidth: 560,
                        gaplessPlayback: true,
                      ),
                    ),
                  ),
                ),

                // Animated Water Jet & Flying Droplets Overlay (only when ON/ramping)
                if (intensity > 0.01)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _WaterJetPainter(
                          phase: phase,
                          intensity: intensity,
                        ),
                      ),
                    ),
                  ),

                // Compact live "FLOWING" chip on top-left when ON
                if (intensity > 0.25)
                  Positioned(
                    left: 0,
                    top: 2,
                    child: Opacity(
                      opacity: ((intensity - 0.25) / 0.75).clamp(0.0, 1.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: const Color(0xFF7DD3FC),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 5.5,
                              height: 5.5,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF0284C7),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.water_drop_rounded,
                              size: 10,
                              color: AppColors.infoBlue,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Smoothly interpolates between muted desaturated grey (0.0) and natural color (1.0).
  static List<double> _lerpSaturationMatrix(double t) {
    final s = t.clamp(0.0, 1.0);
    final inv = 1.0 - s;
    const r = 0.299;
    const g = 0.587;
    const b = 0.114;
    return <double>[
      r * inv + s, g * inv, b * inv, 0, 0,
      r * inv, g * inv + s, b * inv, 0, 0,
      r * inv, g * inv, b * inv + s, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }
}

class _WaterJetPainter extends CustomPainter {
  final double phase;
  final double intensity;

  _WaterJetPainter({
    required this.phase,
    required this.intensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Measured outlet positions for `hero_pump_water_splash.png` (BoxFit.contain)
    // Image aspect ratio is ~1.54:1; compute rendered rect to stay aligned across phones.
    const double imgAspect = 1.54;
    final double viewAspect = w / h;
    double rw, rh, ox, oy;
    if (viewAspect > imgAspect) {
      rh = h;
      rw = rh * imgAspect;
      ox = (w - rw) / 2;
      oy = 0;
    } else {
      rw = w;
      rh = rw / imgAspect;
      ox = 0;
      oy = (h - rh) / 2;
    }

    // Top vertical discharge flange (shoots water upward & arcs right)
    final topNozzle = Offset(ox + rw * 0.635, oy + rh * 0.23);

    // Subtle soft mist plume right at the top nozzle
    final mistRadius = (13.0 + math.sin(phase * 2 * math.pi) * 2.5) * intensity;
    final mistPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.72 * intensity),
          const Color(0xFF38BDF8).withValues(alpha: 0.35 * intensity),
          const Color(0x0038BDF8),
        ],
      ).createShader(Rect.fromCircle(center: topNozzle, radius: mistRadius));
    canvas.drawCircle(topNozzle, mistRadius, mistPaint);

    // Primary pressurized parabolic water stream (3 layered ribbons for realistic depth)
    _drawWaterArc(
      canvas: canvas,
      start: topNozzle,
      dx: rw * 0.34 * intensity,
      rise: -rh * 0.26 * intensity,
      drop: rh * 0.38 * intensity,
      strokeWidth: 7.5 * intensity,
      color: const Color(0xFF0284C7).withValues(alpha: 0.55 * intensity),
      phase: phase,
      wobble: 2.2,
    );
    _drawWaterArc(
      canvas: canvas,
      start: Offset(topNozzle.dx + 1.5, topNozzle.dy - 1),
      dx: rw * 0.31 * intensity,
      rise: -rh * 0.24 * intensity,
      drop: rh * 0.34 * intensity,
      strokeWidth: 4.5 * intensity,
      color: const Color(0xFF38BDF8).withValues(alpha: 0.75 * intensity),
      phase: (phase + 0.35) % 1.0,
      wobble: 1.8,
    );
    _drawWaterArc(
      canvas: canvas,
      start: Offset(topNozzle.dx + 0.5, topNozzle.dy - 1.5),
      dx: rw * 0.28 * intensity,
      rise: -rh * 0.22 * intensity,
      drop: rh * 0.27 * intensity,
      strokeWidth: 2.2 * intensity,
      color: Colors.white.withValues(alpha: 0.90 * intensity),
      phase: (phase + 0.65) % 1.0,
      wobble: 1.2,
    );

    // Secondary front nozzle shimmer stream (discharges rightwards from flange)
    final frontNozzle = Offset(ox + rw * 0.68, oy + rh * 0.54);
    _drawWaterArc(
      canvas: canvas,
      start: frontNozzle,
      dx: rw * 0.24 * intensity,
      rise: -rh * 0.08 * intensity,
      drop: rh * 0.22 * intensity,
      strokeWidth: 4.2 * intensity,
      color: const Color(0xFF38BDF8).withValues(alpha: 0.50 * intensity),
      phase: (phase + 0.2) % 1.0,
      wobble: 1.4,
    );

    // 26 animated sparkling water droplets flying out of both nozzles
    final dropPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 26; i++) {
      final isFront = i >= 18;
      final seed = i * 0.381966; // golden ratio scatter
      final t = (phase + seed) % 1.0;

      final origin = isFront ? frontNozzle : topNozzle;
      final spreadX = (isFront ? 0.14 : 0.18) + ((i % 7) * 0.036);
      final vx = rw * spreadX * intensity;
      final vy = (isFront ? -rh * 0.11 : -rh * 0.30) *
          (0.85 + ((i % 4) * 0.1)) *
          intensity;
      final gravity = rh * (isFront ? 0.42 : 0.78) * intensity;

      final px = origin.dx + vx * t;
      final py = origin.dy + vy * t + 0.5 * gravity * t * t;
      final fade = (1.0 - t).clamp(0.0, 1.0) * intensity;
      final radius = (isFront ? 1.4 : 1.7) + ((i % 3) * 0.65);

      dropPaint.color = (i % 3 == 0
              ? Colors.white
              : (i % 2 == 0
                  ? const Color(0xFF7DD3FC)
                  : const Color(0xFF0EA5E9)))
          .withValues(alpha: 0.85 * fade);

      canvas.drawCircle(Offset(px, py), radius, dropPaint);
    }

    // Gentle expanding ground ripple arc on bottom right where jet lands
    final landCenter = Offset(ox + rw * 0.90, oy + rh * 0.78);
    final rippleR = (6.0 + (phase * 18.0)) * intensity;
    final ripplePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = const Color(0xFF38BDF8)
          .withValues(alpha: (1.0 - phase) * 0.45 * intensity);
    canvas.drawOval(
      Rect.fromCenter(center: landCenter, width: rippleR * 1.9, height: rippleR * 0.65),
      ripplePaint,
    );
  }

  void _drawWaterArc({
    required Canvas canvas,
    required Offset start,
    required double dx,
    required double rise,
    required double drop,
    required double strokeWidth,
    required Color color,
    required double phase,
    required double wobble,
  }) {
    final waveOffset = math.sin(phase * 2 * math.pi) * wobble;
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(
        start.dx + dx * 0.25,
        start.dy + rise + waveOffset,
        start.dx + dx * 0.70,
        start.dy + rise * 0.35 - waveOffset,
        start.dx + dx,
        start.dy + drop,
      );

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WaterJetPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.intensity != intensity;
}
