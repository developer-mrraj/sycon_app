import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/motor_state.dart' show AppLanguage;

class AppHeader extends StatelessWidget {
  static const Color _darkBlue = Color(0xFF0D2B52);
  static const Color _darkBlueDeep = Color(0xFF081D38);
  static const Color _saffron = Color(0xFFFF6B00);
  static const Color _darkSecondary = Color(0xFFAEC7F7);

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
    final title = titleOverride ?? 'UNICON AGRO CONTROLS';
    final subtitle = subtitleOverride ?? strings.appTitle;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_darkBlue, _darkBlueDeep],
          ),
          border: Border(
            bottom: BorderSide(
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: _darkBlueDeep.withValues(alpha: 0.24),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12.0, 8.0, 12.0, 11.0),
            child: Row(
              children: [
                // Upgraded Brand Logo Badge & Titles
                Expanded(
                  child: GestureDetector(
                    onTap: onLogoTap,
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 36,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.9),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.18),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/images/unicon-agro-logo.png',
                            fit: BoxFit.contain,
                            cacheWidth: 180,
                            gaplessPlayback: true,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.agriculture_rounded,
                              color: _darkBlue,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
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
                                    fontSize: 13.8,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ).copyWith(letterSpacing: -0.2),
                                  maxLines: 1,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isBackendOnline
                                          ? const Color(0xFF4ADE80)
                                          : _saffron,
                                      boxShadow: [
                                        BoxShadow(
                                          color: (isBackendOnline
                                                  ? const Color(0xFF4ADE80)
                                                  : _saffron)
                                              .withValues(alpha: 0.55),
                                          blurRadius: 5,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      subtitle,
                                      style: AppTextStyles.subtitle(
                                        language: language,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: _darkSecondary,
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

                const SizedBox(width: 8),

                // Action Controls: Translate, Notifications, Profile Pill
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _HeaderCircleButton(
                      tooltip: 'Change Language · ${language.displayName}',
                      onPressed: onLanguageTap,
                      child: const Icon(
                        Icons.translate_rounded,
                        size: 17,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 6),
                    _HeaderCircleButton(
                      tooltip: strings.notificationsTooltip,
                      onPressed: onNotificationTap,
                      child: unreadCount > 0
                          ? Badge(
                              label: Text(
                                unreadCount > 99 ? '99+' : '$unreadCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              backgroundColor: _saffron,
                              child: const Icon(
                                Icons.notifications_active_rounded,
                                size: 17,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.notifications_outlined,
                              size: 17.5,
                              color: Colors.white,
                            ),
                    ),
                    const SizedBox(width: 6),
                    Material(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        onTap: onProfileTap,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          height: 34,
                          padding: const EdgeInsets.only(left: 4, right: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: const Text(
                                  'RP',
                                  style: TextStyle(
                                    color: _darkBlue,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 15,
                                color: Colors.white,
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
        color: Colors.white.withValues(alpha: 0.12),
        shape: CircleBorder(
          side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 34,
            height: 34,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
