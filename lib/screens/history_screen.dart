import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/motor_models.dart';
import '../models/motor_state.dart' show AppLanguage;

class HistoryScreen extends StatelessWidget {
  final List<HistoryEntry> historyEntries;
  final AppLanguage language;
  final VoidCallback onClearHistory;
  final VoidCallback? onRefresh;

  const HistoryScreen({
    super.key,
    required this.historyEntries,
    this.language = AppLanguage.marathi,
    required this.onClearHistory,
    this.onRefresh,
  });

  String _formatEventTitle(HistoryEntry item) {
    final raw = item.rawMessage.trim();
    final upperRaw = raw.toUpperCase();

    if (upperRaw.contains('AUTOMATIC MOTOR START') ||
        upperRaw.contains('AUTO-START ARMED') ||
        upperRaw.contains('AUTO_START')) {
      switch (language) {
        case AppLanguage.marathi:
          return 'ऑटो-स्टार्ट द्वारे मोटर सुरू';
        case AppLanguage.hindi:
          return 'ऑटो-स्टार्ट द्वारा मोटर चालू';
        case AppLanguage.english:
          return 'Auto-Start Motor Activated';
      }
    }

    if (upperRaw.contains('POWER_OUTAGE') ||
        upperRaw.contains('POWER CUT') ||
        upperRaw.contains('SAFETY_TRIP') ||
        upperRaw.contains('SAFETY TRIP')) {
      switch (language) {
        case AppLanguage.marathi:
          return 'सुरक्षा ट्रिप: वीज खंडित झाल्यामुळे बंद';
        case AppLanguage.hindi:
          return 'सुरक्षा ट्रिप: बिजली जाने पर बंद';
        case AppLanguage.english:
          return 'Safety Trip: Power Cut Shutdown';
      }
    }

    if (raw.isNotEmpty) return raw;

    switch (item.intent.toUpperCase()) {
      case 'START_MOTOR':
        return language == AppLanguage.marathi
            ? 'मोटर चालू करा'
            : (language == AppLanguage.hindi ? 'मोटर चालू करें' : 'Start Motor');
      case 'STOP_MOTOR':
        return language == AppLanguage.marathi
            ? 'मोटर बंद करा'
            : (language == AppLanguage.hindi ? 'मोटर बंद करें' : 'Stop Motor');
      case 'CHECK_POWER':
        return language == AppLanguage.marathi
            ? 'वीज तपासा'
            : (language == AppLanguage.hindi ? 'बिजली जांचें' : 'Check Power');
      default:
        return item.intent.replaceAll('_', ' ');
    }
  }

  String _cleanReply(String reply) {
    var cleaned = reply.trim();
    cleaned = cleaned.replaceAll('सिम्युलेशननुसार ', '');
    cleaned = cleaned.replaceAll('सिम्युलेशनमध्ये ', '');
    cleaned = cleaned.replaceAll('सिम्युलेशन में ', '');
    cleaned = cleaned.replaceAll('In the simulation, ', '');
    return cleaned.trim();
  }

  String _formatTrigger(String trigger) {
    switch (trigger.toUpperCase()) {
      case 'USER_COMMAND':
        switch (language) {
          case AppLanguage.marathi:
            return 'वापरकर्ता आज्ञा';
          case AppLanguage.hindi:
            return 'उपयोगकर्ता आदेश';
          case AppLanguage.english:
            return 'User Command';
        }
      case 'AUTO_START_TRIGGERED':
      case 'AUTO_START':
        return language == AppLanguage.english ? 'Auto-Start' : 'ऑटो-स्टार्ट';
      case 'POWER_OUTAGE_TRIP':
      case 'SAFETY_TRIP':
      case 'SAFETY_SHUTDOWN':
        return language == AppLanguage.english ? 'Safety Trip' : 'सुरक्षा ट्रिप';
      default:
        return trigger.replaceAll('_', ' ');
    }
  }

  String _formatStatusTransition(String before, String after) {
    String formatState(String s) {
      if (s.toUpperCase() == 'RUNNING') {
        return language == AppLanguage.english ? 'ON' : 'चालू (ON)';
      }
      if (s.toUpperCase() == 'OFF') {
        return language == AppLanguage.english ? 'OFF' : 'बंद (OFF)';
      }
      return s;
    }

    return '${formatState(before)} → ${formatState(after)}';
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(language);
    return Container(
      color: AppColors.surface,
      child: RefreshIndicator(
        onRefresh: () async {
          onRefresh?.call();
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          children: [
            // Header Row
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
                          language: language,
                          fontSize: (language == AppLanguage.marathi ||
                                  language == AppLanguage.hindi)
                              ? 18.5
                              : 18.0,
                          fontWeight: FontWeight.w600,
                          color: AppColors.headingNavy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        strings.auditHistorySubtitle,
                        style: AppTextStyles.subtitle(
                          language: language,
                          fontSize: 12.5,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (historyEntries.isNotEmpty)
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.borderLight,
                        width: 1,
                      ),
                    ),
                    child: IconButton(
                      onPressed: onClearHistory,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.slateText,
                        size: 20,
                      ),
                      tooltip: strings.clearAll,
                      splashRadius: 20,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 14),

            // Telemetry Analytics Summary Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.borderLight,
                  width: 1,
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          language == AppLanguage.marathi
                              ? 'दैनिक सारांश · Overview'
                              : (language == AppLanguage.hindi
                                  ? 'दैनिक सारांश · Overview'
                                  : 'Daily Overview & Status'),
                          style: AppTextStyles.labelLg.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.headingSlate,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${historyEntries.length} events',
                          style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.primaryContainer,
                            fontWeight: FontWeight.w700,
                            fontSize: 10.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildMetricItem(
                        icon: Icons.flash_on_rounded,
                        iconColor: AppColors.tertiaryContainer,
                        value: '415V',
                        label: language == AppLanguage.marathi
                            ? '3-फेज वीज'
                            : (language == AppLanguage.hindi ? '3-फेज बिजली' : '3-Phase Grid'),
                      ),
                      Container(
                        width: 1,
                        height: 34,
                        color: AppColors.borderLight,
                      ),
                      _buildMetricItem(
                        icon: Icons.shield_outlined,
                        iconColor: AppColors.activeGreen,
                        value: 'Protected',
                        label: language == AppLanguage.marathi
                            ? 'सुरक्षा सक्रिय'
                            : (language == AppLanguage.hindi ? 'सुरक्षा सक्रिय' : 'Safety Trip'),
                      ),
                      Container(
                        width: 1,
                        height: 34,
                        color: AppColors.borderLight,
                      ),
                      _buildMetricItem(
                        icon: Icons.sync_rounded,
                        iconColor: AppColors.primaryContainer,
                        value: '30s',
                        label: language == AppLanguage.marathi
                            ? 'ऑटो-सायकल'
                            : (language == AppLanguage.hindi ? 'ऑटो-साइकिल' : 'Auto-Cycle'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Section Header (Different from top subtitle to avoid duplicate)
            Row(
              children: [
                const Icon(
                  Icons.history_rounded,
                  size: 17,
                  color: AppColors.primaryContainer,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    strings.isMarathi
                        ? 'मागील घडामोडींची नोंद'
                        : (strings.isHindi
                            ? 'हालिया गतिविधियों की सूची'
                            : 'Recent Activity Timeline'),
                    style: AppTextStyles.labelLg.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.headingSlate,
                      fontSize: 13.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Enclosed History Card
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.borderLight,
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.onSurface.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: historyEntries.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 36.0),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.history_toggle_off_rounded,
                              size: 44,
                              color: AppColors.outlineVariant,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              strings.noEventsRecorded,
                              style: AppTextStyles.bodyMd.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              strings.tapToSpeakOrType,
                              style: AppTextStyles.bodySm.copyWith(
                                color: AppColors.slateText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: historyEntries.length,
                      separatorBuilder: (context, index) => const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.borderLight,
                      ),
                      itemBuilder: (context, index) {
                        final item = historyEntries[index];
                        return _buildHistoryListItem(item);
                      },
                    ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(height: 3),
          Text(
            value,
            style: AppTextStyles.titleMd.copyWith(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          Text(
            label,
            style: AppTextStyles.labelSm.copyWith(
              fontSize: 10,
              color: AppColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryListItem(HistoryEntry item) {
    final isSafetyTrip = item.trigger.toUpperCase().contains('SAFETY') ||
        item.trigger.toUpperCase().contains('TRIP');
    final isMotorOn = item.motorStatusAfter.toUpperCase() == 'RUNNING';

    Color dotColor;
    Color iconBgColor;
    IconData icon;

    if (isSafetyTrip) {
      dotColor = AppColors.warningRed;
      iconBgColor = AppColors.warningLight;
      icon = Icons.warning_amber_rounded;
    } else if (isMotorOn) {
      dotColor = AppColors.activeGreen;
      iconBgColor = AppColors.activeGreenLight;
      icon = Icons.play_arrow_rounded;
    } else {
      dotColor = AppColors.secondary;
      iconBgColor = AppColors.surfaceContainer;
      icon = Icons.stop_rounded;
    }

    // Format timestamp nicely
    String timeStr = item.timestamp;
    try {
      final parsed = DateTime.parse(item.timestamp);
      timeStr =
          "${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}:${parsed.second.toString().padLeft(2, '0')}";
    } catch (_) {}

    final formattedTitle = _formatEventTitle(item);
    final cleanedReply = _cleanReply(item.assistantReply);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon Badge (Distinct per action)
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                icon,
                size: 20,
                color: dotColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Clean Title without duplicate dot
                Text(
                  formattedTitle,
                  style: AppTextStyles.labelLg.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                    fontSize: 13.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (cleanedReply.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    cleanedReply,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 11.5,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 5),
                // Badges for Trigger & Status Transition
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isSafetyTrip
                            ? AppColors.warningLight
                            : AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _formatTrigger(item.trigger),
                        style: AppTextStyles.labelSm.copyWith(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: isSafetyTrip
                              ? AppColors.warningRed
                              : AppColors.primaryContainer,
                        ),
                      ),
                    ),
                    if (item.motorStatusBefore.isNotEmpty &&
                        item.motorStatusAfter.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _formatStatusTransition(
                            item.motorStatusBefore,
                            item.motorStatusAfter,
                          ),
                          style: AppTextStyles.labelSm.copyWith(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Time
          Text(
            timeStr,
            style: AppTextStyles.labelSm.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.slateText,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
