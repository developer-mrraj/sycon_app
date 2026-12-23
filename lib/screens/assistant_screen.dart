import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/motor_models.dart' show ElectricalState;
import '../models/motor_state.dart';
import '../widgets/auto_start_card.dart';
import '../widgets/greeting_header.dart';
import '../widgets/telemetry_card.dart';
import '../widgets/three_phase_card.dart';
import '../widgets/quick_commands_bar.dart';

class AssistantScreen extends StatelessWidget {
  final MotorStateData state;
  final bool isBackendOnline;
  final int nextToggleInSeconds;
  final ElectricalState? electricalState;
  final String userTranscript;
  final String assistantReply;
  final String? safetyAlertMessage;
  final VoidCallback? onDismissSafetyAlert;
  final VoidCallback? onOpenAssistantSheet;
  final ValueChanged<bool> onMotorToggle;
  final VoidCallback onAutoStartToggle;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final VoidCallback onVoiceMicTap;
  final ValueChanged<String> onCommandSubmit;
  final ValueChanged<String> onQuickQuery;
  final VoidCallback? onDiagnosticsTap;

  const AssistantScreen({
    super.key,
    required this.state,
    this.isBackendOnline = false,
    this.nextToggleInSeconds = 0,
    this.electricalState,
    this.userTranscript = '',
    this.assistantReply = '',
    this.safetyAlertMessage,
    this.onDismissSafetyAlert,
    this.onOpenAssistantSheet,
    required this.onMotorToggle,
    required this.onAutoStartToggle,
    required this.onLanguageChanged,
    required this.onVoiceMicTap,
    required this.onCommandSubmit,
    required this.onQuickQuery,
    this.onDiagnosticsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Greeting & 3-Phase Live Indicator Bulbs
            GreetingHeader(
              selectedLanguage: state.language,
              onLanguageChanged: onLanguageChanged,
              isPowerAvailable: state.isPowerAvailable,
              electricalState: electricalState,
              onBulbsTap: onDiagnosticsTap,
            ),

            const SizedBox(height: 16),

            // 3. Safety Alert Banner (Triggered when Power Cuts while Motor was running)
            if (safetyAlertMessage != null && safetyAlertMessage!.isNotEmpty) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.warningLight,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.warningRed.withValues(alpha: 0.5),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.warningRed.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: AppColors.warningRed,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.power_off_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  AppStrings.of(state.language).safetyTripTitle,
                                  style: AppTextStyles.cardTitle(
                                    language: state.language,
                                    fontSize: 13.0,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.warningRed,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.volume_up_rounded,
                                size: 14,
                                color: AppColors.warningRed,
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            safetyAlertMessage!,
                            style: AppTextStyles.subtitle(
                              language: state.language,
                              fontSize: 12.5,
                              color: AppColors.onSurface,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onDismissSafetyAlert != null)
                      GestureDetector(
                        onTap: onDismissSafetyAlert,
                        child: const Padding(
                          padding: EdgeInsets.only(left: 4.0),
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],

            // 4. Main Centerpiece Telemetry Card (Abstract Lightbulb with 60s countdown)
            TelemetryCard(
              isMotorOn: state.isMotorOn,
              isPowerAvailable: state.isPowerAvailable,
              nextToggleInSeconds: nextToggleInSeconds,
              language: state.language,
              onToggle: () => onMotorToggle(!state.isMotorOn),
            ),

            const SizedBox(height: 14),

            // 5. Dedicated Auto-Start Control Card & Button
            AutoStartCard(
              isAutoStartEnabled: state.isAutoStartEnabled,
              isPowerAvailable: state.isPowerAvailable,
              isMotorRunning: state.isMotorOn,
              language: state.language,
              onToggle: onAutoStartToggle,
            ),

            const SizedBox(height: 14),

            // 6. Quick Commands Horizontal Bar
            QuickCommandsBar(
              language: state.language,
              onMotorToggle: onMotorToggle,
              onQueryCommand: onQuickQuery,
            ),

            const SizedBox(height: 14),

            // 5. Interactive Conversation Bubble (Section 7: Voice Transcript & Assistant Reply)
            if (userTranscript.isNotEmpty || assistantReply.isNotEmpty) ...[
              Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.primaryFixedDim.withValues(alpha: 0.5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (userTranscript.isNotEmpty) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.surfaceContainer,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.mic_rounded,
                              size: 14,
                              color: AppColors.primaryContainer,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '"$userTranscript"',
                              style: AppTextStyles.bodyMd.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (assistantReply.isNotEmpty) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Color(0xFFDCFCE7),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.smart_toy_outlined,
                              size: 14,
                              color: AppColors.activeGreen,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              assistantReply,
                              style: AppTextStyles.bodyMd.copyWith(
                                color: const Color(0xFF1E293B),
                                fontSize: 13.0,
                                height: 1.4,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],

            const SizedBox(height: 20),

            // 6. Floating Action Launcher Button (Opens Voice & Command Sheet)
            Center(
              child: InkWell(
                onTap: onOpenAssistantSheet,
                borderRadius: BorderRadius.circular(9999),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(
                      color: AppColors.primaryContainer.withValues(alpha: 0.25),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryContainer.withValues(alpha: 0.10),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.mic_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Tap to Speak or Type',
                              style: AppTextStyles.labelLg.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'बोला किंवा लिहा · Marathi · Hindi · English',
                              style: AppTextStyles.bodySm.copyWith(
                                fontSize: 11,
                                color: AppColors.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.keyboard_arrow_up_rounded,
                        color: AppColors.primaryContainer,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
