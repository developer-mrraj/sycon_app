import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../providers/motor_provider.dart';

class ProtectionHubScreen extends StatelessWidget {
  final VoidCallback? onOpenScenarios;

  const ProtectionHubScreen({super.key, this.onOpenScenarios});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<MotorProvider>();
    final sim = prov.simulatorState;
    final elec = prov.electricalState;

    final phasesAvail = sim.isPowerAvailable ? (elec?.phasesAvailable ?? 3) : 0;
    final imbalance =
        sim.isPowerAvailable ? (elec?.voltageImbalancePct ?? 0.0) : 0.0;
    final overloadActive = elec?.overloadActive ?? false;
    final overtempActive = elec?.overtemperatureActive ?? false;
    final isVoltageIssue = !sim.isPowerAvailable ||
        (elec != null &&
            (elec.r.status == 'LOW' ||
                elec.r.status == 'HIGH' ||
                elec.y.status == 'LOW' ||
                elec.y.status == 'HIGH' ||
                elec.b.status == 'LOW' ||
                elec.b.status == 'HIGH'));

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          // Dark-Blue Gradient Protection Hub Header
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0D2B52), Color(0xFF081D38)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 16, 20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: Colors.white, size: 19),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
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
                                  color: sim.isPowerAvailable
                                      ? const Color(0xFF4ADE80)
                                      : const Color(0xFFFCA5A5),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                elec?.scenarioId ?? 'V01',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      'Motor Protection',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Live safety guards & electrical thresholds from Go backend',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(14),
              children: [
                // Motor Summary Card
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
                        width: 48,
                        height: 48,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryFixed,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Image.asset(
                          'assets/images/pump_blue_transparent.png',
                          fit: BoxFit.contain,
                          cacheWidth: 180,
                          gaplessPlayback: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Main Pump (5.0 HP)',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: AppColors.onSurface,
                              ),
                            ),
                            Text(
                              elec?.scenarioName ?? 'Normal 3-Phase Supply',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.slateText,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.activeGreenSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          prov.isBackendOnline ? 'Online' : 'Local Sim',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.activeGreenDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Live Protection Guard Cards
                _ProtectionRow(
                  icon: Icons.water_drop_rounded,
                  iconBg: const Color(0xFFE0F2FE),
                  iconColor: const Color(0xFF0284C7),
                  title: 'Dry-Run / Thermal Guard',
                  badge:
                      '${(elec?.temperatureCelsius ?? 38).toStringAsFixed(0)}°C',
                  subtitle: overtempActive
                      ? 'Overtemperature fault active'
                      : 'Temperature within safe limit (< 75°C)',
                  statusText: overtempActive ? 'TRIP' : 'OK',
                  isAlert: overtempActive,
                ),
                const SizedBox(height: 10),
                _ProtectionRow(
                  icon: Icons.speed_rounded,
                  iconBg: const Color(0xFFFEF3C7),
                  iconColor: AppColors.alertAmberDark,
                  title: 'Overload Protection',
                  badge:
                      '${(elec?.currentAmps ?? 0).toStringAsFixed(1)} A',
                  subtitle: overloadActive
                      ? 'High current overload detected'
                      : 'Current operating within safe envelope',
                  statusText: overloadActive ? 'TRIP' : 'OK',
                  isAlert: overloadActive,
                ),
                const SizedBox(height: 10),
                _ProtectionRow(
                  icon: Icons.bolt_rounded,
                  iconBg: const Color(0xFFF3E8FF),
                  iconColor: const Color(0xFF9333EA),
                  title: 'Voltage Protection (3-Phase)',
                  badge: '180–250V/ph',
                  subtitle: isVoltageIssue
                      ? (sim.isPowerAvailable
                          ? 'Voltage threshold warning active'
                          : 'Power outage (0V on all phases)')
                      : 'All phases within nominal voltage limits',
                  statusText: isVoltageIssue ? 'ALERT' : 'OK',
                  isAlert: isVoltageIssue,
                ),
                const SizedBox(height: 10),
                _ProtectionRow(
                  icon: Icons.waves_rounded,
                  iconBg: AppColors.primaryFixed,
                  iconColor: AppColors.primary,
                  title: 'Phase Protection (SPP)',
                  badge: '$phasesAvail/3 Phases',
                  subtitle:
                      'NEMA imbalance: ${imbalance.toStringAsFixed(1)}% (limit ≤ 5%)',
                  statusText: (phasesAvail < 3 || imbalance > 5.0) ? 'FAULT' : 'OK',
                  isAlert: phasesAvail < 3 || imbalance > 5.0,
                ),
                const SizedBox(height: 10),
                _ProtectionRow(
                  icon: Icons.autorenew_rounded,
                  iconBg: AppColors.infoBlueLight,
                  iconColor: AppColors.infoBlue,
                  title: 'Auto-Start & Safety Interlock',
                  badge: sim.autoStartEnabled ? 'Armed' : 'Off',
                  subtitle: sim.autoStartEnabled
                      ? 'Auto-starts when safe 3-phase power returns'
                      : 'Manual start only; auto-stops on power cut',
                  statusText: sim.autoStartEnabled ? 'ON' : 'OFF',
                  isAlert: false,
                  onTap: () => prov.toggleAutoStart(),
                ),

                const SizedBox(height: 16),

                // Light-theme CTA linking to Scenario Testing Sandbox in Profile/Settings
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    onOpenScenarios?.call();
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.activeGreen.withValues(alpha: 0.35),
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
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.activeGreenSoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFA7F3D0)),
                          ),
                          child: const Icon(
                            Icons.science_outlined,
                            color: AppColors.activeGreenDark,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Test Fault Scenarios (V01–V15)',
                                style: TextStyle(
                                  color: AppColors.onSurface,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Open Profile & Simulator Sandbox to inject faults',
                                style: TextStyle(
                                  color: AppColors.slateText,
                                  fontSize: 11,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProtectionRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String badge;
  final String subtitle;
  final String statusText;
  final bool isAlert;
  final VoidCallback? onTap;

  const _ProtectionRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.badge,
    required this.subtitle,
    required this.statusText,
    required this.isAlert,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isAlert
                ? AppColors.warningRed.withValues(alpha: 0.45)
                : AppColors.borderLight,
            width: isAlert ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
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
                          color: iconBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badge,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: iconColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.slateText,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isAlert
                    ? AppColors.warningLight
                    : AppColors.activeGreenSoft,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isAlert
                      ? AppColors.primaryFixedDim
                      : const Color(0xFFA7F3D0),
                ),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  color: isAlert
                      ? AppColors.warningDarkRed
                      : AppColors.activeGreenDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
