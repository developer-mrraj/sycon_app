import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/motor_state.dart' show AppLanguage;

class AppHeader extends StatelessWidget {
  final int unreadCount;
  final AppLanguage language;
  final String? titleOverride;
  final String? subtitleOverride;
  final bool isBackendOnline;
  final VoidCallback? onLogoTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onLanguageTap;

  const AppHeader({
    super.key,
    this.unreadCount = 0,
    this.language = AppLanguage.marathi,
    this.titleOverride,
    this.subtitleOverride,
    this.isBackendOnline = false,
    this.onLogoTap,
    this.onNotificationTap,
    this.onProfileTap,
    this.onLanguageTap,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(language);
    final title = titleOverride ?? 'SYCON AGRO CONTROLS';
    final subtitle = subtitleOverride ?? strings.appTitle;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.primary,
          boxShadow: [
            BoxShadow(
              color: Color(0x220F172A),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10.0, 6.0, 10.0, 9.0),
            child: Row(
              children: [
                // Brand Logo Pill & Titles
                Expanded(
                  child: GestureDetector(
                    onTap: onLogoTap,
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 31,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(9),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.12),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/images/sycon-logo.png',
                            fit: BoxFit.contain,
                            cacheWidth: 140,
                            gaplessPlayback: true,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.agriculture_rounded,
                              color: AppColors.primary,
                              size: 18,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  title,
                                  style: AppTextStyles.header(
                                    language: AppLanguage.english,
                                    fontSize: 12.8,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ).copyWith(letterSpacing: -0.35),
                                  maxLines: 1,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isBackendOnline
                                          ? const Color(0xFF4ADE80)
                                          : Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      subtitle,
                                      style: AppTextStyles.subtitle(
                                        language: language,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white
                                            .withValues(alpha: 0.92),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 6),

                // Action Controls: Translate, Notifications, Profile Pill
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _HeaderCircleButton(
                      tooltip: 'Change Language · ${language.displayName}',
                      onPressed: onLanguageTap,
                      child: const Icon(
                        Icons.translate_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 5),
                    _HeaderCircleButton(
                      tooltip: strings.notificationsTooltip,
                      onPressed: onNotificationTap,
                      child: unreadCount > 0
                          ? Badge(
                              label: Text(
                                unreadCount > 99 ? '99+' : '$unreadCount',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              backgroundColor: Colors.white,
                              child: const Icon(
                                Icons.notifications_active_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.notifications_outlined,
                              size: 16.5,
                              color: Colors.white,
                            ),
                    ),
                    const SizedBox(width: 5),
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      elevation: 1,
                      shadowColor: Colors.black.withValues(alpha: 0.18),
                      child: InkWell(
                        onTap: onProfileTap,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          height: 31,
                          padding: const EdgeInsets.only(left: 8, right: 4),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'RP',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              SizedBox(width: 1),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 14,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  final Widget child;
  final String tooltip;
  final VoidCallback? onPressed;

  const _HeaderCircleButton({
    required this.child,
    required this.tooltip,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.14),
        shape: CircleBorder(
          side: BorderSide(color: Colors.white.withValues(alpha: 0.22)),
        ),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 31,
            height: 31,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
