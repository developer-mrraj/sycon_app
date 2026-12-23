import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AnalogClockPicker extends StatelessWidget {
  final int startHour; // 1..12
  final int stopHour; // 1..12
  final bool editingStart;
  final ValueChanged<int> onHourPicked;

  const AnalogClockPicker({
    super.key,
    required this.startHour,
    required this.stopHour,
    required this.editingStart,
    required this.onHourPicked,
  });

  static const double _size = 240;

  void _handleTouch(Offset localPos) {
    const center = Offset(_size / 2, _size / 2);
    final dx = localPos.dx - center.dx;
    final dy = localPos.dy - center.dy;
    // Angle from 12 o'clock clockwise in radians
    var angle = math.atan2(dy, dx) + math.pi / 2;
    if (angle < 0) angle += 2 * math.pi;
    var hour = (angle / (2 * math.pi) * 12).round() % 12;
    if (hour == 0) hour = 12;
    onHourPicked(hour);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (d) => _handleTouch(d.localPosition),
      onPanUpdate: (d) => _handleTouch(d.localPosition),
      onTapDown: (d) => _handleTouch(d.localPosition),
      child: SizedBox(
        width: _size,
        height: _size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Dial background, shaded pie wedge, and hands
            CustomPaint(
              size: const Size(_size, _size),
              painter: _ClockDialPainter(
                startHour: startHour,
                stopHour: stopHour,
              ),
            ),

            // Clickable hour numbers 1..12
            ...List.generate(12, (i) {
              final hour = i + 1;
              final angle = (hour % 12) * (math.pi / 6) - math.pi / 2;
              const radius = 92.0;
              final cx = _size / 2 + radius * math.cos(angle);
              final cy = _size / 2 + radius * math.sin(angle);

              final isStart = hour == startHour;
              final isStop = hour == stopHour;

              return Positioned(
                left: cx - 16,
                top: cy - 16,
                width: 32,
                height: 32,
                child: GestureDetector(
                  onTap: () => onHourPicked(hour),
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: isStart || isStop ? 30 : 26,
                      height: isStart || isStop ? 30 : 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isStart
                            ? AppColors.activeGreen.withValues(alpha: 0.18)
                            : (isStop
                                ? AppColors.warningRed.withValues(alpha: 0.18)
                                : Colors.transparent),
                        border: isStart
                            ? Border.all(
                                color: AppColors.activeGreen, width: 2)
                            : (isStop
                                ? Border.all(
                                    color: AppColors.warningRed, width: 2)
                                : null),
                      ),
                      child: Center(
                        child: Text(
                          '$hour',
                          style: TextStyle(
                            fontSize: isStart || isStop ? 13.5 : 12.5,
                            fontWeight: isStart || isStop
                                ? FontWeight.w900
                                : FontWeight.w700,
                            color: isStart
                                ? AppColors.activeGreenDark
                                : (isStop
                                    ? AppColors.warningDarkRed
                                    : AppColors.headingSlate),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),

            // Center pivot
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.darkSlate,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClockDialPainter extends CustomPainter {
  final int startHour;
  final int stopHour;

  _ClockDialPainter({
    required this.startHour,
    required this.stopHour,
  });

  double _hourToRad(int h) => (h % 12) * (math.pi / 6) - math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width / 2;

    // Dial radial gradient face
    final bgPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Colors.white, Color(0xFFF4F8F6)],
        stops: [0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: outerR));
    canvas.drawCircle(center, outerR - 2, bgPaint);

    // Subtle border ring
    final borderPaint = Paint()
      ..color = AppColors.borderLight
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, outerR - 2, borderPaint);

    // Shaded pie wedge between Start and Stop hands
    final startAngle = _hourToRad(startHour);
    final endAngle = _hourToRad(stopHour);
    var sweep = endAngle - startAngle;
    if (sweep < 0) sweep += 2 * math.pi;

    if (sweep > 0.01) {
      final wedgePaint = Paint()
        ..color = AppColors.activeGreen.withValues(alpha: 0.16)
        ..style = PaintingStyle.fill;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: outerR - 18),
        startAngle,
        sweep,
        true,
        wedgePaint,
      );
    }

    // Subtle tick dots for each hour
    for (int i = 0; i < 12; i++) {
      final a = i * (math.pi / 6) - math.pi / 2;
      final p = Offset(
        center.dx + (outerR - 8) * math.cos(a),
        center.dy + (outerR - 8) * math.sin(a),
      );
      canvas.drawCircle(
        p,
        i % 3 == 0 ? 2.2 : 1.2,
        Paint()..color = AppColors.mutedSlate.withValues(alpha: 0.45),
      );
    }

    // Start hand (Green)
    final startTip = Offset(
      center.dx + 75 * math.cos(startAngle),
      center.dy + 75 * math.sin(startAngle),
    );
    canvas.drawLine(
      center,
      startTip,
      Paint()
        ..color = AppColors.activeGreenDark
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );

    // Stop hand (Red/Rose)
    final stopTip = Offset(
      center.dx + 72 * math.cos(endAngle),
      center.dy + 72 * math.sin(endAngle),
    );
    canvas.drawLine(
      center,
      stopTip,
      Paint()
        ..color = AppColors.warningRed
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ClockDialPainter oldDelegate) =>
      oldDelegate.startHour != startHour || oldDelegate.stopHour != stopHour;
}
