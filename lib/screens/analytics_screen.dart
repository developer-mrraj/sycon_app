import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/analytics_model.dart';
import '../models/motor_models.dart';
import '../models/motor_state.dart' show AppLanguage;
import '../widgets/app_screen_background.dart';

class AnalyticsScreen extends StatefulWidget {
  final SimulatorState simulatorState;
  final ElectricalState? electricalState;
  final List<HistoryEntry> historyEntries;
  final AnalyticsData? analyticsData;
  final bool isBackendOnline;
  final AppLanguage language;
  final ValueChanged<String>? onRangeChanged;
  final VoidCallback onClearHistory;
  final VoidCallback onRefresh;

  const AnalyticsScreen({
    super.key,
    required this.simulatorState,
    required this.electricalState,
    required this.historyEntries,
    this.analyticsData,
    this.isBackendOnline = false,
    required this.language,
    this.onRangeChanged,
    required this.onClearHistory,
    required this.onRefresh,
  });

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  static const Color _darkBlue = Color(0xFF0D2B52);
  static const Color _darkBlueDeep = Color(0xFF081D38);
  static const Color _saffron = Color(0xFFFF6B00);

  String _range = 'today';

  void _selectRange(String newRange) {
    if (_range == newRange) return;
    setState(() => _range = newRange);
    widget.onRangeChanged?.call(newRange);
  }

  List<HistoryEntry> get _filteredHistory {
    final apiData = widget.analyticsData;
    if (apiData != null && apiData.range == _range) {
      return apiData.recentEvents;
    }
    if (_range == '30d') return widget.historyEntries;
    final now = DateTime.now();
    return widget.historyEntries.where((entry) {
      try {
        final dt = DateTime.parse(entry.timestamp);
        final diff = now.difference(dt).inDays;
        if (_range == 'today') return diff == 0;
        return diff <= 7;
      } catch (_) {
        return true;
      }
    }).toList();
  }

  List<AnalyticsDayPoint> _weeklySeries() {
    final apiData = widget.analyticsData;
    if (apiData != null && apiData.weeklySeries.length == 7) {
      return apiData.weeklySeries;
    }
    final now = DateTime.now();
    final counts = List<int>.filled(7, 0);
    for (final e in widget.historyEntries) {
      try {
        final dt = DateTime.parse(e.timestamp);
        final daysAgo =
            now.difference(DateTime(dt.year, dt.month, dt.day)).inDays;
        if (daysAgo >= 0 && daysAgo < 7) {
          counts[6 - daysAgo]++;
        }
      } catch (_) {
        counts[6]++;
      }
    }
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Today'];
    return List.generate(
      7,
      (i) => AnalyticsDayPoint(
        label: labels[i],
        date: '',
        events: counts[i],
        starts: 0,
        trips: 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(widget.language);
    final sim = widget.simulatorState;
    final elec = widget.electricalState;
    final api = (widget.analyticsData?.range == _range)
        ? widget.analyticsData
        : null;
    final filtered = _filteredHistory;
    final isPowerCut = !sim.isPowerAvailable;
    final rV = isPowerCut ? 0 : (elec?.r.voltage.round() ?? 230);
    final yV = isPowerCut ? 0 : (elec?.y.voltage.round() ?? 228);
    final bV = isPowerCut ? 0 : (elec?.b.voltage.round() ?? 232);
    final imbalance = isPowerCut
        ? 0.0
        : (api?.voltageImbalancePct ?? elec?.voltageImbalancePct ?? 0.8);
    final phasesAvail = isPowerCut
        ? 0
        : (api?.phasesAvailable ?? elec?.phasesAvailable ?? 3);

    final totalCmds = api?.totalCommands ?? filtered.length;
    final startCount = api?.totalStarts ??
        filtered
            .where((e) => e.motorStatusAfter.toUpperCase() == 'RUNNING')
            .length;
    final tripCount = api?.totalSafetyTrips ??
        filtered
            .where((e) =>
                e.trigger.toUpperCase().contains('TRIP') ||
                e.trigger.toUpperCase().contains('OUTAGE'))
            .length;
    final currentAmps = sim.isMotorRunning
        ? (api?.currentAmps ?? elec?.currentAmps ?? 8.4)
        : 0.0;
    final freqHz =
        isPowerCut ? 0.0 : (api?.frequencyHz ?? elec?.frequencyHz ?? 50.0);

    final protection = api?.protection ??
        ProtectionSummary(
          overtempOk: !(elec?.overtemperatureActive ?? false),
          overloadOk: !(elec?.overloadActive ?? false),
          voltageOk: !isPowerCut &&
              (elec?.r.status ?? 'NORMAL') == 'NORMAL' &&
              (elec?.y.status ?? 'NORMAL') == 'NORMAL' &&
              (elec?.b.status ?? 'NORMAL') == 'NORMAL',
          phaseOk: !isPowerCut && phasesAvail == 3 && imbalance <= 5.0,
        );

    final weekly = _weeklySeries();
    final maxCount = weekly
        .map((e) => e.events)
        .reduce((a, b) => a > b ? a : b)
        .clamp(1, 999);

    return AppScreenBackground(
      child: RefreshIndicator(
        onRefresh: () async => widget.onRefresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 160),
          children: [
            // Dark-Blue Gradient Hero Summary Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_darkBlue, _darkBlueDeep],
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: _darkBlue.withValues(alpha: 0.22),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.16),
                          ),
                        ),
                        child: Icon(
                          Icons.bolt_rounded,
                          color: sim.isMotorRunning
                              ? const Color(0xFF4ADE80)
                              : _saffron,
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
                                    'Borewell Pump • 5 HP',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2.5),
                                  decoration: BoxDecoration(
                                    color: sim.isMotorRunning
                                        ? const Color(0xFF15803D)
                                        : Colors.white.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    sim.isMotorRunning
                                        ? strings.analyticsRunningShort
                                        : strings.analyticsOffShort,
                                    style: AppTextStyles.chipLabel(
                                      language: widget.language,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              strings.analyticsBorewellLine,
                              style: AppTextStyles.subtitle(
                                language: widget.language,
                                fontSize: 11.5,
                                color: const Color(0xFFAEC7F7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: widget.isBackendOnline
                              ? const Color(0xFF15803D).withValues(alpha: 0.35)
                              : _saffron.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: widget.isBackendOnline
                                ? const Color(0xFF4ADE80).withValues(alpha: 0.5)
                                : _saffron.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Text(
                          widget.isBackendOnline
                              ? strings.liveBadge
                              : strings.profileLocalBadge,
                          style: AppTextStyles.chipLabel(
                            language: widget.language,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _HeroStatChip(
                        label: strings.liveCurrentLabel,
                        value: '${currentAmps.toStringAsFixed(1)} A',
                      ),
                      const SizedBox(width: 8),
                      _HeroStatChip(
                        label: 'Freq',
                        value: '${freqHz.toStringAsFixed(1)} Hz',
                      ),
                      const SizedBox(width: 8),
                      _HeroStatChip(
                        label: strings.phasesHealthyLabel,
                        value: '$phasesAvail / 3',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: sim.autoStartEnabled
                                    ? const Color(0xFF4ADE80)
                                    : const Color(0xFF94A3B8),
                              ),
                            ),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                sim.autoStartEnabled
                                    ? strings.autoModeActiveLine
                                    : strings.autoModeOffLine,
                                style: AppTextStyles.chipLabel(
                                  language: widget.language,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        strings.cycleTimerLine(sim.nextToggleInSeconds),
                        style: AppTextStyles.subtitle(
                          language: widget.language,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFAEC7F7),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Time Range Selector Pills
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                children: [
                  _RangeTab(
                    label: strings.rangeToday,
                    active: _range == 'today',
                    onTap: () => _selectRange('today'),
                  ),
                  _RangeTab(
                    label: strings.range7Days,
                    active: _range == '7d',
                    onTap: () => _selectRange('7d'),
                  ),
                  _RangeTab(
                    label: strings.range30Days,
                    active: _range == '30d',
                    onTap: () => _selectRange('30d'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 4 Compact Balanced KPI Cards
            Column(
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _KpiCard(
                          label: strings.commandsLoggedLabel,
                          value: '$totalCmds',
                          sub: strings.startsRecordedLabel(startCount),
                          icon: Icons.check_circle_outline_rounded,
                          iconBg: AppColors.activeGreenSoft,
                          iconColor: AppColors.activeGreenDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _KpiCard(
                          label: strings.safetyTripsLabel,
                          value: '$tripCount',
                          sub: isPowerCut
                              ? strings.outageActiveLabel
                              : strings.autoProtectedLabel,
                          icon: Icons.warning_amber_rounded,
                          iconBg: AppColors.warningLight,
                          iconColor: AppColors.warningDarkRed,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _KpiCard(
                          label: strings.liveCurrentLabel,
                          value: '${currentAmps.toStringAsFixed(1)} A',
                          sub: strings.freqShortLine(freqHz),
                          icon: Icons.bolt_rounded,
                          iconBg: AppColors.alertAmberLight,
                          iconColor: AppColors.alertAmberDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _KpiCard(
                          label: strings.phasesHealthyLabel,
                          value: '$phasesAvail / 3',
                          sub: strings.imbalanceLine(imbalance),
                          icon: Icons.waves_rounded,
                          iconBg: AppColors.infoBlueLight,
                          iconColor: AppColors.infoBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 3-Phase Power Health Card (R / Y / B) with Voltage Bars
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderLight),
                boxShadow: [
                  BoxShadow(
                    color: _darkBlue.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.threePhasePowerHealthTitle,
                              style: AppTextStyles.cardTitle(
                                language: widget.language,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: _darkBlue,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              strings.threePhasePowerHealthSub,
                              style: AppTextStyles.subtitle(
                                language: widget.language,
                                fontSize: 10.5,
                                color: AppColors.slateText,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: phasesAvail == 3 && imbalance <= 5
                              ? AppColors.activeGreenSoft
                              : AppColors.warningLight,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          phasesAvail == 3 && imbalance <= 5
                              ? strings.balancedBadge
                              : strings.checkBadge,
                          style: AppTextStyles.chipLabel(
                            language: widget.language,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: phasesAvail == 3 && imbalance <= 5
                                ? AppColors.activeGreenDark
                                : AppColors.warningDarkRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _PhaseHealthBox(
                          title: strings.phaseTitle('R'),
                          voltageValue: rV,
                          status: strings.phaseStatusLocalized(
                            isPowerCut
                                ? 'MISSING'
                                : (elec?.r.status ?? 'NORMAL'),
                          ),
                          bg: const Color(0xFFFEF2F2),
                          border: const Color(0xFFFECACA),
                          accent: const Color(0xFFDC2626),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _PhaseHealthBox(
                          title: strings.phaseTitle('Y'),
                          voltageValue: yV,
                          status: strings.phaseStatusLocalized(
                            isPowerCut
                                ? 'MISSING'
                                : (elec?.y.status ?? 'NORMAL'),
                          ),
                          bg: const Color(0xFFFFFBEB),
                          border: const Color(0xFFFDE68A),
                          accent: const Color(0xFFD97706),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _PhaseHealthBox(
                          title: strings.phaseTitle('B'),
                          voltageValue: bV,
                          status: strings.phaseStatusLocalized(
                            isPowerCut
                                ? 'MISSING'
                                : (elec?.b.status ?? 'NORMAL'),
                          ),
                          bg: const Color(0xFFEFF6FF),
                          border: const Color(0xFFBFDBFE),
                          accent: const Color(0xFF2563EB),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(vertical: 7, horizontal: 8),
                    decoration: BoxDecoration(
                      color: imbalance > 5 || isPowerCut
                          ? AppColors.warningLight
                          : AppColors.activeGreenSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      isPowerCut
                          ? strings.powerCutBannerAnalytics
                          : strings.nemaUnbalanceBanner(imbalance),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.subtitle(
                        language: widget.language,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isPowerCut || imbalance > 5
                            ? AppColors.warningDarkRed
                            : AppColors.activeGreenDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 7-Day Activity Bar Chart (Gradient Bars + Guide Lines)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderLight),
                boxShadow: [
                  BoxShadow(
                    color: _darkBlue.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.weeklyActivityTitle,
                              style: AppTextStyles.cardTitle(
                                language: widget.language,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: _darkBlue,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              strings.weeklyActivitySub,
                              style: AppTextStyles.subtitle(
                                language: widget.language,
                                fontSize: 10.5,
                                color: AppColors.slateText,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8EFF8),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          strings.totalCountBadge(totalCmds),
                          style: AppTextStyles.chipLabel(
                            language: widget.language,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: _darkBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 136,
                    child: Stack(
                      children: [
                        // Subtle horizontal guide lines
                        Positioned.fill(
                          bottom: 22,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(
                              3,
                              (_) => Divider(
                                height: 1,
                                color: AppColors.borderLight
                                    .withValues(alpha: 0.65),
                              ),
                            ),
                          ),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: List.generate(7, (i) {
                            final point = weekly[i];
                            final isToday = i == 6;
                            final hFactor = point.events == 0
                                ? 0.08
                                : (point.events / maxCount).clamp(0.16, 1.0);
                            return Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    '${point.events}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: isToday
                                          ? _saffron
                                          : AppColors.slateText,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    width: 20,
                                    height: 76 * hFactor,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: isToday
                                            ? [
                                                _saffron,
                                                const Color(0xFFFF9248)
                                              ]
                                            : [
                                                _darkBlue,
                                                const Color(0xFF3B82F6),
                                              ],
                                      ),
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    strings.localizeWeekday(point.label),
                                    style: AppTextStyles.subtitle(
                                      language: widget.language,
                                      fontSize: 9.5,
                                      fontWeight: isToday
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: isToday
                                          ? _darkBlue
                                          : AppColors.slateText,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Auto Protection Guards Summary Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          strings.autoProtectionGuardsTitle,
                          style: AppTextStyles.cardTitle(
                            language: widget.language,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: _darkBlue,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        protection.allSafe
                            ? strings.allSafeLabel
                            : strings.attentionLabel,
                        style: AppTextStyles.chipLabel(
                          language: widget.language,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: protection.allSafe
                              ? AppColors.activeGreenDark
                              : AppColors.warningDarkRed,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _GuardStatusRow(
                    label: strings.overtempGuardLabel,
                    ok: protection.overtempOk,
                    okText: strings.okBadge,
                    alertText: strings.alertBadge,
                  ),
                  _GuardStatusRow(
                    label: strings.overloadGuardLabel,
                    ok: protection.overloadOk,
                    okText: strings.okBadge,
                    alertText: strings.alertBadge,
                  ),
                  _GuardStatusRow(
                    label: strings.voltageGuardLabel,
                    ok: protection.voltageOk,
                    okText: strings.okBadge,
                    alertText: strings.alertBadge,
                  ),
                  _GuardStatusRow(
                    label: strings.phaseFailureGuardLabel,
                    ok: protection.phaseOk,
                    okText: strings.okBadge,
                    alertText: strings.alertBadge,
                    showDivider: false,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Full Audit & Command History Timeline
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.auditHistoryTitle,
                        style: AppTextStyles.header(
                          language: widget.language,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: _darkBlue,
                        ),
                      ),
                      Text(
                        strings.auditHistorySubtitle,
                        style: AppTextStyles.subtitle(
                          language: widget.language,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.historyEntries.isNotEmpty)
                  IconButton(
                    tooltip: strings.clearAll,
                    onPressed: widget.onClearHistory,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.borderLight),
                    ),
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 19,
                      color: AppColors.slateText,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.history_toggle_off_rounded,
                              size: 38,
                              color: AppColors.outlineVariant,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              strings.noEventsRecorded,
                              style: const TextStyle(
                                color: AppColors.slateText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const Divider(
                        height: 1,
                        color: AppColors.borderLight,
                      ),
                      itemBuilder: (_, idx) =>
                          _HistoryItemTile(item: filtered[idx]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroStatChip extends StatelessWidget {
  final String label;
  final String value;

  const _HeroStatChip({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFFAEC7F7),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RangeTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _RangeTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? _AnalyticsScreenState._darkBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                color: active ? Colors.white : AppColors.slateText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: _AnalyticsScreenState._darkBlue.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: iconColor),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTextStyles.telemetryNum(fontSize: 20),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedSlate,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _PhaseHealthBox extends StatelessWidget {
  final String title;
  final int voltageValue;
  final String status;
  final Color bg;
  final Color border;
  final Color accent;

  const _PhaseHealthBox({
    required this.title,
    required this.voltageValue,
    required this.status,
    required this.bg,
    required this.border,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (voltageValue / 250.0).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: accent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$voltageValue V',
            style: AppTextStyles.telemetryNum(fontSize: 16),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 4,
              backgroundColor: border.withValues(alpha: 0.5),
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            status,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _GuardStatusRow extends StatelessWidget {
  final String label;
  final bool ok;
  final String okText;
  final String alertText;
  final bool showDivider;

  const _GuardStatusRow({
    required this.label,
    required this.ok,
    required this.okText,
    required this.alertText,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.headingSlate,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                decoration: BoxDecoration(
                  color: ok
                      ? AppColors.activeGreenSoft
                      : AppColors.warningLight,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  ok ? okText : alertText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: ok
                        ? AppColors.activeGreenDark
                        : AppColors.warningDarkRed,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1, color: AppColors.borderLight),
      ],
    );
  }
}

class _HistoryItemTile extends StatelessWidget {
  final HistoryEntry item;

  const _HistoryItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final isTrip = item.trigger.toUpperCase().contains('TRIP') ||
        item.trigger.toUpperCase().contains('OUTAGE');
    final isOn = item.motorStatusAfter.toUpperCase() == 'RUNNING';

    final color = isTrip
        ? AppColors.warningDarkRed
        : (isOn ? AppColors.activeGreenDark : AppColors.slateText);
    final bg = isTrip
        ? AppColors.warningLight
        : (isOn ? AppColors.activeGreenSoft : AppColors.surfaceContainer);
    final icon = isTrip
        ? Icons.warning_amber_rounded
        : (isOn ? Icons.play_arrow_rounded : Icons.stop_rounded);

    String timeStr = item.timestamp;
    try {
      final dt = DateTime.parse(item.timestamp);
      timeStr =
          '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {}

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.rawMessage.isNotEmpty ? item.rawMessage : item.intent,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.assistantReply.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.assistantReply,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.slateText,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        item.trigger,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                    ),
                    if (item.motorStatusBefore.isNotEmpty &&
                        item.motorStatusAfter.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          '${item.motorStatusBefore} → ${item.motorStatusAfter}',
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slateText,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            timeStr,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedSlate,
            ),
          ),
        ],
      ),
    );
  }
}
