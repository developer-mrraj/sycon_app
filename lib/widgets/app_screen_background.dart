import 'package:flutter/material.dart';

/// Subtle, modern decorative background used across app screens.
/// Adds a soft slate-blue gradient and faint ambient orbs without reducing
/// card legibility.
class AppScreenBackground extends StatelessWidget {
  final Widget child;

  const AppScreenBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF4F7FB),
            Color(0xFFF8FAFC),
            Color(0xFFEEF3F9),
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Top-right soft blue ambient orb
          Positioned(
            top: -70,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF0D2B52).withValues(alpha: 0.06),
                      const Color(0xFF3B82F6).withValues(alpha: 0.03),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Mid-left soft emerald/farm orb
          Positioned(
            top: 220,
            left: -80,
            child: IgnorePointer(
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF10B981).withValues(alpha: 0.055),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom-right soft saffron accent orb
          Positioned(
            bottom: 40,
            right: -70,
            child: IgnorePointer(
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFF6B00).withValues(alpha: 0.045),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          child,
        ],
      ),
    );
  }
}
