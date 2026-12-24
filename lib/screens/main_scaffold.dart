import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/motor_state.dart' show MotorStateData, AppLanguage;
import '../providers/motor_provider.dart';
import '../widgets/app_header.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/home_farmer_greeting.dart';
import '../widgets/voice_assistant_sheet.dart';
import 'analytics_screen.dart';
import 'farmer_assistant_screen.dart';
import 'home_dashboard_screen.dart';
import 'login_screen.dart';
import 'motor_details_screen.dart';
import 'motors_screen.dart';
import 'profile_settings_screen.dart';
import 'protection_hub_screen.dart';
import 'schedule_screen.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentTabIndex = 0;
  final Set<int> _visitedTabs = <int>{0};
  bool _isSafetyPopupVisible = false;
  String? _lastShownSafetyMessage;

  void _selectTab(int index) {
    if (_currentTabIndex == index && _visitedTabs.contains(index)) return;
    const screenNames = ['home', 'motors', 'schedules', 'analytics', 'profile'];
    final name = (index >= 0 && index < screenNames.length)
        ? screenNames[index]
        : 'home';
    try {
      context.read<MotorProvider>().setCurrentScreen(name);
    } catch (_) {}
    setState(() {
      _currentTabIndex = index;
      _visitedTabs.add(index);
    });
  }

  void _maybeShowSafetyPopup(BuildContext context, MotorProvider provider) {
    final msg = provider.safetyAlertMessage;
    if (msg == null || msg.isEmpty) {
      _lastShownSafetyMessage = null;
      return;
    }
    if (_isSafetyPopupVisible || msg == _lastShownSafetyMessage) return;

    _isSafetyPopupVisible = true;
    _lastShownSafetyMessage = msg;
    final strings = AppStrings.of(provider.currentLanguage);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        _isSafetyPopupVisible = false;
        return;
      }
      showDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierColor: AppColors.darkSlate.withValues(alpha: 0.45),
        builder: (ctx) {
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 22),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.warningRed.withValues(alpha: 0.4),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkSlate.withValues(alpha: 0.22),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: AppColors.warningLight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.power_off_rounded,
                      color: AppColors.warningDarkRed,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    strings.safetyTripTitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.header(
                      language: provider.currentLanguage,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppColors.warningDarkRed,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    msg,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMd.copyWith(
                      fontSize: 13.5,
                      height: 1.4,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.warningDarkRed,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        strings.close,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ).whenComplete(() {
        _isSafetyPopupVisible = false;
        provider.dismissSafetyAlert();
      });
    });
  }

  void _openAssistantSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Consumer<MotorProvider>(
          builder: (context, prov, child) {
            return VoiceAssistantSheet(
              isListening: prov.isListening,
              feedbackMessage: prov.feedbackMessage,
              userTranscript: prov.userTranscript,
              assistantReply: prov.assistantReply,
              currentLanguage: prov.currentLanguage,
              onVoiceMicTap: () => prov.toggleVoiceListening(),
              onCommandSubmit: (cmd) => prov.sendCommand(cmd),
              onLanguageChanged: (lang) => prov.setLanguage(lang),
              onClose: () => Navigator.pop(ctx),
            );
          },
        );
      },
    );
  }

  void _openMotorDetails(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MotorDetailsScreen(
          onOpenSchedule: () {
            setState(() => _currentTabIndex = 2);
          },
        ),
      ),
    );
  }

  void _openProtectionHub(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProtectionHubScreen(
          onOpenScenarios: () {
            setState(() => _currentTabIndex = 4);
          },
        ),
      ),
    );
  }

  void _showNotificationsDialog(BuildContext context, MotorProvider provider) {
    provider.markNotificationsAsRead();
    final strings = AppStrings.of(provider.currentLanguage);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Consumer<MotorProvider>(
          builder: (context, prov, _) {
            final notifs = prov.notifications;

            return Container(
              height: MediaQuery.of(context).size.height * 0.72,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                children: [
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 12, bottom: 8),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.warningLight,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.notifications_active_rounded,
                                  color: AppColors.warningDarkRed,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      strings.notificationCenterTitle,
                                      style: AppTextStyles.cardTitle(
                                        language: provider.currentLanguage,
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      strings.notificationSubtitle(notifs.length),
                                      style: AppTextStyles.subtitle(
                                        language: provider.currentLanguage,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (notifs.isNotEmpty)
                          TextButton(
                            onPressed: () => prov.clearNotifications(),
                            child: Text(
                              strings.clearAll,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.warningDarkRed,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.borderLight),
                  Expanded(
                    child: notifs.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: const BoxDecoration(
                                    color: AppColors.surfaceContainer,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.notifications_off_outlined,
                                    size: 32,
                                    color: AppColors.mutedSlate,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  strings.noNotifications,
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  strings.noNotificationsSubtitle,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.slateText,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            itemCount: notifs.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, index) {
                              final item = notifs[index];
                              final isCritical = item.isCritical || item.isTrip;

                              return Container(
                                decoration: BoxDecoration(
                                  color: isCritical
                                      ? AppColors.warningLight
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isCritical
                                        ? AppColors.primaryFixedDim
                                        : AppColors.borderLight,
                                    width: isCritical ? 1.4 : 1,
                                  ),
                                ),
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: isCritical
                                            ? AppColors.warningDarkRed
                                            : AppColors.activeGreen,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        isCritical
                                            ? Icons.power_off_rounded
                                            : Icons.info_outline_rounded,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item.title,
                                                  style: TextStyle(
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: isCritical
                                                        ? const Color(0xFF991B1B)
                                                        : AppColors.onSurface,
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: isCritical
                                                      ? const Color(0xFFFEE2E2)
                                                      : AppColors.infoBlueLight,
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  item.severity,
                                                  style: TextStyle(
                                                    fontSize: 9.5,
                                                    fontWeight: FontWeight.w900,
                                                    color: isCritical
                                                        ? AppColors
                                                            .warningDarkRed
                                                        : AppColors.infoBlue,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            item.message,
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              height: 1.35,
                                              color: AppColors.onSurface,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            item.timestamp.contains('T') &&
                                                    item.timestamp.length >= 19
                                                ? item.timestamp
                                                    .split('T')[1]
                                                    .substring(0, 8)
                                                : item.timestamp,
                                            style: const TextStyle(
                                              fontSize: 10.5,
                                              color: AppColors.slateText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showLanguageDialog(BuildContext context, MotorProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Text(
                    'Select Language / भाषा निवडा',
                    style: AppTextStyles.titleMd.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ...AppLanguage.values.map((lang) {
                  final isSelected = lang == provider.currentLanguage;
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      provider.setLanguage(lang);
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryFixed
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: isSelected
                            ? Border.all(
                                color:
                                    AppColors.primary.withValues(alpha: 0.35),
                                width: 1.2,
                              )
                            : null,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.language_rounded,
                            size: 20,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.slateText,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  lang.displayName,
                                  style: AppTextStyles.chipLabel(
                                    language: lang,
                                    fontSize: 15,
                                    fontWeight: isSelected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.onSurface,
                                  ),
                                ),
                                Text(
                                  lang == AppLanguage.marathi
                                      ? 'मराठी भाषा'
                                      : (lang == AppLanguage.hindi
                                          ? 'हिंदी भाषा'
                                          : 'English language'),
                                  style: AppTextStyles.bodySm,
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  String? _tabSubtitle(AppLanguage lang) {
    final s = AppStrings.of(lang);
    switch (_currentTabIndex) {
      case 0:
        return s.appTitle;
      case 1:
        return s.navMotors;
      case 2:
        return s.navSchedules;
      case 3:
        return s.navAnalytics;
      case 4:
        return s.navProfile;
      default:
        return s.appTitle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MotorProvider>();
    _maybeShowSafetyPopup(context, provider);
    final pendingTab = provider.pendingNavigationTab;
    if (pendingTab != null) {
      provider.clearPendingNavigationTab();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _selectTab(pendingTab);
      });
    }
    final openProtection = provider.pendingOpenProtection;
    if (openProtection) {
      provider.clearPendingOpenProtection();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openProtectionHub(context);
      });
    }
    final simState = provider.simulatorState;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    final motorUiState = MotorStateData(
      isMotorOn: simState.isMotorRunning,
      isPowerAvailable: simState.isPowerAvailable,
      isAutoStartEnabled: simState.autoStartEnabled,
      feedbackMessage: provider.feedbackMessage,
      isListening: provider.isListening,
      language: provider.currentLanguage,
    );

    final activeSchedules =
        provider.schedules.where((element) => element.enabled).length;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          Column(
            children: [
              // Sticky Red Branded AppBar (isolated repaint boundary)
              RepaintBoundary(
                child: AppHeader(
                  unreadCount: provider.unreadNotificationCount,
                  language: provider.currentLanguage,
                  subtitleOverride: _tabSubtitle(provider.currentLanguage),
                  isBackendOnline: provider.isBackendOnline,
                  onLogoTap: () => _selectTab(0),
                  onLanguageTap: () => _showLanguageDialog(context, provider),
                  onNotificationTap: () =>
                      _showNotificationsDialog(context, provider),
                  onProfileTap: () => _selectTab(4),
                ),
              ),

              // 5-Tab Content Body (lazy-mounted so startup renders only Home)
              Expanded(
                child: IndexedStack(
                  index: _currentTabIndex,
                  children: [
                    _HomeWithGreeting(
                      language: provider.currentLanguage,
                      onOpenAssistant: () {
                        provider.setCurrentScreen('assistant');
                        Navigator.of(context)
                            .push(
                              MaterialPageRoute(
                                builder: (_) => const FarmerAssistantScreen(),
                              ),
                            )
                            .whenComplete(() {
                          if (mounted) {
                            const names = [
                              'home',
                              'motors',
                              'schedules',
                              'analytics',
                              'profile',
                            ];
                            provider.setCurrentScreen(
                              _currentTabIndex < names.length
                                  ? names[_currentTabIndex]
                                  : 'home',
                            );
                          }
                        });
                      },
                      child: HomeDashboardScreen(
                        state: motorUiState,
                        isBackendOnline: provider.isBackendOnline,
                        nextToggleInSeconds: simState.nextToggleInSeconds,
                        cycleIntervalSeconds: simState.cycleIntervalSeconds,
                        electricalState: provider.electricalState,
                        historyEntries: provider.history,
                        userTranscript: provider.userTranscript,
                        assistantReply: provider.assistantReply,
                        safetyAlertMessage: provider.safetyAlertMessage,
                        activeSchedulesCount: activeSchedules,
                        onDismissSafetyAlert: () =>
                            provider.dismissSafetyAlert(),
                        onMotorToggle: (targetState) {
                          final cmd =
                              targetState ? 'मोटर चालू करा' : 'मोटर बंद करा';
                          provider.sendCommand(cmd);
                        },
                        onAutoStartToggle: () => provider.toggleAutoStart(),
                        onResetFault: () => provider.resetSimulation(),
                        onQuickQuery: (query) => provider.sendCommand(query),
                        onNavigateTab: _selectTab,
                        onOpenDetails: () {
                          provider.setSelectedMotorId('main');
                          provider.setCurrentScreen('motor_details');
                          _openMotorDetails(context);
                        },
                        onOpenProtection: () {
                          provider.setSelectedMotorId('main');
                          provider.setCurrentScreen('protection');
                          _openProtectionHub(context);
                        },
                        onPowerToggle: () => provider.configureSimulator(
                          powerStatus: simState.isPowerAvailable
                              ? 'UNAVAILABLE'
                              : 'AVAILABLE',
                          autoCycle: false,
                        ),
                      ),
                    ),
                    _visitedTabs.contains(1)
                        ? MotorsScreen(
                            simulatorState: simState,
                            electricalState: provider.electricalState,
                            isBackendOnline: provider.isBackendOnline,
                            language: provider.currentLanguage,
                            onOpenDetails: () => _openMotorDetails(context),
                            onOpenProtection: () => _openProtectionHub(context),
                            onRefresh: () {
                              provider.fetchStatus();
                              provider.fetchElectricalStatus();
                            },
                            onMotorToggle: (targetState) {
                              final cmd = targetState
                                  ? 'मोटर चालू करा'
                                  : 'मोटर बंद करा';
                              provider.sendCommand(cmd);
                            },
                          )
                        : const SizedBox.shrink(),
                    _visitedTabs.contains(2)
                        ? const ScheduleScreen()
                        : const SizedBox.shrink(),
                    _visitedTabs.contains(3)
                        ? AnalyticsScreen(
                            simulatorState: simState,
                            electricalState: provider.electricalState,
                            historyEntries: provider.history,
                            analyticsData: provider.analyticsData,
                            isBackendOnline: provider.isBackendOnline,
                            language: provider.currentLanguage,
                            onRangeChanged: (range) =>
                                provider.fetchAnalytics(range: range),
                            onClearHistory: () => provider.clearHistory(),
                            onRefresh: () {
                              provider.fetchHistory();
                              provider.fetchElectricalStatus();
                              provider.fetchAnalytics();
                            },
                          )
                        : const SizedBox.shrink(),
                    _visitedTabs.contains(4)
                        ? ProfileSettingsScreen(
                            simulatorState: simState,
                            isBackendOnline: provider.isBackendOnline,
                            baseUrl: provider.baseUrl,
                            currentLanguage: provider.currentLanguage,
                            isTtsEnabled: provider.voiceService.isTtsEnabled,
                            speechRate: provider.voiceService.ttsSpeechRate,
                            sessionId: provider.sessionId,
                            onRegenerateSession: () =>
                                provider.regenerateSession(),
                            scenarios: provider.availableScenarios,
                            currentScenarioId: provider.currentScenarioId,
                            onScenarioSelected: (scId) =>
                                provider.applyScenario(scId),
                            electricalState: provider.electricalState,
                            onLanguageChanged: (lang) =>
                                provider.setLanguage(lang),
                            onBaseUrlChanged: (url) =>
                                provider.setBaseUrl(url),
                            onPowerToggle: (val) => provider.configureSimulator(
                              powerStatus: val ? 'AVAILABLE' : 'UNAVAILABLE',
                            ),
                            onAutoCycleToggle: (val) =>
                                provider.configureSimulator(autoCycle: val),
                            onAutoStartToggle: (val) =>
                                provider.toggleAutoStart(enable: val),
                            onTtsToggle: (val) {
                              provider.voiceService.isTtsEnabled = val;
                              setState(() {});
                            },
                            onSpeechRateChanged: (val) {
                              provider.setTtsSpeechRate(val);
                              setState(() {});
                            },
                            onTestVoice: () => provider.testVoiceOutput(),
                            onResetSimulation: () =>
                                provider.resetSimulation(),
                            onOpenProtection: () => _openProtectionHub(context),
                            onLogout: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) => const LoginScreen(),
                                ),
                              );
                            },
                          )
                        : const SizedBox.shrink(),
                  ],
                ),
              ),
            ],
          ),

          // Curved Animated 5-Tab Bottom Navigation Bar (isolated repaint boundary)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: RepaintBoundary(
              child: CustomBottomNav(
                currentIndex: _currentTabIndex,
                language: provider.currentLanguage,
                onTabSelected: _selectTab,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeWithGreeting extends StatefulWidget {
  final AppLanguage language;
  final VoidCallback onOpenAssistant;
  final Widget child;

  const _HomeWithGreeting({
    required this.language,
    required this.onOpenAssistant,
    required this.child,
  });

  @override
  State<_HomeWithGreeting> createState() => _HomeWithGreetingState();
}

class _HomeWithGreetingState extends State<_HomeWithGreeting> {
  bool _dismissed = false;
  bool _isScrolled = false;
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _playWelcomeGreeting());
  }

  Future<void> _playWelcomeGreeting() async {
    if (!mounted || _dismissed) return;

    final prov = context.read<MotorProvider>();
    final langCode = prov.currentLanguage.code;
    setState(() => _isSpeaking = true);
    try {
      final bytes = await prov.getOrFetchGreetingAudio(langCode);
      if (!mounted || _dismissed) return;
      if (bytes != null && bytes.isNotEmpty) {
        await prov.voiceService.playAudioBytes(bytes);
      } else {
        final script = HomeFarmerGreeting.spokenScript(prov.currentLanguage);
        await prov.voiceService.speakReply(script, langCode);
      }
    } catch (_) {
      // Ignore TTS errors on headless/test environments
    } finally {
      if (mounted) {
        setState(() => _isSpeaking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.axis == Axis.vertical) {
              final nextScrolled = notification.metrics.pixels > 40;
              if (nextScrolled != _isScrolled) {
                setState(() => _isScrolled = nextScrolled);
              }
            }
            return false;
          },
          child: widget.child,
        ),
        Positioned(
          left: 10,
          bottom: 84,
          child: HomeFarmerGreeting(
            language: widget.language,
            isSpeaking: _isSpeaking,
            isScrolled: _isScrolled || _dismissed,
            onTapFarmer: widget.onOpenAssistant,
            onClose: () {
              context.read<MotorProvider>().voiceService.stopTts();
              setState(() {
                _dismissed = true;
                _isSpeaking = false;
              });
            },
          ),
        ),
      ],
    );
  }
}
