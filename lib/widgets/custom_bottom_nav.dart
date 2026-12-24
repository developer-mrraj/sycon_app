import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/motor_state.dart' show AppLanguage;

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final AppLanguage language;
  final ValueChanged<int> onTabSelected;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    this.language = AppLanguage.marathi,
    required this.onTabSelected,
  });

  static const double barHeight = 62;
  static const double domeHeight = 24;
  static const double circleSize = 50;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(language);
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final totalHeight = barHeight + domeHeight + bottomPadding;

    final items = <_NavTabData>[
      _NavTabData(
        activeIcon: Icons.home_rounded,
        inactiveIcon: Icons.home_outlined,
        label: strings.navHome,
      ),
      _NavTabData(
        activeIcon: Icons.settings_power_rounded,
        inactiveIcon: Icons.power_settings_new_rounded,
        label: strings.navMotors,
      ),
      _NavTabData(
        activeIcon: Icons.schedule_rounded,
        inactiveIcon: Icons.access_time_rounded,
        label: strings.navSchedules,
      ),
      _NavTabData(
        activeIcon: Icons.analytics_rounded,
        inactiveIcon: Icons.analytics_outlined,
        label: strings.navAnalytics,
      ),
      _NavTabData(
        activeIcon: Icons.person_rounded,
        inactiveIcon: Icons.person_outline_rounded,
        label: strings.navProfile,
      ),
    ];

    return SizedBox(
      height: totalHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalWidth = constraints.maxWidth;
          final slotWidth = totalWidth / items.length;
          // Keep the first/last dome nicely inset slightly from screen edges
          double targetCenterX(double index) {
            final raw = slotWidth * (index + 0.5);
            return raw.clamp(circleSize * 0.72, totalWidth - circleSize * 0.72);
          }

          return TweenAnimationBuilder<double>(
            tween: Tween<double>(end: currentIndex.toDouble()),
            duration: const Duration(milliseconds: 340),
            curve: Curves.easeOutCubic,
            builder: (context, animatedIndex, _) {
              final centerX = targetCenterX(animatedIndex);

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // White bar with smooth sweeping arch dome above the active circle
                  CustomPaint(
                    size: Size(totalWidth, totalHeight),
                    painter: _CurvedNavPainter(
                      centerX: centerX,
                      domeHeight: domeHeight,
                      circleRadius: circleSize / 2,
                    ),
                  ),

                  // Soft dark-blue ambient glow beneath the active circle
                  Positioned(
                    left: centerX - 34,
                    top: 14,
                    child: IgnorePointer(
                      child: Container(
                        width: 68,
                        height: 46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              const Color(0xFF0D2B52).withValues(alpha: 0.28),
                              const Color(0xFF0D2B52).withValues(alpha: 0.08),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Elevated floating dark-blue circular button nestled inside the white arch
                  Positioned(
                    left: centerX - circleSize / 2,
                    top: 5,
                    child: GestureDetector(
                      onTap: () => onTabSelected(currentIndex),
                      child: Container(
                        width: circleSize,
                        height: circleSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF143A6B),
                              Color(0xFF0D2B52),
                              Color(0xFF081D38),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0D2B52)
                                  .withValues(alpha: 0.36),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          transitionBuilder: (child, anim) =>
                              ScaleTransition(scale: anim, child: child),
                          child: Icon(
                            items[currentIndex].activeIcon,
                            key: ValueKey<int>(currentIndex),
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 5 Interactive Tabs Row
                  Positioned(
                    left: 0,
                    right: 0,
                    top: domeHeight + 1,
                    height: barHeight - 8,
                    child: Row(
                      children: List.generate(items.length, (index) {
                        final item = items[index];
                        final isSelected = index == currentIndex;

                        return Expanded(
                          child: InkWell(
                            onTap: () => onTabSelected(index),
                            splashColor:
                                AppColors.primary.withValues(alpha: 0.06),
                            highlightColor: Colors.transparent,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  height: 25,
                                  child: AnimatedOpacity(
                                    duration: const Duration(milliseconds: 160),
                                    opacity: isSelected ? 0.0 : 1.0,
                                    child: Icon(
                                      item.inactiveIcon,
                                      size: 22,
                                      color: AppColors.mutedSlate,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.label,
                                  style: AppTextStyles.chipLabel(
                                    language: language,
                                    fontSize: 10.5,
                                    fontWeight: isSelected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: isSelected
                                        ? const Color(0xFF0D2B52)
                                        : AppColors.slateText,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),

                  // Subtle home indicator pill bar matching the reference design
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: bottomPadding > 0 ? bottomPadding * 0.42 : 6,
                    child: Center(
                      child: Container(
                        width: 118,
                        height: 4.5,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _NavTabData {
  final IconData activeIcon;
  final IconData inactiveIcon;
  final String label;
  const _NavTabData({
    required this.activeIcon,
    required this.inactiveIcon,
    required this.label,
  });
}

class _CurvedNavPainter extends CustomPainter {
  final double centerX;
  final double domeHeight;
  final double circleRadius;

  _CurvedNavPainter({
    required this.centerX,
    required this.domeHeight,
    required this.circleRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final topY = domeHeight;
    final w = size.width;
    final h = size.height;
    const cornerR = 30.0;
    final haloR = circleRadius + 7.5; // Crisp white collar wrapping the red circle
    final spread = haloR + 24.0;
    final domePeakY = 0.0;

    final leftJoin = (centerX - spread).clamp(0.0, w);
    final rightJoin = (centerX + spread).clamp(0.0, w);

    final path = Path()
      ..moveTo(0, h)
      ..lineTo(0, topY + cornerR)
      ..quadraticBezierTo(0, topY, leftJoin > cornerR ? cornerR : leftJoin, topY);

    if (leftJoin > cornerR) {
      path.lineTo(leftJoin, topY);
    }

    // Smooth bell-shaped white arch curving snugly over the active red circle
    path
      ..cubicTo(
        centerX - haloR * 1.15,
        topY,
        centerX - haloR * 0.92,
        domePeakY,
        centerX,
        domePeakY,
      )
      ..cubicTo(
        centerX + haloR * 0.92,
        domePeakY,
        centerX + haloR * 1.15,
        topY,
        rightJoin,
        topY,
      );

    if (rightJoin < w - cornerR) {
      path
        ..lineTo(w - cornerR, topY)
        ..quadraticBezierTo(w, topY, w, topY + cornerR);
    } else {
      path.quadraticBezierTo(w, topY, w, topY + cornerR);
    }

    path
      ..lineTo(w, h)
      ..close();

    // Soft diffused upward shadow
    canvas.drawShadow(
      path.shift(const Offset(0, -3)),
      Colors.black.withValues(alpha: 0.14),
      14,
      false,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _CurvedNavPainter oldDelegate) =>
      oldDelegate.centerX != centerX ||
      oldDelegate.domeHeight != domeHeight ||
      oldDelegate.circleRadius != circleRadius;
}
