import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/motor_state.dart' show AppLanguage;

class TelemetryCard extends StatefulWidget {
  final bool isMotorOn;
  final bool isPowerAvailable;
  final int nextToggleInSeconds;
  final AppLanguage language;
  final VoidCallback? onToggle;

  const TelemetryCard({
    super.key,
    required this.isMotorOn,
    this.isPowerAvailable = true,
    this.nextToggleInSeconds = 0,
    this.language = AppLanguage.marathi,
    this.onToggle,
  });

  @override
  State<TelemetryCard> createState() => _TelemetryCardState();
}

class _TelemetryCardState extends State<TelemetryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _auraController;
  late Animation<double> _auraScaleAnimation;
  late Animation<double> _auraOpacityAnimation;

  @override
  void initState() {
    super.initState();
    _auraController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _auraScaleAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _auraController, curve: Curves.easeInOut),
    );
    _auraOpacityAnimation = Tween<double>(begin: 0.35, end: 0.7).animate(
      CurvedAnimation(parent: _auraController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _auraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool on = widget.isMotorOn;
    final strings = AppStrings.of(widget.language);

    return GestureDetector(
      onTap: widget.onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: on
                ? AppColors.tertiaryFixed.withValues(alpha: 0.4)
                : AppColors.borderLight.withValues(alpha: 0.8),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: on
                  ? AppColors.tertiaryContainer.withValues(alpha: 0.08)
                  : AppColors.onSurface.withValues(alpha: 0.04),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Abstract Status Concentric Aura Rings & Bulb Icon (Properly centered, never cut off)
            SizedBox(
              width: 170,
              height: 170,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // 1. Soft Ambient Radial Glow (Fades to 0% opacity, no hard edges)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    width: 168,
                    height: 168,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          on
                              ? AppColors.tertiaryFixedDim.withValues(alpha: 0.45)
                              : AppColors.surfaceContainerHighest.withValues(alpha: 0.55),
                          on
                              ? AppColors.tertiaryContainer.withValues(alpha: 0.12)
                              : AppColors.surfaceContainer.withValues(alpha: 0.2),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.7, 1.0],
                      ),
                    ),
                  ),

                  // 2. Outer Aura Ring
                  AnimatedBuilder(
                    animation: _auraController,
                    builder: (context, child) {
                      final scale = on ? _auraScaleAnimation.value : 1.0;
                      final opacity =
                          on ? _auraOpacityAnimation.value : 0.35;
                      return Transform.scale(
                        scale: scale,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          width: 130,
                          height: 130,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: on
                                ? AppColors.tertiaryFixed
                                    .withValues(alpha: opacity * 0.45)
                                : AppColors.secondaryFixed
                                    .withValues(alpha: 0.35),
                          ),
                        ),
                      );
                    },
                  ),

                  // 3. Inner Aura Ring
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: on
                          ? AppColors.tertiaryContainer
                              .withValues(alpha: 0.22)
                          : AppColors.surfaceContainer,
                    ),
                  ),

                  // 4. Center Bulb Core Button
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: on
                          ? AppColors.activeGreen
                          : AppColors.surfaceContainerHigh,
                      boxShadow: [
                        if (on)
                          BoxShadow(
                            color: AppColors.activeGreen
                                .withValues(alpha: 0.45),
                            blurRadius: 18,
                            spreadRadius: 3,
                            offset: const Offset(0, 4),
                          )
                        else
                          BoxShadow(
                            color:
                                AppColors.onSurface.withValues(alpha: 0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        Icons.lightbulb_rounded,
                        size: 38,
                        color: on
                            ? Colors.white
                            : AppColors.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

                // Status Title
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  style: AppTextStyles.header(
                    language: widget.language,
                    fontSize: 20.0,
                    fontWeight: FontWeight.w700,
                    color: on
                        ? const Color(0xFF15803D)
                        : const Color(0xFF475569),
                  ),
                  child: Text(
                    on ? strings.motorRunning : strings.motorOff,
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(height: 4),

                // Status Subtitle
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  style: AppTextStyles.subtitle(
                    language: widget.language,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    color: AppColors.onSurfaceVariant,
                  ),
                  child: Text(
                    on
                        ? strings.motorRunningSubtitle
                        : strings.motorOffSubtitle,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
