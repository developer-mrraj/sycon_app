import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/motor_state.dart' show AppLanguage;

class AutoStartCard extends StatelessWidget {
  final bool isAutoStartEnabled;
  final bool isPowerAvailable;
  final bool isMotorRunning;
  final AppLanguage language;
  final VoidCallback onToggle;

  const AutoStartCard({
    super.key,
    required this.isAutoStartEnabled,
    required this.isPowerAvailable,
    required this.isMotorRunning,
    this.language = AppLanguage.marathi,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(language);

    // Determine card visual theme based on state
    final bool isArmedWaiting = isAutoStartEnabled && !isPowerAvailable;
    final bool isActiveRunning = isAutoStartEnabled && isPowerAvailable;

    Color bgColor;
    Color borderColor;
    Color iconBgColor;
    Color iconColor;
    IconData statusIcon;
    String statusTitle;
    String statusSubtitle;
    String badgeText;
    Color badgeBg;
    Color badgeTextColor;

    if (isActiveRunning) {
      bgColor = const Color(0xFFF0FDF4); // Light emerald
      borderColor = const Color(0xFF86EFAC);
      iconBgColor = const Color(0xFF16A34A);
      iconColor = Colors.white;
      statusIcon = Icons.autorenew_rounded;
      statusTitle = strings.autoStartActiveTitle;
      statusSubtitle = strings.autoStartActiveSubtitle;
      badgeText = strings.badgeActive;
      badgeBg = const Color(0xFFDCFCE7);
      badgeTextColor = const Color(0xFF15803D);
    } else if (isArmedWaiting) {
      bgColor = const Color(0xFFFFFBEB); // Warm amber
      borderColor = const Color(0xFFFCD34D);
      iconBgColor = const Color(0xFFD97706);
      iconColor = Colors.white;
      statusIcon = Icons.hourglass_top_rounded;
      statusTitle = strings.autoStartWaitingTitle;
      statusSubtitle = strings.autoStartWaitingSubtitle;
      badgeText = strings.badgeArmed;
      badgeBg = const Color(0xFFFEF3C7);
      badgeTextColor = const Color(0xFFB45309);
    } else {
      bgColor = AppColors.surfaceContainerLowest;
      borderColor = AppColors.borderLight.withValues(alpha: 0.8);
      iconBgColor = AppColors.surfaceContainerHigh;
      iconColor = AppColors.onSurfaceVariant;
      statusIcon = Icons.power_settings_new_rounded;
      statusTitle = strings.autoStartTitle;
      statusSubtitle = strings.autoStartOffSubtitle;
      badgeText = strings.badgeOff;
      badgeBg = AppColors.surfaceContainer;
      badgeTextColor = AppColors.onSurfaceVariant;
    }

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onToggle();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: isAutoStartEnabled
                  ? (isActiveRunning
                      ? const Color(0xFF16A34A).withValues(alpha: 0.10)
                      : const Color(0xFFD97706).withValues(alpha: 0.10))
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Status Icon Container
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBgColor,
                shape: BoxShape.circle,
                boxShadow: [
                  if (isAutoStartEnabled)
                    BoxShadow(
                      color: iconBgColor.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                ],
              ),
              child: Icon(
                statusIcon,
                color: iconColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),

            // Title & Descriptive Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          statusTitle,
                          style: AppTextStyles.cardTitle(
                            language: language,
                            fontSize: (language == AppLanguage.marathi ||
                                    language == AppLanguage.hindi)
                                ? 15.5
                                : 15.0,
                            fontWeight: FontWeight.w600,
                            color: AppColors.headingSlate,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          badgeText,
                          style: AppTextStyles.chipLabel(
                            language: language,
                            fontSize: 11.0,
                            fontWeight: FontWeight.w600,
                            color: badgeTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    statusSubtitle,
                    style: AppTextStyles.subtitle(
                      language: language,
                      fontSize: 12.5,
                      color: isArmedWaiting
                          ? const Color(0xFF92400E)
                          : AppColors.onSurfaceVariant,
                      fontWeight:
                          isArmedWaiting ? FontWeight.w600 : FontWeight.w400,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Auto-Start Switch / Action Button
            Switch.adaptive(
              value: isAutoStartEnabled,
              activeThumbColor: Colors.white,
              activeTrackColor: isActiveRunning
                  ? const Color(0xFF16A34A)
                  : const Color(0xFFD97706),
              onChanged: (_) {
                HapticFeedback.selectionClick();
                onToggle();
              },
            ),
          ],
        ),
      ),
    );
  }
}
