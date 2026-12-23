import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/motor_models.dart';
import '../models/motor_state.dart';
import '../widgets/animated_pump_view.dart';
import '../widgets/quick_commands_bar.dart';

class HomeDashboardScreen extends StatelessWidget {
  final MotorStateData state;
  final bool isBackendOnline;
  final int nextToggleInSeconds;
  final int cycleIntervalSeconds;
  final ElectricalState? electricalState;
  final List<HistoryEntry> historyEntries;
  final String userTranscript;
  final String assistantReply;
  final String? safetyAlertMessage;
  final int activeSchedulesCount;
  final VoidCallback? onDismissSafetyAlert;
  final ValueChanged<bool> onMotorToggle;
  final VoidCallback onAutoStartToggle;
  final VoidCallback onResetFault;
  final ValueChanged<String> onQuickQuery;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onOpenDetails;
  final VoidCallback onOpenProtection;

  const HomeDashboardScreen({
    super.key,
    required this.state,
    this.isBackendOnline = false,
    this.nextToggleInSeconds = 0,
    this.cycleIntervalSeconds = 30,
    this.electricalState,
    this.historyEntries = const [],
    this.userTranscript = '',
    this.assistantReply = '',
    this.safetyAlertMessage,
    this.activeSchedulesCount = 1,
    this.onDismissSafetyAlert,
    required this.onMotorToggle,
    required this.onAutoStartToggle,
    required this.onResetFault,
    required this.onQuickQuery,
    required this.onNavigateTab,
    required this.onOpenDetails,
    required this.onOpenProtection,
  });

  double get _avgVoltage {
    if (!state.isPowerAvailable) return 0;
    final e = electricalState;
    if (e == null) return 415;
    final active = [e.r.voltage, e.y.voltage, e.b.voltage].where((v) => v > 0);
    if (active.isEmpty) return 0;
    // Backend gives phase voltage (~230V) or line voltage (~415V); display as-is
    return active.reduce((a, b) => a + b) / active.length;
  }

  double get _rVolt =>
      state.isPowerAvailable ? (electricalState?.r.voltage ?? 230) : 0;
  double get _yVolt =>
      state.isPowerAvailable ? (electricalState?.y.voltage ?? 228) : 0;
  double get _bVolt =>
      state.isPowerAvailable ? (electricalState?.b.voltage ?? 232) : 0;

  bool get _rLive =>
      state.isPowerAvailable && (electricalState?.r.available ?? true) && _rVolt > 0;
  bool get _yLive =>
      state.isPowerAvailable && (electricalState?.y.available ?? true) && _yVolt > 0;
  bool get _bLive =>
      state.isPowerAvailable && (electricalState?.b.available ?? true) && _bVolt > 0;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(state.language);
    final isRunning = state.isMotorOn;
    final isPowerCut = !state.isPowerAvailable;
    final livePhases = (_rLive ? 1 : 0) + (_yLive ? 1 : 0) + (_bLive ? 1 : 0);
    final faults = electricalState?.activeFaults ?? const [];
    final currentAmps = isRunning ? (electricalState?.currentAmps ?? 8.4) : 0.0;
    final freqHz = isPowerCut ? 0.0 : (electricalState?.frequencyHz ?? 50.0);
    final tempC = electricalState?.temperatureCelsius ?? 38.0;
    final loadPct = (currentAmps / 12.0).clamp(0.0, 1.0);
    final cycleDenom = cycleIntervalSeconds <= 0 ? 30 : cycleIntervalSeconds;
    final progress = (nextToggleInSeconds / cycleDenom).clamp(0.0, 1.0);

    return Container(
      color: AppColors.surface,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Dashboard Header with Live Backend Chip
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.farmDashboardEyebrow,
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.7,
                          fontSize: 10.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        strings.farmTitle,
                        style: AppTextStyles.header(
                          language: state.language,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        strings.borewellSubtitle,
                        style: AppTextStyles.subtitle(
                          language: state.language,
                          fontSize: 11.5,
                          color: AppColors.slateText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => onNavigateTab(1),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderLight),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.darkSlate.withValues(alpha: 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isBackendOnline
                                ? AppColors.activeGreen
                                : AppColors.alertAmber,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isBackendOnline
                                  ? strings.liveApiLabel
                                  : strings.localSimLabel,
                              style: AppTextStyles.chipLabel(
                                language: state.language,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppColors.onSurface,
                              ).copyWith(height: 1.15),
                            ),
                            Text(
                              isRunning
                                  ? strings.oneRunningLabel
                                  : strings.standbyLabel,
                              style: AppTextStyles.subtitle(
                                language: state.language,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: isRunning
                                    ? AppColors.activeGreenDark
                                    : AppColors.slateText,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 15,
                          color: AppColors.mutedSlate,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 2. HERO MAIN PUMP SHOWCASE CARD (Safety alerts now show as popup card so layout never shifts)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: isRunning
                      ? AppColors.activeGreen.withValues(alpha: 0.35)
                      : AppColors.borderLight,
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkSlate.withValues(alpha: 0.06),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title & Running Badge
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Main Pump',
                                style: AppTextStyles.headlineMd.copyWith(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w900,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                '5.0 HP',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.onSecondaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: isRunning
                              ? AppColors.activeGreenSoft
                              : AppColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: isRunning
                                ? const Color(0xFFA7F3D0)
                                : AppColors.borderLight,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isRunning
                                    ? AppColors.activeGreen
                                    : AppColors.mutedSlate,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isRunning ? strings.motorRunning : strings.motorOff,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.2,
                                color: isRunning
                                    ? AppColors.activeGreenDark
                                    : AppColors.slateText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Compact R / Y / B live phase bulb indicators (no duplicate voltage text)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        _MiniPhasePill(
                          label: 'R',
                          isLive: _rLive,
                          color: const Color(0xFFEF4444),
                        ),
                        const SizedBox(width: 6),
                        _MiniPhasePill(
                          label: 'Y',
                          isLive: _yLive,
                          color: const Color(0xFFF59E0B),
                        ),
                        const SizedBox(width: 6),
                        _MiniPhasePill(
                          label: 'B',
                          isLive: _bLive,
                          color: const Color(0xFF2563EB),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(
                            color: isPowerCut
                                ? AppColors.warningLight
                                : AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isPowerCut
                                  ? AppColors.primaryFixedDim
                                  : AppColors.borderLight,
                            ),
                          ),
                          child: Text(
                            isPowerCut
                                ? '${strings.powerCutShort} · ${electricalState?.scenarioId ?? 'V06'}'
                                : '$livePhases/3 ${strings.phaseWord} · ${electricalState?.scenarioId ?? 'V01'}',
                            style: AppTextStyles.chipLabel(
                              language: state.language,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: isPowerCut
                                  ? AppColors.warningDarkRed
                                  : AppColors.headingSlate,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Center Stage: Pump Photo + Live Countdown Donut Ring
                  Row(
                    children: [
                      Expanded(
                        flex: 7,
                        child: AnimatedPumpView(
                          isRunning: isRunning,
                          height: 142,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 4,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 96,
                              height: 96,
                              child: CustomPaint(
                                painter: _DonutRingPainter(
                                  progress: isRunning
                                      ? progress
                                      : (isPowerCut ? 0 : 0.15),
                                  color: isPowerCut
                                      ? AppColors.warningRed
                                      : (isRunning
                                          ? AppColors.activeGreen
                                          : AppColors.mutedSlate),
                                ),
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        strings.nextLabel,
                                        style: AppTextStyles.subtitle(
                                          language: state.language,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.mutedSlate,
                                          height: 1.15,
                                        ),
                                      ),
                                      Text(
                                        '${nextToggleInSeconds}s',
                                        style: AppTextStyles.telemetryNum(
                                          fontSize: 18,
                                          color: AppColors.onSurface,
                                        ),
                                      ),
                                      Text(
                                        strings.cycleLabel,
                                        style: AppTextStyles.subtitle(
                                          language: state.language,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.slateText,
                                          height: 1.15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 4 Telemetry Metric Tiles (Real ElectricalState values — single source of truth)
                  Row(
                    children: [
                      Expanded(
                        child: _TelemetryTile(
                          bgColor: const Color(0xFFFFFBEB),
                          borderColor: const Color(0xFFFDE68A),
                          iconBg: const Color(0xFFFEF3C7),
                          iconColor: AppColors.alertAmberDark,
                          icon: Icons.bolt_rounded,
                          label: strings.voltageLabel,
                          value: '${_avgVoltage.round()}V',
                          sub: isPowerCut
                              ? strings.cutOffLabel
                              : strings.avgPerPhaseLabel,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: _TelemetryTile(
                          bgColor: const Color(0xFFECFDF5),
                          borderColor: const Color(0xFFA7F3D0),
                          iconBg: const Color(0xFFD1FAE5),
                          iconColor: AppColors.activeGreenDark,
                          icon: Icons.show_chart_rounded,
                          label: strings.currentLabel,
                          value: '${currentAmps.toStringAsFixed(1)} A',
                          sub: strings.loadPctLabel((loadPct * 100).round()),
                          barProgress: loadPct,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: _TelemetryTile(
                          bgColor: const Color(0xFFEFF6FF),
                          borderColor: const Color(0xFFBFDBFE),
                          iconBg: const Color(0xFFDBEAFE),
                          iconColor: AppColors.infoBlue,
                          icon: Icons.waves_rounded,
                          label: strings.freqLabel,
                          value: freqHz.toStringAsFixed(1),
                          sub: 'Hz',
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: _TelemetryTile(
                          bgColor: const Color(0xFFFEF2F2),
                          borderColor: const Color(0xFFFECACA),
                          iconBg: const Color(0xFFFEE2E2),
                          iconColor: AppColors.primary,
                          icon: Icons.thermostat_rounded,
                          label: strings.tempLabel,
                          value: '${tempC.round()}°C',
                          sub: faults.isEmpty
                              ? strings.normalLabel
                              : strings.faultCountLabel(faults.length),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 4 Tactile Control Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: _ControlActionBtn(
                          label: strings.startBtn,
                          icon: Icons.play_arrow_rounded,
                          bgColor: AppColors.activeGreen,
                          fgColor: Colors.white,
                          onTap: () => onMotorToggle(true),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: _ControlActionBtn(
                          label: strings.stopBtn,
                          icon: Icons.stop_rounded,
                          bgColor: AppColors.warningRed,
                          fgColor: Colors.white,
                          onTap: () => onMotorToggle(false),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: _ControlActionBtn(
                          label: state.language == AppLanguage.english
                              ? 'Timer'
                              : 'टाइमर',
                          icon: Icons.schedule_rounded,
                          bgColor: AppColors.infoBlue,
                          fgColor: Colors.white,
                          onTap: () => onNavigateTab(2),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: _ControlActionBtn(
                          label: strings.resetFaultBtn,
                          icon: Icons.refresh_rounded,
                          bgColor: AppColors.surfaceContainer,
                          fgColor: AppColors.headingSlate,
                          borderColor: AppColors.borderLight,
                          onTap: onResetFault,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Auto-Start Live Status Pill
                  InkWell(
                    onTap: onAutoStartToggle,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(
                        color: state.isAutoStartEnabled
                            ? (state.isPowerAvailable
                                ? AppColors.activeGreenSoft
                                : AppColors.alertAmberLight)
                            : AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: state.isAutoStartEnabled
                              ? (state.isPowerAvailable
                                  ? const Color(0xFF86EFAC)
                                  : const Color(0xFFFCD34D))
                              : AppColors.borderLight,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            state.isAutoStartEnabled
                                ? (state.isPowerAvailable
                                    ? Icons.autorenew_rounded
                                    : Icons.hourglass_top_rounded)
                                : Icons.power_settings_new_rounded,
                            size: 16,
                            color: state.isAutoStartEnabled
                                ? (state.isPowerAvailable
                                    ? AppColors.activeGreenDark
                                    : AppColors.alertAmberDark)
                                : AppColors.slateText,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.isAutoStartEnabled
                                  ? (state.isPowerAvailable
                                      ? strings.autoStartActiveSubtitle
                                      : strings.autoStartWaitingSubtitle)
                                  : strings.autoStartTitle,
                              style: AppTextStyles.subtitle(
                                language: state.language,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: state.isAutoStartEnabled
                                    ? (state.isPowerAvailable
                                        ? AppColors.activeGreenDark
                                        : const Color(0xFF92400E))
                                    : AppColors.headingSlate,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              state.isAutoStartEnabled
                                  ? (state.isPowerAvailable
                                      ? strings.badgeActive
                                      : strings.badgeArmed)
                                  : strings.badgeOff,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: state.isAutoStartEnabled
                                    ? (state.isPowerAvailable
                                        ? AppColors.activeGreenDark
                                        : AppColors.alertAmberDark)
                                    : AppColors.slateText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // View Pump Details & Diagnostics Row
                  InkWell(
                    onTap: onOpenDetails,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.analytics_outlined,
                              size: 16,
                              color: AppColors.headingSlate,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              strings.viewPumpDetailsLabel,
                              style: AppTextStyles.chipLabel(
                                language: state.language,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: AppColors.mutedSlate,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // 4. Quick Commands Horizontal Bar (preserved)
            QuickCommandsBar(
              language: state.language,
              onMotorToggle: onMotorToggle,
              onQueryCommand: onQuickQuery,
            ),

            const SizedBox(height: 14),

            // 5. Latest Voice/Assistant Reply Bubble
            if (userTranscript.isNotEmpty || assistantReply.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderLight),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkSlate.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (userTranscript.isNotEmpty)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(
                              color: AppColors.primaryFixed,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.mic_rounded,
                              size: 13,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '"$userTranscript"',
                              style: AppTextStyles.bodyMd.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (userTranscript.isNotEmpty && assistantReply.isNotEmpty)
                      const SizedBox(height: 8),
                    if (assistantReply.isNotEmpty)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(
                              color: AppColors.activeGreenLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.smart_toy_rounded,
                              size: 13,
                              color: AppColors.activeGreenDark,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              assistantReply,
                              style: AppTextStyles.bodyMd.copyWith(
                                fontSize: 13,
                                color: AppColors.headingSlate,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // 6. QUICK MANAGEMENT 2x2 Image-Overlay Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      strings.quickManagementTitle,
                      style: AppTextStyles.subtitle(
                        language: state.language,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.mutedSlate,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    strings.oneTapControlsLabel,
                    style: AppTextStyles.subtitle(
                      language: state.language,
                      fontSize: 11,
                      color: AppColors.mutedSlate,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _ImageActionCard(
                  imagePath: 'assets/images/card_all_motors.jpg',
                  icon: Icons.precision_manufacturing_rounded,
                  eyebrow: strings.allMotorsEyebrow,
                  title: strings.oneLiveUnitLabel,
                  status: isRunning
                      ? strings.filterRunningLabel
                      : strings.standbyLabel,
                  statusColor: isRunning
                      ? const Color(0xFF4ADE80)
                      : Colors.white70,
                  onTap: () => onNavigateTab(1),
                ),
                _ImageActionCard(
                  imagePath: 'assets/images/card_schedules.jpg',
                  icon: Icons.calendar_month_rounded,
                  eyebrow: strings.navSchedules,
                  title: strings.activeCountLabel(activeSchedulesCount),
                  status: strings.tapToConfigureLabel,
                  statusColor: const Color(0xFF67E8F9),
                  onTap: () => onNavigateTab(2),
                ),
                _ImageActionCard(
                  imagePath: 'assets/images/card_protection.jpg',
                  icon: Icons.shield_outlined,
                  eyebrow: strings.protectionEyebrow,
                  title: faults.isEmpty
                      ? strings.allSafeLabel
                      : strings.alertCountTitle(faults.length),
                  status: strings.activeFaultsLabel(faults.length),
                  statusColor: faults.isEmpty
                      ? const Color(0xFF4ADE80)
                      : const Color(0xFFFCA5A5),
                  onTap: onOpenProtection,
                ),
                _ImageActionCard(
                  imagePath: 'assets/images/card_power.jpg',
                  icon: Icons.bar_chart_rounded,
                  eyebrow: strings.navAnalytics,
                  title: '${currentAmps.toStringAsFixed(1)} A',
                  status: strings.eventsLoggedLabel(historyEntries.length),
                  statusColor: const Color(0xFFFCD34D),
                  onTap: () => onNavigateTab(3),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // 7. Recent Activity Summary Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.borderLight),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkSlate.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.history_rounded,
                                size: 16, color: AppColors.infoBlue),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                strings.recentActivityTitle,
                                style: AppTextStyles.cardTitle(
                                  language: state.language,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.onSurface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => onNavigateTab(3),
                        child: Text(
                          strings.viewAllLabel,
                          style: AppTextStyles.chipLabel(
                            language: state.language,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.infoBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (historyEntries.isEmpty)
                    Text(
                      strings.noEventsHintText,
                      style: AppTextStyles.subtitle(
                        language: state.language,
                        fontSize: 12,
                        color: AppColors.slateText,
                      ),
                    )
                  else
                    ...historyEntries.take(4).map((e) {
                      final isTrip = e.trigger.toUpperCase().contains('TRIP') ||
                          e.trigger.toUpperCase().contains('OUTAGE');
                      final isOn = e.motorStatusAfter.toUpperCase() == 'RUNNING';
                      String timeStr = e.timestamp;
                      if (timeStr.contains('T') && timeStr.length >= 16) {
                        timeStr = timeStr.split('T')[1].substring(0, 5);
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isTrip
                                    ? AppColors.warningRed
                                    : (isOn
                                        ? AppColors.activeGreen
                                        : AppColors.infoBlue),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                e.rawMessage.isNotEmpty
                                    ? e.rawMessage
                                    : e.intent,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.headingSlate,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              timeStr,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.mutedSlate,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniPhasePill extends StatelessWidget {
  final String label;
  final bool isLive;
  final Color color;

  const _MiniPhasePill({
    required this.label,
    required this.isLive,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isLive
            ? color.withValues(alpha: 0.10)
            : AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isLive ? color.withValues(alpha: 0.4) : AppColors.borderLight,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lightbulb_rounded,
            size: 13,
            color: isLive ? color : AppColors.mutedSlate,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              color: isLive ? color : AppColors.slateText,
            ),
          ),
        ],
      ),
    );
  }
}

class _TelemetryTile extends StatelessWidget {
  final Color bgColor;
  final Color borderColor;
  final Color iconBg;
  final Color iconColor;
  final IconData icon;
  final String label;
  final String value;
  final String sub;
  final double? barProgress;

  const _TelemetryTile({
    required this.bgColor,
    required this.borderColor,
    required this.iconBg,
    required this.iconColor,
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
    this.barProgress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Icon(icon, size: 11, color: iconColor),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTextStyles.telemetryNum(fontSize: 13.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedSlate,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (barProgress != null) ...[
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: barProgress,
                minHeight: 3.5,
                backgroundColor: iconBg,
                valueColor: AlwaysStoppedAnimation<Color>(iconColor),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ControlActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color bgColor;
  final Color fgColor;
  final Color? borderColor;
  final VoidCallback onTap;

  const _ControlActionBtn({
    required this.label,
    required this.icon,
    required this.bgColor,
    required this.fgColor,
    this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8.5, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: borderColor != null ? Border.all(color: borderColor!) : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: fgColor),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: fgColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImageActionCard extends StatelessWidget {
  final String imagePath;
  final IconData icon;
  final String eyebrow;
  final String title;
  final String status;
  final Color statusColor;
  final VoidCallback onTap;

  const _ImageActionCard({
    required this.imagePath,
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.status,
    required this.statusColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              imagePath,
              fit: BoxFit.cover,
              cacheWidth: 520,
              gaplessPlayback: true,
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.darkSlate.withValues(alpha: 0.25),
                    AppColors.darkSlate.withValues(alpha: 0.55),
                    AppColors.darkSlate.withValues(alpha: 0.90),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Icon(icon, size: 16, color: Colors.white),
                      ),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        eyebrow,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.82),
                        ),
                      ),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1.15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        status,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: statusColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DonutRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _DonutRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 6;

    final trackPaint = Paint()
      ..color = AppColors.borderLight
      ..strokeWidth = 7.5
      ..style = PaintingStyle.stroke;

    final arcPaint = Paint()
      ..color = color
      ..strokeWidth = 7.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _DonutRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
