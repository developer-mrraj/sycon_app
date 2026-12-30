import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/motor_models.dart';
import '../models/motor_state.dart' show AppLanguage;

class ProfileSettingsScreen extends StatefulWidget {
  final SimulatorState simulatorState;
  final bool isBackendOnline;
  final String baseUrl;
  final AppLanguage currentLanguage;
  final bool isTtsEnabled;
  final double speechRate;
  final String sessionId;
  final VoidCallback? onRegenerateSession;
  final List<ScenarioItem> scenarios;
  final String currentScenarioId;
  final ValueChanged<String>? onScenarioSelected;
  final ElectricalState? electricalState;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final ValueChanged<String> onBaseUrlChanged;
  final ValueChanged<bool> onPowerToggle;
  final ValueChanged<bool> onAutoCycleToggle;
  final ValueChanged<bool> onAutoStartToggle;
  final ValueChanged<bool> onTtsToggle;
  final ValueChanged<double> onSpeechRateChanged;
  final VoidCallback onTestVoice;
  final VoidCallback onResetSimulation;
  final VoidCallback onOpenProtection;
  final VoidCallback? onLogout;

  const ProfileSettingsScreen({
    super.key,
    required this.simulatorState,
    required this.isBackendOnline,
    required this.baseUrl,
    required this.currentLanguage,
    required this.isTtsEnabled,
    required this.speechRate,
    required this.sessionId,
    this.onRegenerateSession,
    required this.scenarios,
    required this.currentScenarioId,
    this.onScenarioSelected,
    this.electricalState,
    required this.onLanguageChanged,
    required this.onBaseUrlChanged,
    required this.onPowerToggle,
    required this.onAutoCycleToggle,
    required this.onAutoStartToggle,
    required this.onTtsToggle,
    required this.onSpeechRateChanged,
    required this.onTestVoice,
    required this.onResetSimulation,
    required this.onOpenProtection,
    this.onLogout,
  });

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  late final TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.baseUrl);
  }

  @override
  void didUpdateWidget(covariant ProfileSettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.baseUrl != widget.baseUrl) {
      _urlController.text = widget.baseUrl;
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(widget.currentLanguage);
    final sim = widget.simulatorState;

    return Container(
      color: AppColors.surface,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 160),
        children: [
          // 1. OPERATOR PROFILE HERO CARD
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.borderLight),
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkSlate.withValues(alpha: 0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.primary, AppColors.primaryLight],
                              begin: Alignment.bottomLeft,
                              end: Alignment.topRight,
                            ),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text(
                              'RP',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: -3,
                          bottom: -3,
                          child: Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: widget.isBackendOnline
                                  ? AppColors.activeGreen
                                  : AppColors.alertAmber,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 10,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  strings.farmerProfileTitle,
                                  style: const TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.onSurface,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: widget.isBackendOnline
                                      ? AppColors.activeGreenLight
                                      : AppColors.alertAmberLight,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  widget.isBackendOnline
                                      ? strings.profileActiveBadge
                                      : strings.profileLocalBadge,
                                  style: AppTextStyles.chipLabel(
                                    language: widget.currentLanguage,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: widget.isBackendOnline
                                        ? AppColors.activeGreenDark
                                        : AppColors.alertAmberDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            strings.pumpControllerLabel,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.slateText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 8),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: Column(
                          children: [
                            Text(
                              strings.farmLocationLabel,
                              style: AppTextStyles.subtitle(
                                language: widget.currentLanguage,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: AppColors.mutedSlate,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'East Field Sector 4',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 8),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: Column(
                          children: [
                            Text(
                              strings.sessionIdShortLabel,
                              style: AppTextStyles.subtitle(
                                language: widget.currentLanguage,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: AppColors.mutedSlate,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.sessionId.length > 14
                                  ? '${widget.sessionId.substring(0, 14)}…'
                                  : widget.sessionId,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.headingSlate,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 2. LIGHT-THEME PROTECTION HUB CARD (consistent with Sycon Agro theme)
          InkWell(
            onTap: widget.onOpenProtection,
            borderRadius: BorderRadius.circular(22),
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkSlate.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primaryFixed,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.primaryFixedDim),
                    ),
                    child: const Icon(
                      Icons.shield_rounded,
                      color: AppColors.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Flexible(
                              child: Text(
                                'Protection Hub',
                                style: TextStyle(
                                  color: AppColors.onSurface,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w900,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryFixed,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                strings.guardsBadge,
                                style: AppTextStyles.chipLabel(
                                  language: widget.currentLanguage,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          strings.protectionHubSubtitle,
                          style: AppTextStyles.subtitle(
                            language: widget.currentLanguage,
                            fontSize: 11.5,
                            color: AppColors.slateText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.headingSlate,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // 3. PREFERENCES: LANGUAGE & VOICE TTS
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.preferencesSectionTitle,
                  style: AppTextStyles.subtitle(
                    language: widget.currentLanguage,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.mutedSlate,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  strings.appLanguageLabel,
                  style: AppTextStyles.cardTitle(
                    language: widget.currentLanguage,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: AppLanguage.values.map((lang) {
                      final active = lang == widget.currentLanguage;
                      return Expanded(
                        child: InkWell(
                          onTap: () => widget.onLanguageChanged(lang),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: active ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: active
                                  ? [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.05),
                                        blurRadius: 4,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Center(
                              child: Text(
                                lang.displayName,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: active
                                      ? FontWeight.w900
                                      : FontWeight.w600,
                                  color: active
                                      ? AppColors.primary
                                      : AppColors.slateText,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const Divider(height: 20, color: AppColors.borderLight),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: widget.isTtsEnabled,
                  onChanged: widget.onTtsToggle,
                  activeTrackColor: AppColors.activeGreen,
                  activeThumbColor: Colors.white,
                  title: Text(
                    strings.ttsTitle,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  subtitle: Text(
                    strings.ttsSubtitle,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
                if (widget.isTtsEnabled) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          strings.speakingSpeed,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.speechRate <= 0.45
                            ? strings.speedSlow
                            : (widget.speechRate <= 0.55
                                ? strings.speedNormal
                                : strings.speedFast),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: widget.speechRate.clamp(0.30, 0.70),
                    min: 0.30,
                    max: 0.70,
                    divisions: 4,
                    activeColor: AppColors.primary,
                    onChanged: widget.onSpeechRateChanged,
                  ),
                  OutlinedButton.icon(
                    onPressed: widget.onTestVoice,
                    icon: const Icon(Icons.volume_up_rounded, size: 17),
                    label: Text(strings.testVoiceButton),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      minimumSize: const Size.fromHeight(38),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 4. BACKEND SERVER URL & SESSION ISOLATION
          _SectionCard(
            title: strings.serverSectionHeader.toUpperCase(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.isBackendOnline
                            ? AppColors.activeGreen
                            : AppColors.alertAmber,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        widget.isBackendOnline
                            ? strings.backendConnectedLabel
                            : strings.backendOfflineLabel,
                        style: AppTextStyles.subtitle(
                          language: widget.currentLanguage,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: widget.isBackendOnline
                              ? AppColors.activeGreenDark
                              : AppColors.alertAmberDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 38,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: TextField(
                          controller: _urlController,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.onSurface,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 38,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () =>
                            widget.onBaseUrlChanged(_urlController.text.trim()),
                        child: Text(
                          strings.save,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _QuickUrlChip(
                      label: 'Render Cloud',
                      url: 'https://smart-motor-assistant.onrender.com',
                      controller: _urlController,
                      onApply: widget.onBaseUrlChanged,
                    ),
                    _QuickUrlChip(
                      label: 'LAN 192.168.1.6',
                      url: 'http://192.168.1.6:8080',
                      controller: _urlController,
                      onApply: widget.onBaseUrlChanged,
                    ),
                    _QuickUrlChip(
                      label: 'Android 10.0.2.2',
                      url: 'http://10.0.2.2:8080',
                      controller: _urlController,
                      onApply: widget.onBaseUrlChanged,
                    ),
                    _QuickUrlChip(
                      label: 'localhost:8080',
                      url: 'http://localhost:8080',
                      controller: _urlController,
                      onApply: widget.onBaseUrlChanged,
                    ),
                  ],
                ),
                const Divider(height: 20, color: AppColors.borderLight),
                Text(
                  strings.sessionIdTitle,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          widget.sessionId,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy_rounded,
                            size: 16, color: AppColors.primary),
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          Clipboard.setData(
                              ClipboardData(text: widget.sessionId));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Session ID copied'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                if (widget.onRegenerateSession != null) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: widget.onRegenerateSession,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: Text(strings.regenerateSessionButton),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.headingSlate,
                      side: const BorderSide(color: AppColors.borderLight),
                      minimumSize: const Size.fromHeight(36),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 5. SCENARIO TESTING SANDBOX (V01–V15)
          _SectionCard(
            title: strings.scenarioSandboxTitle.toUpperCase(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.scenarioSandboxSubtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.slateText,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: widget.scenarios
                              .any((s) => s.id == widget.currentScenarioId)
                          ? widget.currentScenarioId
                          : (widget.scenarios.isNotEmpty
                              ? widget.scenarios.first.id
                              : null),
                      hint: const Text(
                        'Connect backend to load scenarios V01–V15',
                        style: TextStyle(fontSize: 12),
                      ),
                      items: widget.scenarios
                          .map((sc) => DropdownMenuItem(
                                value: sc.id,
                                child: Text(
                                  '${sc.id}: ${sc.title}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: widget.onScenarioSelected != null
                          ? (v) {
                              if (v != null) widget.onScenarioSelected!(v);
                            }
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 6. SIMULATOR OVERRIDE CONTROLS
          _SectionCard(
            title: strings.simulatorControlsHeader.toUpperCase(),
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: sim.isPowerAvailable,
                  onChanged: widget.onPowerToggle,
                  activeTrackColor: AppColors.activeGreen,
                  activeThumbColor: Colors.white,
                  title: Text(
                    strings.simulatedPowerTitle,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    sim.isPowerAvailable
                        ? strings.powerAvailableSubtitle
                        : strings.powerUnavailableSubtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: sim.isPowerAvailable
                          ? AppColors.activeGreenDark
                          : AppColors.warningDarkRed,
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppColors.borderLight),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: sim.autoCycleEnabled,
                  onChanged: widget.onAutoCycleToggle,
                  activeTrackColor: AppColors.primary,
                  activeThumbColor: Colors.white,
                  title: Text(
                    strings.autoCycleTitle,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    strings.autoCycleSubtitle(sim.nextToggleInSeconds),
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
                const Divider(height: 1, color: AppColors.borderLight),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: sim.autoStartEnabled,
                  onChanged: widget.onAutoStartToggle,
                  activeTrackColor: AppColors.activeGreen,
                  activeThumbColor: Colors.white,
                  title: Text(
                    strings.autoStartSettingTitle,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    sim.autoStartEnabled
                        ? (sim.isPowerAvailable
                            ? strings.autoStartSettingActive
                            : strings.autoStartSettingWaiting)
                        : strings.autoStartSettingOff,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
                const Divider(height: 12, color: AppColors.borderLight),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: widget.onResetSimulation,
                    icon: const Icon(Icons.restore_rounded, size: 18),
                    label: Text(strings.resetSimulatorButton),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.warningDarkRed,
                      backgroundColor: AppColors.warningLight,
                      side: const BorderSide(color: AppColors.primaryFixedDim),
                      minimumSize: const Size.fromHeight(40),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 7. Brand Footer Card (matches UNICON AGRO profile card)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Row(
              children: [
                Container(
                  width: 62,
                  height: 40,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Image.asset(
                    'assets/images/unicon-agro-logo.png',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'UNICON AGRO CONTROLS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        'Universal Controls · Sangli, Maharashtra',
                        style: AppTextStyles.labelSm.copyWith(
                          fontSize: 10.5,
                          color: AppColors.slateText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (widget.onLogout != null) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: widget.onLogout,
              icon: const Icon(Icons.logout_rounded, size: 19),
              label: Text(
                strings.logoutBtnLabel,
                style: AppTextStyles.chipLabel(
                  language: widget.currentLanguage,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.warningDarkRed,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.warningDarkRed,
                backgroundColor: AppColors.warningLight,
                side: const BorderSide(color: AppColors.primaryFixedDim),
                minimumSize: const Size.fromHeight(42),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              color: AppColors.mutedSlate,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _QuickUrlChip extends StatelessWidget {
  final String label;
  final String url;
  final TextEditingController controller;
  final ValueChanged<String> onApply;

  const _QuickUrlChip({
    required this.label,
    required this.url,
    required this.controller,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = controller.text.trim() == url;
    return ActionChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          color: isSelected ? AppColors.primary : AppColors.headingSlate,
        ),
      ),
      backgroundColor: isSelected ? AppColors.primaryFixed : Colors.white,
      side: BorderSide(
        color: isSelected ? AppColors.primaryFixedDim : AppColors.borderLight,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      visualDensity: VisualDensity.compact,
      onPressed: () {
        controller.text = url;
        onApply(url);
      },
    );
  }
}
