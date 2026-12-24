import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/schedule_entry.dart';
import '../providers/motor_provider.dart';
import '../widgets/analog_clock_picker.dart';
import '../widgets/app_screen_background.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  static const Color _darkBlue = Color(0xFF0D2B52);

  int _startHour = 6;
  int _startMinute = 0;
  bool _startIsPm = false;

  int _stopHour = 10;
  int _stopMinute = 0;
  bool _stopIsPm = false;

  bool _editingStart = true;
  bool _editingMinute = false;
  final Set<String> _selectedDays = {'Mon', 'Tue', 'Wed', 'Thu', 'Fri'};

  static const _allDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  String get _durationText {
    final s24 = ((_startHour % 12) + (_startIsPm ? 12 : 0)) * 60 + _startMinute;
    final e24 = ((_stopHour % 12) + (_stopIsPm ? 12 : 0)) * 60 + _stopMinute;
    var diff = e24 - s24;
    if (diff <= 0) diff += 24 * 60;
    final h = diff ~/ 60;
    final m = diff % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  void _resetClock() {
    setState(() {
      _startHour = 6;
      _startMinute = 0;
      _startIsPm = false;
      _stopHour = 10;
      _stopMinute = 0;
      _stopIsPm = false;
      _editingStart = true;
      _editingMinute = false;
    });
  }

  Future<void> _saveSchedule(MotorProvider prov) async {
    final entry = ScheduleEntry(
      id: 'sch_${DateTime.now().millisecondsSinceEpoch}',
      name: 'Motor Timer',
      motorId: 'main',
      motorName: 'Borewell Pump • 5 HP',
      startHour: _startHour,
      startMinute: _startMinute,
      startIsPm: _startIsPm,
      stopHour: _stopHour,
      stopMinute: _stopMinute,
      stopIsPm: _stopIsPm,
      days: Set<String>.from(_selectedDays),
      enabled: true,
    );

    await prov.addSchedule(entry, activateNow: true);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.darkSlate,
        content: Text(
          '✓ Schedule saved (${entry.startFormatted} – ${entry.stopFormatted})',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<MotorProvider>();
    final strings = AppStrings.of(prov.currentLanguage);
    final schedules = prov.schedules;

    return AppScreenBackground(
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 150),
        children: [
          // Clean Header
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.createScheduleTitle,
                  style: AppTextStyles.header(
                    language: prov.currentLanguage,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color: _darkBlue,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Reset clock',
                onPressed: _resetClock,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.borderLight),
                ),
                icon: const Icon(
                  Icons.refresh_rounded,
                  size: 19,
                  color: _darkBlue,
                ),
              ),
            ],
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
                  color: _darkBlue.withValues(alpha: 0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Top Bar: Duration + HR/MIN Toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.activeGreenSoft,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.timelapse_rounded,
                            size: 14,
                            color: AppColors.activeGreenDark,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _durationText,
                            style: AppTextStyles.chipLabel(
                              language: prov.currentLanguage,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.activeGreenDark,
                            ),
                          ),
                        ],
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
                          _UnitPill(
                            label: 'HR',
                            active: !_editingMinute,
                            onTap: () => setState(() => _editingMinute = false),
                          ),
                          _UnitPill(
                            label: 'MIN',
                            active: _editingMinute,
                            onTap: () => setState(() => _editingMinute = true),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Start vs Stop Time Cards
                Row(
                  children: [
                    Expanded(
                      child: _TimeSelectorCard(
                        eyebrow: strings.startTimeTab,
                        hour: _startHour,
                        minute: _startMinute,
                        isPm: _startIsPm,
                        active: _editingStart,
                        editingMinute: _editingMinute,
                        accentColor: AppColors.activeGreenDark,
                        tintColor: AppColors.activeGreenSoft,
                        onTapHour: () => setState(() {
                          _editingStart = true;
                          _editingMinute = false;
                        }),
                        onTapMinute: () => setState(() {
                          _editingStart = true;
                          _editingMinute = true;
                        }),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _TimeSelectorCard(
                        eyebrow: strings.stopTimeTab,
                        hour: _stopHour,
                        minute: _stopMinute,
                        isPm: _stopIsPm,
                        active: !_editingStart,
                        editingMinute: _editingMinute,
                        accentColor: AppColors.warningDarkRed,
                        tintColor: AppColors.warningLight,
                        onTapHour: () => setState(() {
                          _editingStart = false;
                          _editingMinute = false;
                        }),
                        onTapMinute: () => setState(() {
                          _editingStart = false;
                          _editingMinute = true;
                        }),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // Standard Aesthetic Watch Dial (2 hands: Hour + Minute for active Start/Stop)
                AnalogClockPicker(
                  hour: _editingStart ? _startHour : _stopHour,
                  minute: _editingStart ? _startMinute : _stopMinute,
                  editingStart: _editingStart,
                  editingMinute: _editingMinute,
                  onHourPicked: (hour) {
                    setState(() {
                      if (_editingStart) {
                        _startHour = hour;
                      } else {
                        _stopHour = hour;
                      }
                    });
                  },
                  onMinutePicked: (minute) {
                    setState(() {
                      if (_editingStart) {
                        _startMinute = minute;
                      } else {
                        _stopMinute = minute;
                      }
                    });
                  },
                ),

                const SizedBox(height: 16),

                // AM / PM Selector right on the Clock Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ClockAmPmPill(
                            label: 'AM',
                            selected: _editingStart ? !_startIsPm : !_stopIsPm,
                            accentColor: _editingStart
                                ? AppColors.activeGreenDark
                                : AppColors.warningDarkRed,
                            onTap: () => setState(() {
                              if (_editingStart) {
                                _startIsPm = false;
                              } else {
                                _stopIsPm = false;
                              }
                            }),
                          ),
                          const SizedBox(width: 4),
                          _ClockAmPmPill(
                            label: 'PM',
                            selected: _editingStart ? _startIsPm : _stopIsPm,
                            accentColor: _editingStart
                                ? AppColors.activeGreenDark
                                : AppColors.warningDarkRed,
                            onTap: () => setState(() {
                              if (_editingStart) {
                                _startIsPm = true;
                              } else {
                                _stopIsPm = true;
                              }
                            }),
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
                    Row(
                      children: [
                        const Icon(
                          Icons.event_repeat_rounded,
                          size: 16,
                          color: AppColors.activeGreenDark,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          strings.repeatDaysTitle,
                          style: AppTextStyles.cardTitle(
                            language: prov.currentLanguage,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: _darkBlue,
                          ),
                        ),
                      ],
                    ),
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
                                  ? _darkBlue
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

          const SizedBox(height: 12),

          // Primary Save Schedule CTA
          SizedBox(
            height: 46,
            child: ElevatedButton.icon(
              onPressed: () => _saveSchedule(prov),
              icon: const Icon(Icons.check_rounded, size: 19),
              label: Text(
                strings.saveScheduleBtn,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.activeGreen,
                foregroundColor: Colors.white,
                elevation: 1,
                shadowColor: AppColors.activeGreen.withValues(alpha: 0.35),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Saved Schedules List
          Row(
            children: [
              const Icon(Icons.list_alt_rounded, size: 16, color: _darkBlue),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  strings.savedSchedulesTitle(schedules.length),
                  style: AppTextStyles.cardTitle(
                    language: prov.currentLanguage,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: _darkBlue,
                  ),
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
                            '${s.startFormatted} – ${s.stopFormatted}',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: _darkBlue,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (s.days.isNotEmpty)
                            Text(
                              s.days.join(', '),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.slateText,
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
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 19,
                        color: AppColors.mutedSlate,
                      ),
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

class _UnitPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _UnitPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF0D2B52) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : AppColors.slateText,
          ),
        ),
      ),
    );
  }
}

class _TimeSelectorCard extends StatelessWidget {
  final String eyebrow;
  final int hour;
  final int minute;
  final bool isPm;
  final bool active;
  final bool editingMinute;
  final Color accentColor;
  final Color tintColor;
  final VoidCallback onTapHour;
  final VoidCallback onTapMinute;

  const _TimeSelectorCard({
    required this.eyebrow,
    required this.hour,
    required this.minute,
    required this.isPm,
    required this.active,
    required this.editingMinute,
    required this.accentColor,
    required this.tintColor,
    required this.onTapHour,
    required this.onTapMinute,
  });

  @override
  Widget build(BuildContext context) {
    final hourStr = hour.toString().padLeft(2, '0');
    final minStr = minute.toString().padLeft(2, '0');
    final hourSelected = active && !editingMinute;
    final minSelected = active && editingMinute;

    return GestureDetector(
      onTap: onTapHour,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: active
              ? tintColor.withValues(alpha: 0.45)
              : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? accentColor : AppColors.borderLight,
            width: active ? 1.6 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              eyebrow,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w900,
                color: active ? accentColor : AppColors.mutedSlate,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: onTapHour,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: hourSelected ? accentColor : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: hourSelected
                              ? accentColor
                              : AppColors.borderLight,
                        ),
                      ),
                      child: Text(
                        hourStr,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color:
                              hourSelected ? Colors.white : AppColors.onSurface,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      ':',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: active ? accentColor : AppColors.slateText,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: onTapMinute,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: minSelected ? accentColor : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color:
                              minSelected ? accentColor : AppColors.borderLight,
                        ),
                      ),
                      child: Text(
                        minStr,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color:
                              minSelected ? Colors.white : AppColors.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isPm ? 'PM' : 'AM',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: active ? accentColor : AppColors.slateText,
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

class _ClockAmPmPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  const _ClockAmPmPill({
    required this.label,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? accentColor : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : AppColors.slateText,
          ),
        ),
      ),
    );
  }
}
