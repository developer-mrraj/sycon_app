import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/motor_models.dart';
import '../models/motor_state.dart' show AppLanguage;
import '../widgets/app_screen_background.dart';
import 'add_motor_screen.dart';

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
  static const Color _darkBlue = Color(0xFF0D2B52);
  static const Color _saffron = Color(0xFFFF6B00);
  String _search = '';
  final List<AddedMotorInfo> _motors = [
    const AddedMotorInfo(
      name: 'Borewell Pump • 5 HP',
      deviceId: 'DK-36-5G-8842',
      phone: '9876543210',
    ),
  ];

  Future<void> _openAddMotor() async {
    final added = await Navigator.of(context).push<AddedMotorInfo>(
      MaterialPageRoute(builder: (_) => const AddMotorScreen()),
    );
    if (added != null && mounted) {
      setState(() {
        _motors.insert(0, added);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(widget.language);
    final isRunning = widget.simulatorState.isMotorRunning;
    final isPowerCut = !widget.simulatorState.isPowerAvailable;
    final faults = widget.electricalState?.activeFaults ?? const [];
    final hasFault = isPowerCut || faults.isNotEmpty;

    final filteredMotors = _motors.where((m) {
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      return m.name.toLowerCase().contains(q) ||
          m.deviceId.toLowerCase().contains(q);
    }).toList();

    final Color accentColor = hasFault
        ? AppColors.warningDarkRed
        : (isRunning ? AppColors.activeGreenDark : _darkBlue);

    final Color badgeBg = hasFault
        ? const Color(0xFFFEF2F2)
        : (isRunning ? const Color(0xFFDCFCE7) : const Color(0xFFE8EFF8));

    final String statusText = hasFault
        ? strings.faultCutBadge
        : (isRunning ? strings.filterRunningLabel : strings.filterStoppedLabel);

    return AppScreenBackground(
      child: RefreshIndicator(
        onRefresh: () async => widget.onRefresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          children: [
            // Clean Header Row + Add Motor Button
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.myMotorsTitle,
                        style: AppTextStyles.header(
                          language: widget.language,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: _darkBlue,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        strings.motorsSubtitle,
                        style: AppTextStyles.subtitle(
                          language: widget.language,
                          fontSize: 12.5,
                          color: AppColors.slateText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _openAddMotor,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text(
                    'Add Motor',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _saffron,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: Colors.white,
                  shape: const CircleBorder(
                    side: BorderSide(color: AppColors.borderLight),
                  ),
                  child: IconButton(
                    onPressed: widget.onRefresh,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: _darkBlue,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Slim Search Bar
            Container(
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                style: const TextStyle(
                  fontSize: 13.5,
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
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Slim Decorated Motor Cards
            if (filteredMotors.isNotEmpty)
              ...filteredMotors.map(
                (motor) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: widget.onOpenDetails,
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.white,
                              badgeBg.withValues(alpha: 0.35),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: hasFault
                                ? AppColors.warningRed.withValues(alpha: 0.45)
                                : (isRunning
                                    ? AppColors.activeGreen
                                        .withValues(alpha: 0.5)
                                    : AppColors.borderLight),
                            width: 1.4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: accentColor.withValues(alpha: 0.08),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(17),
                          child: Row(
                            children: [
                              Container(
                                width: 5,
                                height: 74,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      accentColor,
                                      accentColor.withValues(alpha: 0.55),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 48,
                                        height: 48,
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: badgeBg,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: accentColor
                                                .withValues(alpha: 0.22),
                                          ),
                                        ),
                                        child: Image.asset(
                                          isRunning
                                              ? 'assets/images/pump_green_transparent.png'
                                              : 'assets/images/pump_blue_transparent.png',
                                          fit: BoxFit.contain,
                                          cacheWidth: 160,
                                          gaplessPlayback: true,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              motor.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 15.5,
                                                fontWeight: FontWeight.w800,
                                                color: _darkBlue,
                                                letterSpacing: -0.2,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                Container(
                                                  width: 7,
                                                  height: 7,
                                                  decoration: BoxDecoration(
                                                    color: accentColor,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  statusText,
                                                  style: AppTextStyles.chipLabel(
                                                    language: widget.language,
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: accentColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.9),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.borderLight,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.chevron_right_rounded,
                                          color: _darkBlue,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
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
          ],
        ),
      ),
    );
  }
}
