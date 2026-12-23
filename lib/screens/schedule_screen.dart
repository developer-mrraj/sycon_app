import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/schedule_entry.dart';
import '../providers/motor_provider.dart';
import '../widgets/analog_clock_picker.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final TextEditingController _nameController =
      TextEditingController(text: 'Morning Watering Slot');
  int _startHour = 6;
  bool _startIsPm = false;
  int _stopHour = 10;
  bool _stopIsPm = false;
  bool _editingStart = true;
  bool _activateImmediately = true;
  String _selectedPreset = '6-10';
  final Set<String> _selectedDays = {'Mon', 'Tue', 'Wed', 'Thu', 'Fri'};

  static const _allDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  int get _durationHours {
    final s24 = (_startHour % 12) + (_startIsPm ? 12 : 0);
    final e24 = (_stopHour % 12) + (_stopIsPm ? 12 : 0);
    final diff = e24 - s24;
    return diff <= 0 ? diff + 24 : diff;
  }

  void _applyPreset({
    required String key,
    required int start,
    required bool startPm,
    required int stop,
    required bool stopPm,
    required String name,
  }) {
    setState(() {
      _selectedPreset = key;
      _startHour = start;
      _startIsPm = startPm;
      _stopHour = stop;
      _stopIsPm = stopPm;
      _nameController.text = name;
    });
  }

  void _resetClock() {
    _applyPreset(
      key: '6-10',
      start: 6,
      startPm: false,
      stop: 10,
      stopPm: false,
      name: 'Morning Watering Slot',
    );
  }

  Future<void> _saveSchedule(MotorProvider prov) async {
    final name = _nameController.text.trim().isEmpty
        ? 'Custom Schedule'
        : _nameController.text.trim();
    final entry = ScheduleEntry(
      id: 'sch_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      motorId: 'main',
      motorName: 'Main Pump (5.0 HP)',
      startHour: _startHour,
      startIsPm: _startIsPm,
      stopHour: _stopHour,
      stopIsPm: _stopIsPm,
      days: Set<String>.from(_selectedDays),
      enabled: _activateImmediately,
    );

    await prov.addSchedule(entry, activateNow: _activateImmediately);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.darkSlate,
        content: Text(
          '✓ "$name" saved (${entry.startFormatted} – ${entry.stopFormatted})',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<MotorProvider>();
    final strings = AppStrings.of(prov.currentLanguage);
    final schedules = prov.schedules;

    return Container(
      color: AppColors.surface,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 160),
        children: [
          // Sub-header & Target Motor Chip
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.activeGreen,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          strings.automatedTimerEyebrow,
                          style: AppTextStyles.subtitle(
                            language: prov.currentLanguage,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.slateText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      strings.createScheduleTitle,
                      style: AppTextStyles.header(
                        language: prov.currentLanguage,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Reset clock',
                onPressed: _resetClock,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.borderLight),
                ),
                icon: const Icon(Icons.refresh_rounded,
                    size: 19, color: AppColors.headingSlate),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Target Motor Pill Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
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
              children: [
                Container(
                  width: 38,
                  height: 38,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Image.asset(
                    'assets/images/pump_blue_transparent.png',
                    fit: BoxFit.contain,
                    cacheWidth: 160,
                    gaplessPlayback: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Main Pump (5.0 HP)',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        strings.scheduleTargetSub,
                        style: AppTextStyles.subtitle(
                          language: prov.currentLanguage,
                          fontSize: 11,
                          color: AppColors.slateText,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.activeGreenSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    strings.selectedBadge,
                    style: AppTextStyles.chipLabel(
                      language: prov.currentLanguage,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.activeGreenDark,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Schedule Name & Fast Presets Card
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _nameController,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.label_outline_rounded,
                        size: 18, color: AppColors.infoBlue),
                    hintText: strings.scheduleNameHint,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: InputBorder.none,
                  ),
                ),
                const Divider(height: 12, color: AppColors.borderLight),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _PresetChip(
                        label: '6–10 AM',
                        active: _selectedPreset == '6-10',
                        onTap: () => _applyPreset(
                          key: '6-10',
                          start: 6,
                          startPm: false,
                          stop: 10,
                          stopPm: false,
                          name: 'Morning Irrigation',
                        ),
                      ),
                      const SizedBox(width: 6),
                      _PresetChip(
                        label: '2–5 PM',
                        active: _selectedPreset == '2-5',
                        onTap: () => _applyPreset(
                          key: '2-5',
                          start: 2,
                          startPm: true,
                          stop: 5,
                          stopPm: true,
                          name: 'Afternoon Cycle',
                        ),
                      ),
                      const SizedBox(width: 6),
                      _PresetChip(
                        label: '10 PM–2 AM',
                        active: _selectedPreset == '10-2',
                        onTap: () => _applyPreset(
                          key: '10-2',
                          start: 10,
                          startPm: true,
                          stop: 2,
                          stopPm: false,
                          name: 'Night Drip Slot',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // HERO ANALOG CLOCK TIME PICKER CARD
          Container(
            padding: const EdgeInsets.all(14),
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.schedule_rounded,
                                  size: 15, color: AppColors.infoBlue),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  strings.setClockTimeTitle,
                                  style: AppTextStyles.chipLabel(
                                    language: prov.currentLanguage,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.onSurface,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            strings.setClockTimeSub,
                            style: AppTextStyles.subtitle(
                              language: prov.currentLanguage,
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
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.activeGreenSoft,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: Text(
                        strings.durationLabel(_durationHours),
                        style: AppTextStyles.chipLabel(
                          language: prov.currentLanguage,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.activeGreenDark,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Start vs Stop Mode Selector Tabs
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _TimeModeTab(
                          eyebrow: strings.startTimeTab,
                          timeText:
                              '${_startHour.toString().padLeft(2, '0')}:00',
                          ampm: _startIsPm ? 'PM' : 'AM',
                          active: _editingStart,
                          accentColor: AppColors.activeGreenDark,
                          tintColor: AppColors.activeGreenSoft,
                          onSelect: () => setState(() => _editingStart = true),
                          onToggleAmPm: () => setState(() {
                            _startIsPm = !_startIsPm;
                            _selectedPreset = 'custom';
                          }),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _TimeModeTab(
                          eyebrow: strings.stopTimeTab,
                          timeText: '${_stopHour.toString().padLeft(2, '0')}:00',
                          ampm: _stopIsPm ? 'PM' : 'AM',
                          active: !_editingStart,
                          accentColor: AppColors.warningDarkRed,
                          tintColor: AppColors.warningLight,
                          onSelect: () => setState(() => _editingStart = false),
                          onToggleAmPm: () => setState(() {
                            _stopIsPm = !_stopIsPm;
                            _selectedPreset = 'custom';
                          }),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Interactive Clock Dial
                AnalogClockPicker(
                  startHour: _startHour,
                  stopHour: _stopHour,
                  editingStart: _editingStart,
                  onHourPicked: (hour) {
                    setState(() {
                      _selectedPreset = 'custom';
                      if (_editingStart) {
                        _startHour = hour;
                        if (_startHour == _stopHour &&
                            _startIsPm == _stopIsPm) {
                          _stopHour = (_startHour % 12) + 2;
                          if (_stopHour > 12) _stopHour -= 12;
                        }
                      } else {
                        _stopHour = hour;
                      }
                    });
                  },
                ),

                const SizedBox(height: 10),

                // Instructional tip pill
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _editingStart
                        ? AppColors.activeGreenSoft
                        : AppColors.warningLight,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: _editingStart
                          ? const Color(0xFFA7F3D0)
                          : AppColors.primaryFixedDim,
                    ),
                  ),
                  child: Text(
                    _editingStart
                        ? strings.clockTipStart
                        : strings.clockTipStop,
                    style: AppTextStyles.chipLabel(
                      language: prov.currentLanguage,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: _editingStart
                          ? AppColors.activeGreenDark
                          : AppColors.warningDarkRed,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Repeat Days Card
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
                      child: Row(
                        children: [
                          const Icon(Icons.event_repeat_rounded,
                              size: 16, color: AppColors.activeGreenDark),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              strings.repeatDaysTitle,
                              style: AppTextStyles.cardTitle(
                                language: prov.currentLanguage,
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
                      onTap: () {
                        setState(() {
                          if (_selectedDays.length == 7) {
                            _selectedDays.clear();
                          } else {
                            _selectedDays.addAll(_allDays);
                          }
                        });
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.activeGreenSoft,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFA7F3D0)),
                        ),
                        child: Text(
                          _selectedDays.length == 7
                              ? strings.clearDaysBadge
                              : strings.allDaysBadge,
                          style: AppTextStyles.chipLabel(
                            language: prov.currentLanguage,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.activeGreenDark,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: _allDays.map((day) {
                    final active = _selectedDays.contains(day);
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              if (active) {
                                _selectedDays.remove(day);
                              } else {
                                _selectedDays.add(day);
                              }
                            });
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.activeGreenDark
                                  : AppColors.surfaceContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                strings.localizeWeekday(day),
                                style: AppTextStyles.chipLabel(
                                  language: prov.currentLanguage,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: active
                                      ? Colors.white
                                      : AppColors.slateText,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Activate Immediately Toggle
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Row(
              children: [
                const Icon(Icons.bolt_rounded,
                    color: AppColors.alertAmberDark, size: 19),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.activateImmediatelyTitle,
                        style: AppTextStyles.cardTitle(
                          language: prov.currentLanguage,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        strings.activateImmediatelySub,
                        style: AppTextStyles.subtitle(
                          language: prov.currentLanguage,
                          fontSize: 10.5,
                          color: AppColors.slateText,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: _activateImmediately,
                  activeTrackColor: AppColors.activeGreen,
                  activeThumbColor: Colors.white,
                  onChanged: (v) => setState(() => _activateImmediately = v),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Primary Green Save CTA (compact 44px height)
          SizedBox(
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () => _saveSchedule(prov),
              icon: const Icon(Icons.check_rounded, size: 18),
              label: Text(
                strings.saveScheduleBtn,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.activeGreen,
                foregroundColor: Colors.white,
                elevation: 1,
                shadowColor: AppColors.activeGreen.withValues(alpha: 0.35),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Saved Schedules List
          Row(
            children: [
              const Icon(Icons.list_alt_rounded,
                  size: 16, color: AppColors.headingSlate),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  strings.savedSchedulesTitle(schedules.length),
                  style: AppTextStyles.cardTitle(
                    language: prov.currentLanguage,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: prov.isBackendOnline
                      ? AppColors.activeGreenSoft
                      : AppColors.alertAmberLight,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: prov.isBackendOnline
                        ? const Color(0xFFA7F3D0)
                        : const Color(0xFFFDE68A),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: prov.isBackendOnline
                            ? AppColors.activeGreen
                            : AppColors.alertAmberDark,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      prov.isBackendOnline
                          ? strings.liveApiLabel
                          : strings.localSyncBadge,
                      style: AppTextStyles.chipLabel(
                        language: prov.currentLanguage,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: prov.isBackendOnline
                            ? AppColors.activeGreenDark
                            : AppColors.alertAmberDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (schedules.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Center(
                child: Text(
                  strings.noSchedulesSaved,
                  style: AppTextStyles.subtitle(
                    language: prov.currentLanguage,
                    color: AppColors.slateText,
                    fontSize: 12.5,
                  ),
                ),
              ),
            )
          else
            ...schedules.map(
              (s) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: s.enabled
                        ? AppColors.activeGreen.withValues(alpha: 0.45)
                        : AppColors.borderLight,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: s.enabled
                            ? AppColors.activeGreenSoft
                            : AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.schedule_rounded,
                        size: 20,
                        color: s.enabled
                            ? AppColors.activeGreenDark
                            : AppColors.mutedSlate,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.name,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${s.startFormatted} – ${s.stopFormatted} (${s.durationHours}h)',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slateText,
                            ),
                          ),
                          if (s.days.isNotEmpty)
                            Text(
                              s.days.join(', '),
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.mutedSlate,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: s.enabled,
                      activeTrackColor: AppColors.activeGreen,
                      activeThumbColor: Colors.white,
                      onChanged: (v) => prov.toggleScheduleEnabled(s.id, v),
                    ),
                    IconButton(
                      onPressed: () => prov.deleteSchedule(s.id),
                      icon: const Icon(Icons.delete_outline_rounded,
                          size: 19, color: AppColors.mutedSlate),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _PresetChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? AppColors.activeGreenSoft
              : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? const Color(0xFFA7F3D0) : AppColors.borderLight,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: active ? AppColors.activeGreenDark : AppColors.slateText,
          ),
        ),
      ),
    );
  }
}

class _TimeModeTab extends StatelessWidget {
  final String eyebrow;
  final String timeText;
  final String ampm;
  final bool active;
  final Color accentColor;
  final Color tintColor;
  final VoidCallback onSelect;
  final VoidCallback onToggleAmPm;

  const _TimeModeTab({
    required this.eyebrow,
    required this.timeText,
    required this.ampm,
    required this.active,
    required this.accentColor,
    required this.tintColor,
    required this.onSelect,
    required this.onToggleAmPm,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onSelect,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? accentColor.withValues(alpha: 0.45) : Colors.transparent,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Text(
              eyebrow,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w900,
                color: active ? accentColor : AppColors.mutedSlate,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    timeText,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: active ? accentColor : AppColors.slateText,
                    ),
                  ),
                  const SizedBox(width: 5),
                  GestureDetector(
                    onTap: onToggleAmPm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: active
                            ? tintColor
                            : AppColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        ampm,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: active ? accentColor : AppColors.headingSlate,
                        ),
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
}
