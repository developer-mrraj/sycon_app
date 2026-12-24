import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/motor_provider.dart';
import '../widgets/motor_video_stage.dart';
import 'protection_hub_screen.dart';
import 'schedule_screen.dart';

class MotorDetailsScreen extends StatefulWidget {
  final VoidCallback? onOpenSchedule;

  const MotorDetailsScreen({super.key, this.onOpenSchedule});

  @override
  State<MotorDetailsScreen> createState() => _MotorDetailsScreenState();
}

class _MotorDetailsScreenState extends State<MotorDetailsScreen>
    with TickerProviderStateMixin {
  // Reference palette from DK Kisan King code.html
  static const Color _darkBlue = Color(0xFF0D2B52);
  static const Color _darkSurfaceContainer = Color(0xFF1E293B);
  static const Color _darkSecondary = Color(0xFFAEC7F7);
  static const Color _lightBackground = Color(0xFFF8FAFC);
  static const Color _lightSurface = Color(0xFFFFFFFF);
  static const Color _lightSecondaryContainer = Color(0xFFE8EFF8);
  static const Color _lightOutline = Color(0xFF94A3B8);
  static const Color _lightOutlineVariant = Color(0xFFE2E8F0);
  static const Color _lightOnSurface = Color(0xFF0F172A);
  static const Color _lightOnSurfaceVariant = Color(0xFF475569);
  static const Color _saffron = Color(0xFFFF6B00);
  static const Color _success = Color(0xFF15803D);
  static const Color _successSoft = Color(0xFFDCFCE7);
  static const Color _error = Color(0xFFBA1A1A);
  static const Color _errorSoft = Color(0xFFFEF2F2);
  static const Color _warning = Color(0xFFB45309);
  static const Color _autoYellow = Color(0xFFEAB308);
  static const Color _autoYellowSoft = Color(0xFFFEFCE8);

  late MotorVisualPhase _visualPhase;
  bool? _lastKnownProviderRunning;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;
  late final AnimationController _autoSpinController;

  @override
  void initState() {
    super.initState();
    final isRunning = context.read<MotorProvider>().simulatorState.isMotorRunning;
    _visualPhase =
        isRunning ? MotorVisualPhase.running : MotorVisualPhase.off;
    _lastKnownProviderRunning = isRunning;

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _pulseScale = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _autoSpinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    if (context.read<MotorProvider>().simulatorState.autoStartEnabled) {
      _autoSpinController.repeat();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _autoSpinController.dispose();
    super.dispose();
  }

  void _syncWithProvider(bool providerRunning, bool autoEnabled) {
    if (_lastKnownProviderRunning != providerRunning) {
      _lastKnownProviderRunning = providerRunning;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          if (providerRunning &&
              (_visualPhase == MotorVisualPhase.off ||
                  _visualPhase == MotorVisualPhase.stopping)) {
            _visualPhase = MotorVisualPhase.starting;
          } else if (!providerRunning &&
              (_visualPhase == MotorVisualPhase.running ||
                  _visualPhase == MotorVisualPhase.starting)) {
            _visualPhase = MotorVisualPhase.stopping;
          }
        });
      });
    }

    if (autoEnabled && !_autoSpinController.isAnimating) {
      _autoSpinController.repeat();
    } else if (!autoEnabled && _autoSpinController.isAnimating) {
      _autoSpinController.stop();
      _autoSpinController.reset();
    }
  }

  void _turnMotorOn(MotorProvider prov) {
    if (_visualPhase == MotorVisualPhase.starting ||
        _visualPhase == MotorVisualPhase.running) {
      return;
    }
    setState(() {
      _visualPhase = MotorVisualPhase.starting;
      _lastKnownProviderRunning = true;
    });
    prov.sendCommand('मोटर चालू करा');
  }

  void _turnMotorOff(MotorProvider prov) {
    if (_visualPhase == MotorVisualPhase.off ||
        _visualPhase == MotorVisualPhase.stopping) {
      return;
    }
    setState(() {
      _visualPhase = MotorVisualPhase.stopping;
      _lastKnownProviderRunning = false;
    });
    if (prov.simulatorState.autoStartEnabled) {
      prov.toggleAutoStart(enable: false);
    }
    prov.sendCommand('मोटर बंद करा');
  }

  void _toggleAutoMode(MotorProvider prov) {
    final nextAuto = !prov.simulatorState.autoStartEnabled;
    prov.toggleAutoStart(enable: nextAuto);
    if (nextAuto &&
        (_visualPhase == MotorVisualPhase.off ||
            _visualPhase == MotorVisualPhase.stopping)) {
      _turnMotorOn(prov);
    }
  }

  void _handleVideoTransitionComplete(MotorVisualPhase completedPhase) {
    if (!mounted) return;
    setState(() {
      if (completedPhase == MotorVisualPhase.starting &&
          _visualPhase == MotorVisualPhase.starting) {
        _visualPhase = MotorVisualPhase.running;
      } else if (completedPhase == MotorVisualPhase.stopping &&
          _visualPhase == MotorVisualPhase.stopping) {
        _visualPhase = MotorVisualPhase.off;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<MotorProvider>();
    final sim = prov.simulatorState;
    final elec = prov.electricalState;
    final isAuto = sim.autoStartEnabled;
    final isPowerCut = !sim.isPowerAvailable;

    _syncWithProvider(sim.isMotorRunning, isAuto);

    final isStartingOrRunning = _visualPhase == MotorVisualPhase.starting ||
        _visualPhase == MotorVisualPhase.running;

    final String statusLabel;
    final Color statusDotColor;
    if (isPowerCut) {
      statusLabel = 'POWER CUT';
      statusDotColor = _error;
    } else {
      switch (_visualPhase) {
        case MotorVisualPhase.starting:
          statusLabel = 'STARTING';
          statusDotColor = _saffron;
        case MotorVisualPhase.running:
          statusLabel = 'RUNNING';
          statusDotColor = _success;
        case MotorVisualPhase.stopping:
          statusLabel = 'STOPPING';
          statusDotColor = _saffron;
        case MotorVisualPhase.off:
          statusLabel = 'OFF';
          statusDotColor = _lightOutline;
      }
    }

    final String voltageText;
    if (isPowerCut) {
      voltageText = '0 V';
    } else if (elec != null) {
      final avgV = (elec.r.voltage + elec.y.voltage + elec.b.voltage) / 3.0;
      voltageText = avgV > 0 ? '${avgV.round()} V' : '415 V';
    } else {
      voltageText = '415 V';
    }

    final String currentText;
    switch (_visualPhase) {
      case MotorVisualPhase.starting:
        currentText = '6.2 A';
      case MotorVisualPhase.stopping:
        currentText = '2.1 A';
      case MotorVisualPhase.running:
        final liveAmps = elec?.currentAmps ?? 0.0;
        currentText = '${(liveAmps > 0 ? liveAmps : 12.4).toStringAsFixed(1)} A';
      case MotorVisualPhase.off:
        currentText = '0.0 A';
    }

    final activeSchedulesCount =
        prov.schedules.where((s) => s.enabled).length;

    return Scaffold(
      backgroundColor: _lightBackground,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // Sticky Dark Blue Header
            Container(
              color: _darkBlue,
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 12,
                left: 12,
                right: 12,
                bottom: 12,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Material(
                          color: _darkSurfaceContainer,
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: () => Navigator.of(context).pop(),
                            customBorder: const CircleBorder(),
                            child: const SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Borewell Pump • 5 HP',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.wixMadeforDisplay(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'ID: DK-36-5G-8842',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.redHatMono(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _darkSecondary,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _darkSurfaceContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: statusDotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          statusLabel,
                          style: GoogleFonts.instrumentSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Main Body
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 32),
                children: [
                  // Live Animated Farm Motor Video Stage
                  MotorVideoStage(
                    phase: _visualPhase,
                    onTransitionComplete: _handleVideoTransitionComplete,
                  ),

                  const SizedBox(height: 16),

                  // Theme-Matched Control Buttons: ON, OFF, AUTO
                  Row(
                    children: [
                      Expanded(
                        child: _MotorControlButton(
                          label: 'ON',
                          icon: Icons.power_settings_new_rounded,
                          active: isStartingOrRunning,
                          pulseScale: isStartingOrRunning ? _pulseScale : null,
                          activeBg: _successSoft,
                          activeBorder: _success,
                          activeBadgeBg: _success,
                          activeBadgeFg: Colors.white,
                          activeLabelColor: _success,
                          inactiveBadgeBg: _successSoft,
                          inactiveBadgeFg: _success,
                          onTap: () => _turnMotorOn(prov),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MotorControlButton(
                          label: 'OFF',
                          icon: Icons.stop_circle_outlined,
                          active: !isStartingOrRunning,
                          pulseScale: !isStartingOrRunning ? _pulseScale : null,
                          activeBg: _errorSoft,
                          activeBorder: _error,
                          activeBadgeBg: _error,
                          activeBadgeFg: Colors.white,
                          activeLabelColor: _error,
                          inactiveBadgeBg: _errorSoft,
                          inactiveBadgeFg: _error,
                          onTap: () => _turnMotorOff(prov),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MotorControlButton(
                          label: 'AUTO',
                          icon: Icons.autorenew_rounded,
                          active: isAuto,
                          spinController: isAuto ? _autoSpinController : null,
                          activeBg: _autoYellowSoft,
                          activeBorder: _autoYellow,
                          activeBadgeBg: _autoYellow,
                          activeBadgeFg: _lightOnSurface,
                          activeLabelColor: _warning,
                          inactiveBadgeBg: _autoYellowSoft,
                          inactiveBadgeFg: _warning,
                          onTap: () => _toggleAutoMode(prov),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Live Metrics Strip
                  Row(
                    children: [
                      Expanded(
                        child: _MetricTile(
                          label: 'Voltage',
                          value: voltageText,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MetricTile(
                          label: 'Current',
                          value: currentText,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MetricTile(
                          label: 'Mode',
                          value: isAuto ? 'Auto' : 'Manual',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Multi-Page Navigation Buttons: Scheduling & Protections
                  _NavActionCard(
                    icon: Icons.schedule_rounded,
                    iconBg: _lightSecondaryContainer,
                    iconColor: _darkBlue,
                    title: 'Scheduling',
                    subtitle:
                        'Watch Timer • $activeSchedulesCount Active Schedule${activeSchedulesCount == 1 ? '' : 's'}',
                    onTap: () {
                      if (widget.onOpenSchedule != null) {
                        Navigator.of(context).pop();
                        widget.onOpenSchedule!();
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ScheduleScreen(),
                          ),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 8),

                  _NavActionCard(
                    icon: Icons.shield_outlined,
                    iconBg: _successSoft,
                    iconColor: _success,
                    title: 'Protections',
                    subtitle: 'Dry Run, Overload & Bar Analytics',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ProtectionHubScreen(),
                        ),
                      );
                    },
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

class _MotorControlButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final Animation<double>? pulseScale;
  final AnimationController? spinController;
  final Color activeBg;
  final Color activeBorder;
  final Color activeBadgeBg;
  final Color activeBadgeFg;
  final Color activeLabelColor;
  final Color inactiveBadgeBg;
  final Color inactiveBadgeFg;
  final VoidCallback onTap;

  const _MotorControlButton({
    required this.label,
    required this.icon,
    required this.active,
    this.pulseScale,
    this.spinController,
    required this.activeBg,
    required this.activeBorder,
    required this.activeBadgeBg,
    required this.activeBadgeFg,
    required this.activeLabelColor,
    required this.inactiveBadgeBg,
    required this.inactiveBadgeFg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget iconWidget = Icon(
      icon,
      size: 24,
      color: active ? activeBadgeFg : inactiveBadgeFg,
    );

    if (spinController != null) {
      iconWidget = RotationTransition(
        turns: spinController!,
        child: iconWidget,
      );
    }

    Widget buttonCard = Material(
      color: active ? activeBg : _MotorDetailsScreenState._lightSurface,
      borderRadius: BorderRadius.circular(16),
      elevation: active ? 2 : 0,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active
                  ? activeBorder
                  : _MotorDetailsScreenState._lightOutlineVariant,
              width: active ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: active ? activeBadgeBg : inactiveBadgeBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: iconWidget,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.wixMadeforDisplay(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: active
                      ? activeLabelColor
                      : _MotorDetailsScreenState._darkBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (pulseScale != null) {
      return ScaleTransition(
        scale: pulseScale!,
        child: buttonCard,
      );
    }
    return buttonCard;
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;

  const _MetricTile({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _MotorDetailsScreenState._lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _MotorDetailsScreenState._lightOutlineVariant,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.instrumentSans(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: _MotorDetailsScreenState._lightOnSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.redHatMono(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _MotorDetailsScreenState._darkBlue,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavActionCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _NavActionCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _MotorDetailsScreenState._lightSurface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _MotorDetailsScreenState._lightOutlineVariant,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 22, color: iconColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.wixMadeforDisplay(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _MotorDetailsScreenState._darkBlue,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.instrumentSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: _MotorDetailsScreenState._lightOnSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: _MotorDetailsScreenState._lightOnSurfaceVariant,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
