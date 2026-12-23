import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/motor_models.dart';
import '../models/motor_state.dart' show AppLanguage;

class GreetingHeader extends StatelessWidget {
  final AppLanguage selectedLanguage;
  final ValueChanged<AppLanguage>? onLanguageChanged;
  final bool isPowerAvailable;
  final ElectricalState? electricalState;
  final VoidCallback? onBulbsTap;

  const GreetingHeader({
    super.key,
    required this.selectedLanguage,
    this.onLanguageChanged,
    this.isPowerAvailable = true,
    this.electricalState,
    this.onBulbsTap,
  });

  bool get _isRLive =>
      isPowerAvailable &&
      (electricalState?.r.available ?? true) &&
      ((electricalState?.r.voltage ?? 230) > 0);

  bool get _isYLive =>
      isPowerAvailable &&
      (electricalState?.y.available ?? true) &&
      ((electricalState?.y.voltage ?? 230) > 0);

  bool get _isBLive =>
      isPowerAvailable &&
      (electricalState?.b.available ?? true) &&
      ((electricalState?.b.voltage ?? 230) > 0);

  double get _rVoltage =>
      isPowerAvailable ? (electricalState?.r.voltage ?? 229.0) : 0.0;
  double get _yVoltage =>
      isPowerAvailable ? (electricalState?.y.voltage ?? 231.0) : 0.0;
  double get _bVoltage =>
      isPowerAvailable ? (electricalState?.b.voltage ?? 227.0) : 0.0;

  Widget _buildBulbItem({
    required String phaseLabel,
    required Color liveColor,
    required bool isLive,
    required double voltage,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Bulb sphere with glow effect
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isLive ? liveColor : const Color(0xFFCBD5E1),
            gradient: isLive
                ? RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.95),
                      liveColor,
                      liveColor.withValues(alpha: 0.85),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                    center: const Alignment(-0.25, -0.25),
                  )
                : const RadialGradient(
                    colors: [
                      Color(0xFFE2E8F0),
                      Color(0xFF94A3B8),
                    ],
                    center: Alignment(-0.25, -0.25),
                  ),
            boxShadow: isLive
                ? [
                    BoxShadow(
                      color: liveColor.withValues(alpha: 0.65),
                      blurRadius: 9,
                      spreadRadius: 1.5,
                    ),
                  ]
                : [],
            border: Border.all(
              color: isLive ? Colors.white : const Color(0xFF64748B),
              width: 1.2,
            ),
          ),
          child: Center(
            child: Icon(
              Icons.lightbulb_rounded,
              size: 14,
              color: isLive ? Colors.white : const Color(0xFF475569),
            ),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          phaseLabel,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: isLive ? liveColor : const Color(0xFF64748B),
            height: 1.1,
          ),
        ),
        Text(
          isLive ? '${voltage.toInt()}V' : '0V',
          style: TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.w600,
            color: isLive ? AppColors.onSurfaceVariant : const Color(0xFF94A3B8),
            height: 1.1,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(selectedLanguage);
    final totalLive =
        (_isRLive ? 1 : 0) + (_isYLive ? 1 : 0) + (_isBLive ? 1 : 0);

    final statusText = totalLive == 3
        ? '3-Phase'
        : (totalLive == 0 ? '0V Cut' : '$totalLive/3 Phase');
    final statusColor = totalLive == 3
        ? AppColors.activeGreen
        : (totalLive == 0 ? AppColors.warningRed : const Color(0xFFD97706));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Top Heading & Subtitle ("Hello, how can I help you")
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                strings.greetingTitle,
                style: AppTextStyles.header(
                  language: selectedLanguage,
                  fontSize: (selectedLanguage == AppLanguage.marathi ||
                          selectedLanguage == AppLanguage.hindi)
                      ? 18.0
                      : 17.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.headingNavy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                strings.greetingSubtitle,
                style: AppTextStyles.subtitle(
                  language: selectedLanguage,
                  fontSize: 12.0,
                  fontWeight: FontWeight.w400,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),

        // Three Phase Indicator Bulbs (R, Y, B) directly rendered without enclosing box
        Tooltip(
          message: totalLive == 3
              ? '3-Phase LIVE (R: ${_rVoltage.toInt()}V, Y: ${_yVoltage.toInt()}V, B: ${_bVoltage.toInt()}V)'
              : (totalLive == 0
                  ? 'Power Cut (0V)'
                  : '$totalLive/3 Phase Available'),
          child: InkWell(
            onTap: onBulbsTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildBulbItem(
                    phaseLabel: 'R',
                    liveColor: const Color(0xFFEF4444),
                    isLive: _isRLive,
                    voltage: _rVoltage,
                  ),
                  const SizedBox(width: 8),
                  _buildBulbItem(
                    phaseLabel: 'Y',
                    liveColor: const Color(0xFFF59E0B),
                    isLive: _isYLive,
                    voltage: _yVoltage,
                  ),
                  const SizedBox(width: 8),
                  _buildBulbItem(
                    phaseLabel: 'B',
                    liveColor: const Color(0xFF2563EB),
                    isLive: _isBLive,
                    voltage: _bVoltage,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
