import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AnalogClockPicker extends StatelessWidget {
  final int hour; // 1..12
  final int minute; // 0..59
  final bool editingStart;
  final bool editingMinute;
  final ValueChanged<int> onHourPicked;
  final ValueChanged<int> onMinutePicked;

  const AnalogClockPicker({
    super.key,
    required this.hour,
    required this.minute,
    required this.editingStart,
    this.editingMinute = false,
    required this.onHourPicked,
    required this.onMinutePicked,
  });

  static const double _size = 256;

  void _handleTouch(Offset localPos) {
    const center = Offset(_size / 2, _size / 2);
    final dx = localPos.dx - center.dx;
    final dy = localPos.dy - center.dy;
    var angle = math.atan2(dy, dx) + math.pi / 2;
    if (angle < 0) angle += 2 * math.pi;

    if (editingMinute) {
      final picked = (angle / (2 * math.pi) * 60).round() % 60;
      onMinutePicked(picked);
    } else {
      var picked = (angle / (2 * math.pi) * 12).round() % 12;
      if (picked == 0) picked = 12;
      onHourPicked(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accentColor =
        editingStart ? AppColors.activeGreenDark : AppColors.warningDarkRed;
    final accentSoft =
        editingStart ? AppColors.activeGreenSoft : AppColors.warningLight;

    return GestureDetector(
      onPanStart: (d) => _handleTouch(d.localPosition),
      onPanUpdate: (d) => _handleTouch(d.localPosition),
      onTapDown: (d) => _handleTouch(d.localPosition),
      child: Container(
        width: _size,
        height: _size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0D2B52).withValues(alpha: 0.10),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.9),
              blurRadius: 6,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Standard Aesthetic Watch Face + 2 Hands (Hour & Minute)
            CustomPaint(
              size: const Size(_size, _size),
              painter: _WatchDialPainter(
                hour: hour,
                minute: minute,
                accentColor: accentColor,
                editingMinute: editingMinute,
              ),
            ),

            // Dial Numbers (1..12 in Hour mode, 00..55 in Minute mode)
            ...List.generate(12, (i) {
              final angle = (i % 12) * (math.pi / 6) - math.pi / 2;
              const radius = 92.0;
              final cx = _size / 2 + radius * math.cos(angle);
              final cy = _size / 2 + radius * math.sin(angle);

              final bool isSelected;
              final String label;
              final VoidCallback onTap;

              if (editingMinute) {
                final minVal = i * 5;
                isSelected = (minute - minVal).abs() <= 2 ||
                    (minVal == 0 && minute >= 58);
                label = minVal.toString().padLeft(2, '0');
                onTap = () => onMinutePicked(minVal);
              } else {
                final hVal = i == 0 ? 12 : i;
                isSelected = hVal == hour;
                label = '$hVal';
                onTap = () => onHourPicked(hVal);
              }

              return Positioned(
                left: cx - 17,
                top: cy - 17,
                width: 34,
                height: 34,
                child: GestureDetector(
                  onTap: onTap,
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: isSelected ? 32 : 28,
                      height: isSelected ? 32 : 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? accentColor : Colors.transparent,
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: accentColor.withValues(alpha: 0.32),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: editingMinute ? 12 : 13.5,
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF0D2B52),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),

            // Center Watch Pivot Cap
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: accentColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.22),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),

            // Subtle inner badge showing active mode ("START" or "STOP")
            Positioned(
              bottom: 52,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: accentSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  editingStart ? 'START' : 'STOP',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    color: accentColor,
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

class _WatchDialPainter extends CustomPainter {
  final int hour;
  final int minute;
  final Color accentColor;
  final bool editingMinute;

  _WatchDialPainter({
    required this.hour,
    required this.minute,
    required this.accentColor,
    required this.editingMinute,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width / 2;

    // Outer metallic-tinted bezel ring
    final bezelPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFE2E8F0), Color(0xFFF8FAFC)],
      ).createShader(Rect.fromCircle(center: center, radius: outerR));
    canvas.drawCircle(center, outerR, bezelPaint);

    // Crisp white dial face
    final facePaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFFFFF), Color(0xFFF8FAFC)],
        stops: [0.65, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: outerR - 6));
    canvas.drawCircle(center, outerR - 6, facePaint);

    // Inner subtle ring
    canvas.drawCircle(
      center,
      outerR - 6,
      Paint()
        ..color = const Color(0xFFCBD5E1).withValues(alpha: 0.6)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );

    // 60-tick precision watch track
    for (int i = 0; i < 60; i++) {
      final a = (i / 60.0) * 2 * math.pi - math.pi / 2;
      final isMajor = i % 5 == 0;
      final rOuter = outerR - 10;
      final rInner = isMajor ? outerR - 17 : outerR - 14;
      canvas.drawLine(
        Offset(center.dx + rInner * math.cos(a),
            center.dy + rInner * math.sin(a)),
        Offset(center.dx + rOuter * math.cos(a),
            center.dy + rOuter * math.sin(a)),
        Paint()
          ..color = isMajor
              ? const Color(0xFF64748B).withValues(alpha: 0.55)
              : const Color(0xFF94A3B8).withValues(alpha: 0.35)
          ..strokeWidth = isMajor ? 1.8 : 1.0
          ..strokeCap = StrokeCap.round,
      );
    }

    // Angles for the 2 hands (Hour + Minute)
    final hrAngle = ((hour % 12) + minute / 60.0) * (math.pi / 6) - math.pi / 2;
    final minAngle = (minute / 60.0) * 2 * math.pi - math.pi / 2;

    // Hour Hand (shorter, thicker, with counterweight tail)
    final hrColor =
        editingMinute ? const Color(0xFF0D2B52).withValues(alpha: 0.55) : const Color(0xFF0D2B52);
    canvas.drawLine(
      Offset(
        center.dx - 12 * math.cos(hrAngle),
        center.dy - 12 * math.sin(hrAngle),
      ),
      Offset(
        center.dx + 56 * math.cos(hrAngle),
        center.dy + 56 * math.sin(hrAngle),
      ),
      Paint()
        ..color = hrColor
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round,
    );

    // Minute Hand (longer, sleek, accent-colored, with counterweight tail)
    final minColor =
        editingMinute ? accentColor : accentColor.withValues(alpha: 0.72);
    canvas.drawLine(
      Offset(
        center.dx - 16 * math.cos(minAngle),
        center.dy - 16 * math.sin(minAngle),
      ),
      Offset(
        center.dx + 84 * math.cos(minAngle),
        center.dy + 84 * math.sin(minAngle),
      ),
      Paint()
        ..color = minColor
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _WatchDialPainter oldDelegate) =>
      oldDelegate.hour != hour ||
      oldDelegate.minute != minute ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.editingMinute != editingMinute;
}
