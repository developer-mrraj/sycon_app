import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Responsive scaling helpers built on `flutter_screenutil`.
/// Values scale down cleanly on small phones (e.g. 320px) and are capped
/// so widgets and fonts never become oversized on tablets or desktop windows.
class ResponsiveUtils {
  static const Size designSize = Size(390, 844);
  static const double maxPhoneWidth = 460;

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 360;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width > maxPhoneWidth;

  /// Effective scale factor relative to the 390px design width, clamped safe.
  static double _clampedScaleW() => (1.w).clamp(0.82, 1.10);
  static double _clampedScaleH() => (1.h).clamp(0.82, 1.12);
  static double _clampedScaleSp() => (1.sp).clamp(0.85, 1.10);

  static double rw(double value) => value * _clampedScaleW();
  static double rh(double value) => value * _clampedScaleH();
  static double rsp(double value) => value * _clampedScaleSp();
  static double rr(double value) => value * _clampedScaleW();
}

/// Keeps the exact phone-proportioned UI crisp on tablets/wide screens
/// while occupying full edge-to-edge width on all phones.
class ResponsivePhoneFrame extends StatelessWidget {
  final Widget child;
  final Color? outerBackground;

  const ResponsivePhoneFrame({
    super.key,
    required this.child,
    this.outerBackground,
  });

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    if (screenW <= ResponsiveUtils.maxPhoneWidth) {
      return child;
    }

    return ColoredBox(
      color: outerBackground ?? const Color(0xFFE2E8F0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ResponsiveUtils.maxPhoneWidth,
          ),
          child: ClipRect(
            child: child,
          ),
        ),
      ),
    );
  }
}
