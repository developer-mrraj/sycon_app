import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../providers/motor_provider.dart';
import '../widgets/three_phase_card.dart';

class MotorDetailsScreen extends StatefulWidget {
  final VoidCallback? onOpenSchedule;

  const MotorDetailsScreen({super.key, this.onOpenSchedule});

  @override
  State<MotorDetailsScreen> createState() => _MotorDetailsScreenState();
}

class _MotorDetailsScreenState extends State<MotorDetailsScreen> {
  String? _activeDiagType;
  bool _runningDiag = false;
  String? _diagOutput;

  Future<void> _runCheck(MotorProvider prov, String type) async {
    setState(() {
      _activeDiagType = type;
      _runningDiag = true;
      _diagOutput = null;
    });

    final res = await prov.runDiagnosticEndpoint(type);
    if (!mounted) return;
    setState(() {
      _runningDiag = false;
      if (res == null) {
        _diagOutput = 'Backend offline or unreachable. Showing local telemetry.';
      } else {
        _diagOutput = const JsonEncoder.withIndent('  ').convert(res);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<MotorProvider>();
    final sim = prov.simulatorState;
    final elec = prov.electricalState;
    final isRunning = sim.isMotorRunning;
    final isPowerCut = !sim.isPowerAvailable;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pump Details',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
            Text(
              'SYCON AGRO CONTROLS',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(14),
        children: [
          // Identity + Mode Switcher
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Main Pump',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: AppColors.onSurface,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'East Field Farm • Borewell Sector 4',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.slateText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isPowerCut
                            ? AppColors.warningLight
                            : (isRunning
                                ? AppColors.activeGreenSoft
                                : AppColors.surfaceContainer),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        isPowerCut
                            ? 'POWER CUT'
                            : (isRunning ? 'Running' : 'Stopped'),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: isPowerCut
                              ? AppColors.warningDarkRed
                              : (isRunning
                                  ? AppColors.activeGreenDark
                                  : AppColors.slateText),
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24, color: AppColors.borderLight),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Operation Mode',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateText,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ModeChip(
                            label: 'Auto',
                            active: sim.autoStartEnabled,
                            onTap: () => prov.toggleAutoStart(enable: true),
                          ),
                          _ModeChip(
                            label: 'Timer',
                            active: false,
                            onTap: () {
                              Navigator.pop(context);
                              widget.onOpenSchedule?.call();
                            },
                          ),
                          _ModeChip(
                            label: 'Manual',
                            active: !sim.autoStartEnabled,
                            onTap: () => prov.toggleAutoStart(enable: false),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Hero Image Stage
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _HudBadge(
                      icon: Icons.bolt_rounded,
                      iconColor: AppColors.activeGreenDark,
                      text: isPowerCut ? '0V Outage' : '3-Phase Supply',
                    ),
                    _HudBadge(
                      icon: Icons.thermostat_rounded,
                      iconColor: AppColors.alertAmberDark,
                      text:
                          '${(elec?.temperatureCelsius ?? 38).toStringAsFixed(1)}°C',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 150,
                  child: Image.asset(
                    'assets/images/hero_pump_water_splash.png',
                    fit: BoxFit.contain,
                    cacheWidth: 560,
                    gaplessPlayback: true,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Direct Contactor Power Switch
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Direct Motor Power Switch',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Executes via /api/v1/assistant/chat with safety interlocks',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.slateText,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    final cmd = isRunning ? 'मोटर बंद करा' : 'मोटर चालू करा';
                    prov.sendCommand(cmd);
                  },
                  icon: Icon(
                    isRunning ? Icons.stop_rounded : Icons.play_arrow_rounded,
                    size: 22,
                  ),
                  label: Text(
                    isRunning ? 'STOP MOTOR' : 'START MOTOR',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isRunning
                        ? AppColors.warningDarkRed
                        : AppColors.activeGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Live 3-Phase Card (reuses existing ThreePhaseCard widget!)
          ThreePhaseCard(
            electricalState: elec,
            isPowerAvailable: sim.isPowerAvailable,
            language: prov.currentLanguage,
          ),

          const SizedBox(height: 12),

          // Live Backend Diagnostic Endpoints Runner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Live Electrical Diagnostics',
                  style: AppTextStyles.titleMd,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Run real backend checks from /api/v1/diagnostics/*',
                  style: TextStyle(fontSize: 11.5, color: AppColors.slateText),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _DiagButton(
                      label: 'Check Phases',
                      active: _activeDiagType == 'phases',
                      onTap: () => _runCheck(prov, 'phases'),
                    ),
                    _DiagButton(
                      label: 'Check Voltage',
                      active: _activeDiagType == 'voltage',
                      onTap: () => _runCheck(prov, 'voltage'),
                    ),
                    _DiagButton(
                      label: 'Check Imbalance',
                      active: _activeDiagType == 'imbalance',
                      onTap: () => _runCheck(prov, 'imbalance'),
                    ),
                    _DiagButton(
                      label: 'Diagnose Motor',
                      active: _activeDiagType == 'diagnose',
                      onTap: () => _runCheck(prov, 'diagnose'),
                    ),
                  ],
                ),
                if (_runningDiag) ...[
                  const SizedBox(height: 12),
                  const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ] else if (_diagOutput != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.darkSlate,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: SelectableText(
                      _diagOutput!,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: Color(0xFFE2E8F0),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            color: active ? AppColors.activeGreenDark : AppColors.slateText,
          ),
        ),
      ),
    );
  }
}

class _HudBadge extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String text;

  const _HudBadge({
    required this.icon,
    required this.iconColor,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: iconColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.headingSlate,
            ),
          ),
        ],
      ),
    );
  }
}

class _DiagButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _DiagButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.borderLight,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : AppColors.onSurface,
          ),
        ),
      ),
    );
  }
}
