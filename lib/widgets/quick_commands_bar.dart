import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/motor_state.dart' show AppLanguage;

class QuickCommandItem {
  final String label;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const QuickCommandItem({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });
}

class QuickCommandsBar extends StatelessWidget {
  final AppLanguage language;
  final Function(bool state) onMotorToggle;
  final Function(String message) onQueryCommand;

  const QuickCommandsBar({
    super.key,
    this.language = AppLanguage.marathi,
    required this.onMotorToggle,
    required this.onQueryCommand,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(language);

    // Keep only diagnostic/query chips here so Start, Stop & Auto-Start aren't duplicated
    final commands = [
      QuickCommandItem(
        label: strings.cmdCheckPower,
        icon: Icons.bolt_rounded,
        iconColor: AppColors.primaryContainer,
        onTap: () => onQueryCommand(
          strings.isMarathi
              ? 'लाईट आहे का?'
              : (strings.isHindi ? 'बिजली है क्या?' : 'Check power status'),
        ),
      ),
      QuickCommandItem(
        label: strings.cmdCheckWater,
        icon: Icons.water_drop_rounded,
        iconColor: AppColors.infoBlue,
        onTap: () => onQueryCommand(
          strings.isMarathi
              ? 'पाणी आहे का?'
              : (strings.isHindi ? 'पानी आ रहा है क्या?' : 'Check water flow'),
        ),
      ),
      QuickCommandItem(
        label: strings.cmdCheckVoltage,
        icon: Icons.electric_meter_rounded,
        iconColor: AppColors.alertAmberDark,
        onTap: () => onQueryCommand(
          strings.isMarathi
              ? 'व्होल्टेज तपासा'
              : (strings.isHindi ? 'वोल्टेज जांचें' : 'Check voltage'),
        ),
      ),
      QuickCommandItem(
        label: strings.cmdSetTimer,
        icon: Icons.timer_outlined,
        iconColor: AppColors.activeGreenDark,
        onTap: () => onQueryCommand(
          strings.isMarathi
              ? '३० मिनिटांचा टाइमर लावा'
              : (strings.isHindi
                  ? '30 मिनट का टाइमर लगाएं'
                  : 'Set timer for 30 minutes'),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  strings.quickCommandsTitle,
                  style: AppTextStyles.labelSm.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                strings.slideForMore,
                style: AppTextStyles.labelSm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: commands.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cmd = commands[index];
              return InkWell(
                onTap: cmd.onTap,
                borderRadius: BorderRadius.circular(9999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(
                      color: AppColors.borderLight,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.onSurface.withValues(alpha: 0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        cmd.icon,
                        size: 18,
                        color: cmd.iconColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        cmd.label,
                        style: AppTextStyles.chipLabel(
                          language: language,
                          fontSize: (language == AppLanguage.marathi ||
                                  language == AppLanguage.hindi)
                              ? 13.5
                              : 13.0,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

