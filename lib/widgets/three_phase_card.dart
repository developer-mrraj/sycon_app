import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/motor_models.dart';
import '../models/motor_state.dart' show AppLanguage;

class ThreePhaseCard extends StatelessWidget {
  final ElectricalState? electricalState;
  final bool isPowerAvailable;
  final AppLanguage language;
  final VoidCallback? onTap;

  const ThreePhaseCard({
    super.key,
    required this.electricalState,
    this.isPowerAvailable = true,
    required this.language,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(language);
    final state = electricalState;

    final bool isPowerOff = !isPowerAvailable ||
        (state != null &&
            !state.r.available &&
            !state.y.available &&
            !state.b.available);

    final rVolt = isPowerOff ? 0 : (state?.r.voltage ?? 230);
    final yVolt = isPowerOff ? 0 : (state?.y.voltage ?? 228);
    final bVolt = isPowerOff ? 0 : (state?.b.voltage ?? 232);

    final rAvail = isPowerOff ? false : (state?.r.available ?? true);
    final yAvail = isPowerOff ? false : (state?.y.available ?? true);
    final bAvail = isPowerOff ? false : (state?.b.available ?? true);

    final rStatus = isPowerOff ? 'MISSING' : (state?.r.status ?? 'NORMAL');
    final yStatus = isPowerOff ? 'MISSING' : (state?.y.status ?? 'NORMAL');
    final bStatus = isPowerOff ? 'MISSING' : (state?.b.status ?? 'NORMAL');

    final imbalance = isPowerOff ? 0.0 : (state?.voltageImbalancePct ?? 0.8);
    final phasesAvail = isPowerOff ? 0 : (state?.phasesAvailable ?? 3);
    final scenarioName = isPowerOff
        ? (language == AppLanguage.marathi
            ? 'वीज खंडित (Power Cut / 0 V)'
            : (language == AppLanguage.hindi
                ? 'बिजली बंद (Power Cut / 0 V)'
                : 'Power Outage (0 V)'))
        : (state?.scenarioName ??
            (state?.scenarioId != null
                ? 'Scenario ${state!.scenarioId}'
                : 'Normal 3-Phase'));

    final bool isImbalanced = !isPowerOff && imbalance > 5.0;
    final bool hasPhaseLoss = phasesAvail < 3;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: hasPhaseLoss || isImbalanced
                ? AppColors.warningRed.withValues(alpha: 0.4)
                : AppColors.borderLight,
            width: hasPhaseLoss || isImbalanced ? 1.4 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.onSurface.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Row: Title & Simulation Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.electric_bolt_rounded,
                          color: Color(0xFF2563EB),
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.phaseSupplyTitle,
                              style: AppTextStyles.cardTitle(
                                language: language,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.headingSlate,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              scenarioName,
                              style: AppTextStyles.subtitle(
                                language: language,
                                fontSize: 11,
                                color: AppColors.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: Text(
                    strings.simulationBadge,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF475569),
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // 3-Phase Voltage Tiles (R - Y - B)
            Row(
              children: [
                Expanded(
                  child: _buildPhaseTile(
                    label: 'R Phase',
                    colorAccent: const Color(0xFFDC2626), // Red
                    voltage: rVolt,
                    isAvailable: rAvail,
                    status: rStatus,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildPhaseTile(
                    label: 'Y Phase',
                    colorAccent: const Color(0xFFEAB308), // Yellow
                    voltage: yVolt,
                    isAvailable: yAvail,
                    status: yStatus,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildPhaseTile(
                    label: 'B Phase',
                    colorAccent: const Color(0xFF2563EB), // Blue
                    voltage: bVolt,
                    isAvailable: bAvail,
                    status: bStatus,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Footer: Imbalance % and Status pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isImbalanced
                              ? Icons.warning_amber_rounded
                              : Icons.check_circle_rounded,
                          size: 15,
                          color: isImbalanced
                              ? const Color(0xFFDC2626)
                              : const Color(0xFF16A34A),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            '${strings.voltageImbalanceLabel}: ${imbalance.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w600,
                              color: isImbalanced
                                  ? const Color(0xFFDC2626)
                                  : AppColors.onSurface,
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
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: hasPhaseLoss
                          ? const Color(0xFFFEE2E2)
                          : const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      hasPhaseLoss ? '$phasesAvail / 3 Phases' : '3 / 3 Healthy',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: hasPhaseLoss
                            ? const Color(0xFFDC2626)
                            : const Color(0xFF15803D),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhaseTile({
    required String label,
    required Color colorAccent,
    required num voltage,
    required bool isAvailable,
    required String status,
  }) {
    final bool isMissing = !isAvailable || voltage == 0 || status == 'MISSING';
    final bool isUnder = status == 'UNDERVOLTAGE';
    final bool isOver = status == 'OVERVOLTAGE';

    Color bg;
    Color border;
    Color voltColor;

    if (isMissing) {
      bg = const Color(0xFFFEF2F2);
      border = const Color(0xFFFCA5A5);
      voltColor = const Color(0xFFDC2626);
    } else if (isUnder || isOver) {
      bg = const Color(0xFFFFFBEB);
      border = const Color(0xFFFDE68A);
      voltColor = const Color(0xFFD97706);
    } else {
      bg = AppColors.surfaceContainerLowest;
      border = AppColors.borderLight;
      voltColor = AppColors.onSurface;
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorAccent,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isMissing ? '0 V' : '${voltage.toInt()} V',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: voltColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isMissing
                ? 'Missing'
                : (isUnder ? 'Low' : (isOver ? 'High' : 'Normal')),
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: isMissing
                  ? const Color(0xFFDC2626)
                  : (isUnder || isOver
                      ? const Color(0xFFD97706)
                      : const Color(0xFF16A34A)),
            ),
          ),
        ],
      ),
    );
  }
}
