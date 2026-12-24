import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/motor_models.dart';
import '../models/motor_state.dart' show AppLanguage;

class MotorsScreen extends StatefulWidget {
  final SimulatorState simulatorState;
  final ElectricalState? electricalState;
  final bool isBackendOnline;
  final AppLanguage language;
  final VoidCallback onOpenDetails;
  final VoidCallback onOpenProtection;
  final VoidCallback onRefresh;
  final ValueChanged<bool> onMotorToggle;

  const MotorsScreen({
    super.key,
    required this.simulatorState,
    required this.electricalState,
    required this.isBackendOnline,
    required this.language,
    required this.onOpenDetails,
    required this.onOpenProtection,
    required this.onRefresh,
    required this.onMotorToggle,
  });

  @override
  State<MotorsScreen> createState() => _MotorsScreenState();
}

class _MotorsScreenState extends State<MotorsScreen> {
  String _search = '';
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(widget.language);
    final isRunning = widget.simulatorState.isMotorRunning;
    final isPowerCut = !widget.simulatorState.isPowerAvailable;
    final elec = widget.electricalState;
    final faults = elec?.activeFaults ?? const [];
    final hasFault = isPowerCut || faults.isNotEmpty;
    final currentAmps = isRunning ? (elec?.currentAmps ?? 8.4) : 0.0;
    final avgVolt = isPowerCut
        ? 0
        : (((elec?.r.voltage ?? 230) +
                    (elec?.y.voltage ?? 228) +
                    (elec?.b.voltage ?? 232)) /
                3)
            .round();

    final matchesSearch = _search.isEmpty ||
        'main pump east field sector 4 submersible 5.0 hp'
            .contains(_search.toLowerCase());
    final matchesFilter = _filter == 'all' ||
        (_filter == 'running' && isRunning) ||
        (_filter == 'stopped' && !isRunning && !hasFault) ||
        (_filter == 'fault' && hasFault);

    return Container(
      color: AppColors.surface,
      child: RefreshIndicator(
        onRefresh: () async => widget.onRefresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 120),
          children: [
            // Title Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            strings.myMotorsTitle,
                            style: AppTextStyles.header(
                              language: widget.language,
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primaryFixed,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              strings.oneLiveDeviceBadge,
                              style: AppTextStyles.chipLabel(
                                language: widget.language,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        strings.motorsSubtitle,
                        style: AppTextStyles.subtitle(
                          language: widget.language,
                          fontSize: 12,
                          color: AppColors.slateText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: widget.onRefresh,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.borderLight),
                  ),
                  icon: const Icon(
                    Icons.refresh_rounded,
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Fleet Status Overview Card (matched to light Sycon Agro theme)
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: widget.isBackendOnline
                                    ? AppColors.activeGreen
                                    : AppColors.alertAmber,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                strings.fleetOverviewTitle,
                                style: AppTextStyles.chipLabel(
                                  language: widget.language,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.headingSlate,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 3.5),
                        decoration: BoxDecoration(
                          color: hasFault
                              ? AppColors.warningLight
                              : AppColors.activeGreenSoft,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: hasFault
                                ? AppColors.primaryFixedDim
                                : const Color(0xFFA7F3D0),
                          ),
                        ),
                        child: Text(
                          hasFault
                              ? strings.alertActiveBadge
                              : strings.onlineBadge,
                          style: AppTextStyles.chipLabel(
                            language: widget.language,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: hasFault
                                ? AppColors.warningDarkRed
                                : AppColors.activeGreenDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _FleetStatTile(
                          label: strings.filterRunningLabel,
                          value: isRunning ? '1' : '0',
                          sub: isRunning
                              ? strings.profileActiveBadge
                              : strings.standbyLabel,
                          bgColor: const Color(0xFFECFDF5),
                          borderColor: const Color(0xFFA7F3D0),
                          valueColor: AppColors.activeGreenDark,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _FleetStatTile(
                          label: strings.activeLoadStatLabel,
                          value: '${currentAmps.toStringAsFixed(1)} A',
                          sub: strings.perPhaseVolt(avgVolt),
                          bgColor: const Color(0xFFFFFBEB),
                          borderColor: const Color(0xFFFDE68A),
                          valueColor: AppColors.alertAmberDark,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _FleetStatTile(
                          label: strings.faultsStatLabel,
                          value: '${faults.length + (isPowerCut ? 1 : 0)}',
                          sub: elec?.scenarioId ?? 'V01',
                          bgColor: hasFault
                              ? const Color(0xFFFEF2F2)
                              : const Color(0xFFEFF6FF),
                          borderColor: hasFault
                              ? const Color(0xFFFECACA)
                              : const Color(0xFFBFDBFE),
                          valueColor: hasFault
                              ? AppColors.warningDarkRed
                              : AppColors.infoBlue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Compact Search Bar + Filter Button on the same line
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: TextField(
                      onChanged: (v) => setState(() => _search = v),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.onSurface,
                      ),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.mutedSlate,
                          size: 19,
                        ),
                        hintText: strings.searchMotorsHint,
                        hintStyle: AppTextStyles.subtitle(
                          language: widget.language,
                          fontSize: 12.5,
                          color: AppColors.mutedSlate,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  initialValue: _filter,
                  onSelected: (val) => setState(() => _filter = val),
                  tooltip: strings.filterLabel,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: Colors.white,
                  elevation: 6,
                  offset: const Offset(0, 48),
                  itemBuilder: (context) => [
                    _buildFilterMenuItem(
                      value: 'all',
                      label: '${strings.filterAllLabel} (1)',
                      icon: Icons.apps_rounded,
                      selected: _filter == 'all',
                    ),
                    _buildFilterMenuItem(
                      value: 'running',
                      label:
                          '${strings.filterRunningLabel} (${isRunning ? 1 : 0})',
                      icon: Icons.play_circle_outline_rounded,
                      iconColor: AppColors.activeGreenDark,
                      selected: _filter == 'running',
                    ),
                    _buildFilterMenuItem(
                      value: 'stopped',
                      label:
                          '${strings.filterStoppedLabel} (${!isRunning && !hasFault ? 1 : 0})',
                      icon: Icons.pause_circle_outline_rounded,
                      iconColor: AppColors.slateText,
                      selected: _filter == 'stopped',
                    ),
                    _buildFilterMenuItem(
                      value: 'fault',
                      label: '${strings.filterFaultLabel} (${hasFault ? 1 : 0})',
                      icon: Icons.error_outline_rounded,
                      iconColor: AppColors.warningDarkRed,
                      selected: _filter == 'fault',
                    ),
                  ],
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: _filter == 'all'
                          ? Colors.white
                          : AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _filter == 'all'
                            ? AppColors.borderLight
                            : AppColors.primary,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 18,
                          color: _filter == 'all'
                              ? AppColors.onSurface
                              : Colors.white,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _filter == 'all'
                              ? strings.filterLabel
                              : (_filter == 'running'
                                  ? strings.filterRunningLabel
                                  : (_filter == 'stopped'
                                      ? strings.filterStoppedLabel
                                      : strings.filterFaultLabel)),
                          style: AppTextStyles.chipLabel(
                            language: widget.language,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: _filter == 'all'
                                ? AppColors.onSurface
                                : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Live Backend Motor Card
            if (matchesSearch && matchesFilter)
              InkWell(
                onTap: widget.onOpenDetails,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: hasFault
                          ? AppColors.warningRed.withValues(alpha: 0.6)
                          : (isRunning
                              ? AppColors.activeGreen.withValues(alpha: 0.7)
                              : AppColors.borderLight),
                      width: isRunning || hasFault ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isRunning
                                ? AppColors.activeGreen
                                : AppColors.darkSlate)
                            .withValues(alpha: isRunning ? 0.12 : 0.05),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 9, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: hasFault
                                        ? AppColors.warningLight
                                        : (isRunning
                                            ? AppColors.activeGreenSoft
                                            : AppColors.surfaceContainer),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    hasFault
                                        ? strings.faultCutBadge
                                        : (isRunning
                                            ? strings.filterRunningLabel
                                            : strings.filterStoppedLabel),
                                    style: AppTextStyles.chipLabel(
                                      language: widget.language,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: hasFault
                                          ? AppColors.warningDarkRed
                                          : (isRunning
                                              ? AppColors.activeGreenDark
                                              : AppColors.slateText),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceContainer,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '5.0 HP · 3-${strings.phaseWord}',
                                    style: AppTextStyles.subtitle(
                                      language: widget.language,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.slateText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            widget.isBackendOnline
                                ? strings.liveApiLabel
                                : strings.localSimLabel,
                            style: AppTextStyles.chipLabel(
                              language: widget.language,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: widget.isBackendOnline
                                  ? AppColors.activeGreenDark
                                  : AppColors.alertAmberDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            width: 72,
                            height: 64,
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: Image.asset(
                              isRunning
                                  ? 'assets/images/pump_green_transparent.png'
                                  : 'assets/images/pump_blue_transparent.png',
                              fit: BoxFit.contain,
                              cacheWidth: 260,
                              gaplessPlayback: true,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Main Pump',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  strings.eastFieldBorewellLine,
                                  style: AppTextStyles.subtitle(
                                    language: widget.language,
                                    fontSize: 11.5,
                                    color: AppColors.slateText,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${currentAmps.toStringAsFixed(1)} A  •  $avgVolt V  •  ${elec?.phasesAvailable ?? 3}/3 Ph',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.headingSlate,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => widget.onMotorToggle(!isRunning),
                              icon: Icon(
                                isRunning
                                    ? Icons.stop_rounded
                                    : Icons.play_arrow_rounded,
                                size: 18,
                              ),
                              label: Text(
                                isRunning ? strings.stopBtn : strings.startBtn,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isRunning
                                    ? AppColors.warningRed
                                    : AppColors.activeGreen,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: widget.onOpenDetails,
                              icon: const Icon(Icons.analytics_outlined,
                                  size: 16),
                              label: Text(strings.diagnosticsBtnLabel),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.onSurface,
                                side: const BorderSide(
                                    color: AppColors.borderLight),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Center(
                  child: Text(
                    strings.noMotorsMatchFilter,
                    style: AppTextStyles.subtitle(
                      language: widget.language,
                      color: AppColors.slateText,
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 12),

            // Protection Hub shortcut card
            InkWell(
              onTap: widget.onOpenProtection,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.activeGreenSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.shield_outlined,
                        color: AppColors.activeGreenDark,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.motorProtectionHubTitle,
                            style: AppTextStyles.cardTitle(
                              language: widget.language,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.onSurface,
                            ),
                          ),
                          Text(
                            strings.motorProtectionHubSub,
                            style: AppTextStyles.subtitle(
                              language: widget.language,
                              fontSize: 11.5,
                              color: AppColors.slateText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.mutedSlate,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  PopupMenuItem<String> _buildFilterMenuItem({
    required String value,
    required String label,
    required IconData icon,
    Color? iconColor,
    required bool selected,
  }) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: selected
                ? AppColors.primary
                : (iconColor ?? AppColors.slateText),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? AppColors.primary : AppColors.onSurface,
              ),
            ),
          ),
          if (selected)
            const Icon(Icons.check_rounded, size: 17, color: AppColors.primary),
        ],
      ),
    );
  }
}

class _FleetStatTile extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color bgColor;
  final Color borderColor;
  final Color valueColor;

  const _FleetStatTile({
    required this.label,
    required this.value,
    required this.sub,
    required this.bgColor,
    required this.borderColor,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: AppColors.slateText,
              letterSpacing: 0.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: AppTextStyles.telemetryNum(
              fontSize: 17,
              color: valueColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: valueColor.withValues(alpha: 0.85),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
