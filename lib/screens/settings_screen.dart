import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/motor_models.dart';
import '../models/motor_state.dart' show AppLanguage;

class SettingsScreen extends StatefulWidget {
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
  final ValueChanged<bool>? onAutoStartToggle;
  final ValueChanged<bool> onTtsToggle;
  final ValueChanged<double>? onSpeechRateChanged;
  final VoidCallback? onTestVoice;
  final VoidCallback? onResetSimulation;

  const SettingsScreen({
    super.key,
    required this.simulatorState,
    required this.isBackendOnline,
    required this.baseUrl,
    required this.currentLanguage,
    required this.isTtsEnabled,
    this.speechRate = 0.44,
    this.sessionId = '',
    this.onRegenerateSession,
    this.scenarios = const [],
    this.currentScenarioId = 'V01',
    this.onScenarioSelected,
    this.electricalState,
    required this.onLanguageChanged,
    required this.onBaseUrlChanged,
    required this.onPowerToggle,
    required this.onAutoCycleToggle,
    this.onAutoStartToggle,
    required this.onTtsToggle,
    this.onSpeechRateChanged,
    this.onTestVoice,
    this.onResetSimulation,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.baseUrl);
  }

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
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

    return Container(
      color: AppColors.surface,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        children: [
          Text(
            strings.settingsHeader,
            style: AppTextStyles.header(
              language: widget.currentLanguage,
              fontSize: (widget.currentLanguage == AppLanguage.marathi ||
                      widget.currentLanguage == AppLanguage.hindi)
                  ? 18.5
                  : 18.0,
              fontWeight: FontWeight.w600,
              color: AppColors.headingNavy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            strings.isMarathi
                ? 'गो बॅकएंड जोडणी आणि सिम्युलेटर नियंत्रण'
                : (strings.isHindi
                    ? 'गो बैकएंड कनेक्शन और सिमुलेटर नियंत्रण'
                    : 'Go Backend Connection & Simulator Controls'),
            style: AppTextStyles.subtitle(
              language: widget.currentLanguage,
              fontSize: 12.5,
              color: AppColors.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 16),

          // 1. Backend Server Connection Card
          _buildSectionHeader(strings.serverSectionHeader),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: widget.isBackendOnline
                    ? AppColors.activeGreen.withValues(alpha: 0.4)
                    : AppColors.borderLight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.onSurface.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.isBackendOnline
                            ? AppColors.activeGreen
                            : AppColors.secondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.isBackendOnline
                            ? (strings.isMarathi
                                ? 'गो बॅकएंड जोडणी सक्रिय (200 OK)'
                                : (strings.isHindi
                                    ? 'गो बैकएंड कनेक्टेड (200 OK)'
                                    : 'Go Backend Connected (200 OK)'))
                            : (strings.isMarathi
                                ? 'ऑफलाइन (लोकल सिम्युलेटर मोड)'
                                : (strings.isHindi
                                    ? 'ऑफलाइन (लोकल सिमुलेटर मोड)'
                                    : 'Offline (Local Simulator Mode)')),
                        style: AppTextStyles.labelMd.copyWith(
                          fontWeight: FontWeight.w700,
                          color: widget.isBackendOnline
                              ? AppColors.activeGreen
                              : AppColors.secondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  strings.isMarathi
                      ? 'बॅकएंड API URL:'
                      : (strings.isHindi ? 'बैकएंड API URL:' : 'Base API URL:'),
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: TextField(
                          controller: _urlController,
                          style: AppTextStyles.bodyMd,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryContainer,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        widget.onBaseUrlChanged(_urlController.text.trim());
                      },
                      child: Text(strings.save),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  children: [
                    ActionChip(
                      label: const Text('Render Cloud (onrender.com)',
                          style: TextStyle(fontSize: 11)),
                      onPressed: () {
                        _urlController.text =
                            'https://smart-motor-assistant.onrender.com';
                        widget.onBaseUrlChanged(
                            'https://smart-motor-assistant.onrender.com');
                      },
                    ),
                    ActionChip(
                      label: const Text('LAN (192.168.1.6:8080)',
                          style: TextStyle(fontSize: 11)),
                      onPressed: () {
                        _urlController.text = 'http://192.168.1.6:8080';
                        widget.onBaseUrlChanged('http://192.168.1.6:8080');
                      },
                    ),
                    ActionChip(
                      label: const Text('Android (10.0.2.2:8080)',
                          style: TextStyle(fontSize: 11)),
                      onPressed: () {
                        _urlController.text = 'http://10.0.2.2:8080';
                        widget.onBaseUrlChanged('http://10.0.2.2:8080');
                      },
                    ),
                    ActionChip(
                      label: const Text('iOS/Mac (localhost:8080)',
                          style: TextStyle(fontSize: 11)),
                      onPressed: () {
                        _urlController.text = 'http://localhost:8080';
                        widget.onBaseUrlChanged('http://localhost:8080');
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 1b. Multi-Phone Device Session Isolation (X-Session-ID)
          _buildSectionHeader(strings.sessionIdTitle),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderLight),
              boxShadow: [
                BoxShadow(
                  color: AppColors.onSurface.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE9FE),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.phonelink_ring_rounded,
                        color: Color(0xFF7C3AED),
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.sessionIdSubtitle,
                            style: AppTextStyles.bodySm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          widget.sessionId.isNotEmpty
                              ? widget.sessionId
                              : 'Generating session...',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy_rounded, size: 18, color: AppColors.primary),
                        tooltip: 'Copy Session ID',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          if (widget.sessionId.isNotEmpty) {
                            Clipboard.setData(ClipboardData(text: widget.sessionId));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Session ID copied to clipboard'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                if (widget.onRegenerateSession != null)
                  OutlinedButton.icon(
                    onPressed: widget.onRegenerateSession,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: Text(
                      strings.regenerateSessionButton,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF7C3AED),
                      side: const BorderSide(color: Color(0xFF7C3AED)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      minimumSize: const Size.fromHeight(38),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 1c. Electrical Simulation Scenarios (V01 to V15) Testing Sandbox
          _buildSectionHeader(strings.scenarioSandboxTitle),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderLight),
              boxShadow: [
                BoxShadow(
                  color: AppColors.onSurface.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.scenarioSandboxSubtitle,
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                // Dropdown of all 15 scenarios
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: widget.scenarios.any((s) => s.id == widget.currentScenarioId)
                          ? widget.currentScenarioId
                          : (widget.scenarios.isNotEmpty ? widget.scenarios.first.id : null),
                      icon: const Icon(Icons.arrow_drop_down_rounded, color: AppColors.primary),
                      items: widget.scenarios.map((sc) {
                        return DropdownMenuItem<String>(
                          value: sc.id,
                          child: Text(
                            '${sc.id}: ${sc.title}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: widget.onScenarioSelected != null
                          ? (val) {
                              if (val != null) widget.onScenarioSelected!(val);
                            }
                          : null,
                    ),
                  ),
                ),
                if (widget.scenarios.any((s) => s.id == widget.currentScenarioId)) ...[
                  const SizedBox(height: 8),
                  Builder(builder: (ctx) {
                    final current = widget.scenarios.firstWhere((s) => s.id == widget.currentScenarioId);
                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Expected Diagnosis:',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            current.expectedDiagnosis.isNotEmpty
                                ? current.expectedDiagnosis
                                : current.description,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF334155),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 2. Language Selection
          _buildSectionHeader(strings.languageSectionHeader),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              children: AppLanguage.values.map((lang) {
                final isSelected = lang == widget.currentLanguage;
                return ListTile(
                  title: Text(
                    lang.displayName,
                    style: AppTextStyles.labelLg.copyWith(
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.onSurface,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primary,
                        )
                      : null,
                  onTap: () => widget.onLanguageChanged(lang),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 20),

          // 3. Simulator Controls (Overrides via POST /api/v1/simulation/config)
          _buildSectionHeader(strings.simulatorControlsHeader),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  value: widget.simulatorState.isPowerAvailable,
                  onChanged: (val) => widget.onPowerToggle(val),
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.primaryContainer,
                  title: Text(
                    strings.simulatedPowerTitle,
                    style: AppTextStyles.labelLg.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    widget.simulatorState.isPowerAvailable
                        ? strings.powerAvailableSubtitle
                        : strings.powerUnavailableSubtitle,
                    style: AppTextStyles.bodySm.copyWith(
                      color: widget.simulatorState.isPowerAvailable
                          ? AppColors.tertiary
                          : AppColors.warningRed,
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppColors.borderLight),
                SwitchListTile(
                  value: widget.simulatorState.autoCycleEnabled,
                  onChanged: (val) => widget.onAutoCycleToggle(val),
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.primaryContainer,
                  title: Text(
                    strings.autoCycleTitle,
                    style: AppTextStyles.labelLg.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    strings.autoCycleSubtitle(widget.simulatorState.nextToggleInSeconds),
                    style: AppTextStyles.bodySm,
                  ),
                ),
                const Divider(height: 1, color: AppColors.borderLight),
                SwitchListTile(
                  value: widget.simulatorState.autoStartEnabled,
                  onChanged: widget.onAutoStartToggle != null
                      ? (val) => widget.onAutoStartToggle!(val)
                      : null,
                  activeThumbColor: Colors.white,
                  activeTrackColor: const Color(0xFF16A34A),
                  title: Text(
                    strings.autoStartSettingTitle,
                    style: AppTextStyles.labelLg.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    widget.simulatorState.autoStartEnabled
                        ? (widget.simulatorState.isPowerAvailable
                            ? strings.autoStartSettingActive
                            : strings.autoStartSettingWaiting)
                        : strings.autoStartSettingOff,
                    style: AppTextStyles.bodySm.copyWith(
                      color: widget.simulatorState.autoStartEnabled
                          ? const Color(0xFF15803D)
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppColors.borderLight),
                SwitchListTile(
                  value: widget.isTtsEnabled,
                  onChanged: (val) => widget.onTtsToggle(val),
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.primaryContainer,
                  title: Text(
                    strings.ttsTitle,
                    style: AppTextStyles.labelLg.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    strings.ttsSubtitle,
                    style: AppTextStyles.bodySm,
                  ),
                ),
                if (widget.isTtsEnabled) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                strings.speakingSpeed,
                                style: AppTextStyles.labelMd.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              widget.speechRate <= 0.45
                                  ? strings.speedSlow
                                  : (widget.speechRate <= 0.55 ? strings.speedNormal : strings.speedFast),
                              style: AppTextStyles.bodySm.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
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
                          inactiveColor: AppColors.surfaceContainerHigh,
                          label: widget.speechRate <= 0.45 ? strings.speedSlow : strings.speedNormal,
                          onChanged: widget.onSpeechRateChanged,
                        ),
                        const SizedBox(height: 4),
                        OutlinedButton.icon(
                          onPressed: widget.onTestVoice,
                          icon: const Icon(Icons.volume_up_rounded, size: 18),
                          label: Text(strings.testVoiceButton),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            minimumSize: const Size.fromHeight(40),
                          ),
                        ),
                        const SizedBox(height: 6),
                      ],
                    ),
                  ),
                ],
                if (widget.onResetSimulation != null) ...[
                  const Divider(height: 1, color: AppColors.borderLight),
                  ListTile(
                    leading: const Icon(
                      Icons.restore_rounded,
                      color: AppColors.warningRed,
                    ),
                    title: Text(
                      strings.resetSimulatorButton,
                      style: AppTextStyles.labelLg.copyWith(
                        color: AppColors.warningRed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      strings.isMarathi
                          ? 'वीज आणि मोटर पूर्ववत करा'
                          : (strings.isHindi
                              ? 'बिजली और मोटर रीसेट करें'
                              : 'Resets power and motor states to defaults'),
                      style: AppTextStyles.bodySm,
                    ),
                    onTap: widget.onResetSimulation,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 4. Controller & Diagnostics
          _buildSectionHeader(
            strings.isMarathi
                ? 'निदान आणि एंडपॉइंट्स'
                : (strings.isHindi ? 'निदान एवं एंडपॉइंट्स' : 'Diagnostics & Endpoints'),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              children: [
                _buildInfoTile('Chat Endpoint', 'POST /api/v1/assistant/chat'),
                const Divider(height: 1, color: AppColors.borderLight),
                _buildInfoTile('Status Endpoint', 'GET /api/v1/simulation/status'),
                const Divider(height: 1, color: AppColors.borderLight),
                _buildInfoTile('History Endpoint', 'GET /api/v1/assistant/history'),
                const Divider(height: 1, color: AppColors.borderLight),
                _buildInfoTile('Diagnostics Endpoint', 'GET /api/v1/diagnostics/status'),
                const Divider(height: 1, color: AppColors.borderLight),
                _buildInfoTile(
                  '3-Phase (R / Y / B)',
                  !widget.simulatorState.isPowerAvailable
                      ? '0V / 0V / 0V (Power Cut)'
                      : '${widget.electricalState?.r.voltage.toInt() ?? 230}V / ${widget.electricalState?.y.voltage.toInt() ?? 228}V / ${widget.electricalState?.b.voltage.toInt() ?? 232}V',
                ),
                const Divider(height: 1, color: AppColors.borderLight),
                _buildInfoTile(
                  'NEMA Imbalance',
                  !widget.simulatorState.isPowerAvailable
                      ? '0.0% (Outage)'
                      : '${widget.electricalState?.voltageImbalancePct.toStringAsFixed(1) ?? '0.8'}%',
                ),
                const Divider(height: 1, color: AppColors.borderLight),
                _buildInfoTile(
                  strings.isMarathi
                      ? 'मोटर स्थिती'
                      : (strings.isHindi ? 'मोटर स्थिति' : 'Motor State'),
                  widget.simulatorState.motorStatus == 'RUNNING'
                      ? strings.motorRunning
                      : strings.motorOff,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
      child: Text(
        title,
        style: AppTextStyles.labelSm.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.onSurfaceVariant,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _buildInfoTile(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: AppTextStyles.labelMd.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
