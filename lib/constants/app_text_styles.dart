import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import '../models/motor_state.dart' show AppLanguage;

class AppTextStyles {
  // ── SYCON AGRO CONTROLS Typography ──
  // Plus Jakarta Sans (modern geometric Latin & tabular telemetry)
  // paired with Noto Sans Devanagari (crisp, balanced Marathi & Hindi script).

  // Cached once so repeated widget rebuilds never re-query GoogleFonts registry.
  static List<String>? _cachedFallback;
  static TextTheme? _cachedTheme;

  static List<String> get _devanagariFallback {
    if (_cachedFallback != null) return _cachedFallback!;
    final name = GoogleFonts.notoSansDevanagari().fontFamily;
    _cachedFallback = name != null ? <String>[name] : const <String>[];
    return _cachedFallback!;
  }

  /// Applies the unified Plus Jakarta Sans + Noto Sans Devanagari font pairing
  /// to the entire Material [ThemeData.textTheme] so every screen, card, dialog,
  /// and button shares the same crisp typography automatically.
  static TextTheme buildThemeTextTheme(TextTheme base) {
    if (_cachedTheme != null) return _cachedTheme!;
    final fallback = _devanagariFallback;
    final themed = GoogleFonts.plusJakartaSansTextTheme(base);
    TextStyle? withFallback(TextStyle? s) =>
        s?.copyWith(fontFamilyFallback: fallback);

    _cachedTheme = themed.copyWith(
      displayLarge: withFallback(themed.displayLarge),
      displayMedium: withFallback(themed.displayMedium),
      displaySmall: withFallback(themed.displaySmall),
      headlineLarge: withFallback(themed.headlineLarge),
      headlineMedium: withFallback(themed.headlineMedium),
      headlineSmall: withFallback(themed.headlineSmall),
      titleLarge: withFallback(themed.titleLarge),
      titleMedium: withFallback(themed.titleMedium),
      titleSmall: withFallback(themed.titleSmall),
      bodyLarge: withFallback(themed.bodyLarge),
      bodyMedium: withFallback(themed.bodyMedium),
      bodySmall: withFallback(themed.bodySmall),
      labelLarge: withFallback(themed.labelLarge),
      labelMedium: withFallback(themed.labelMedium),
      labelSmall: withFallback(themed.labelSmall),
    );
    return _cachedTheme!;
  }

  static TextStyle _latin({
    required double fontSize,
    required FontWeight fontWeight,
    double? height,
    double? letterSpacing,
    Color? color,
    List<FontFeature>? fontFeatures,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height,
        letterSpacing: letterSpacing,
        color: color ?? AppColors.onSurface,
        fontFeatures: fontFeatures,
      ).copyWith(fontFamilyFallback: _devanagariFallback);

  static TextStyle _devanagari({
    required double fontSize,
    required FontWeight fontWeight,
    double? height,
    Color? color,
  }) =>
      GoogleFonts.notoSansDevanagari(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height ?? 1.35,
        color: color ?? AppColors.onSurface,
        letterSpacing: 0.0,
      );

  static TextStyle headlineLg = _latin(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    height: 1.24,
    letterSpacing: -0.5,
  );

  static TextStyle headlineMd = _latin(
    fontSize: 20,
    fontWeight: FontWeight.w800,
    height: 1.26,
    letterSpacing: -0.35,
  );

  static TextStyle headlineSm = _latin(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: -0.2,
  );

  static TextStyle titleMd = _latin(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.32,
    letterSpacing: -0.1,
  );

  static TextStyle telemetryNum({double fontSize = 18, Color? color}) => _latin(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        height: 1.15,
        letterSpacing: -0.35,
        color: color ?? AppColors.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle bodyLg = _latin(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 1.45,
  );

  static TextStyle bodyMd = _latin(
    fontSize: 13.5,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );

  static TextStyle bodySm = _latin(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.35,
    color: AppColors.onSurfaceVariant,
  );

  static TextStyle labelLg = _latin(
    fontSize: 13.5,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static TextStyle labelMd = _latin(
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static TextStyle labelSm = _latin(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.25,
    color: AppColors.onSurfaceVariant,
  );

  // ── Script-Aware Helpers (Devanagari & Latin) ──

  static TextStyle header({
    AppLanguage? language,
    double? fontSize,
    FontWeight fontWeight = FontWeight.w800,
    Color? color,
    double? height,
  }) {
    final isDevanagari =
        language == AppLanguage.marathi || language == AppLanguage.hindi;
    if (isDevanagari) {
      return _devanagari(
        fontSize: fontSize ?? 18.0,
        fontWeight: fontWeight,
        height: height ?? 1.32,
        color: color,
      );
    }
    return _latin(
      fontSize: fontSize ?? 17.5,
      fontWeight: fontWeight,
      height: height ?? 1.22,
      color: color,
      letterSpacing: -0.3,
    );
  }

  static TextStyle cardTitle({
    AppLanguage? language,
    double? fontSize,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double? height,
  }) {
    final isDevanagari =
        language == AppLanguage.marathi || language == AppLanguage.hindi;
    if (isDevanagari) {
      return _devanagari(
        fontSize: fontSize ?? 15.0,
        fontWeight: fontWeight,
        height: height ?? 1.34,
        color: color,
      );
    }
    return _latin(
      fontSize: fontSize ?? 14.5,
      fontWeight: fontWeight,
      height: height ?? 1.25,
      color: color,
      letterSpacing: -0.15,
    );
  }

  static TextStyle subtitle({
    AppLanguage? language,
    double? fontSize,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? height,
  }) {
    final isDevanagari =
        language == AppLanguage.marathi || language == AppLanguage.hindi;
    if (isDevanagari) {
      return _devanagari(
        fontSize: fontSize ?? 12.5,
        fontWeight: fontWeight,
        height: height ?? 1.38,
        color: color ?? AppColors.onSurfaceVariant,
      );
    }
    return _latin(
      fontSize: fontSize ?? 12.0,
      fontWeight: fontWeight,
      height: height ?? 1.35,
      color: color ?? AppColors.onSurfaceVariant,
    );
  }

  static TextStyle chipLabel({
    AppLanguage? language,
    double? fontSize,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
  }) {
    final isDevanagari =
        language == AppLanguage.marathi || language == AppLanguage.hindi;
    if (isDevanagari) {
      return _devanagari(
        fontSize: fontSize ?? 12.5,
        fontWeight: fontWeight,
        height: 1.28,
        color: color ?? AppColors.headingSlate,
      );
    }
    return _latin(
      fontSize: fontSize ?? 12.0,
      fontWeight: fontWeight,
      height: 1.25,
      color: color ?? AppColors.headingSlate,
    );
  }
}
