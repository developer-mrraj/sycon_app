import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_translations.dart';
import '../models/motor_state.dart' show AppLanguage;

/// Modern AI-style voice & text assistant bottom sheet inspired by
/// production mobile agents (ChatGPT / Gemini Live / Assistant):
/// - Clean single-line header with live status dot & language switcher
/// - Proper user / assistant chat bubbles when active
/// - Sleek animated listening waveform orb when idle or listening
/// - Single scrollable suggestion strip
/// - Unified bottom composer bar with morphing Mic / Send button
class VoiceAssistantSheet extends StatefulWidget {
  final bool isListening;
  final String feedbackMessage;
  final String userTranscript;
  final String assistantReply;
  final AppLanguage currentLanguage;
  final VoidCallback onVoiceMicTap;
  final ValueChanged<String> onCommandSubmit;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final VoidCallback onClose;

  const VoiceAssistantSheet({
    super.key,
    required this.isListening,
    required this.feedbackMessage,
    required this.userTranscript,
    required this.assistantReply,
    required this.currentLanguage,
    required this.onVoiceMicTap,
    required this.onCommandSubmit,
    required this.onLanguageChanged,
    required this.onClose,
  });

  static Future<void> show({
    required BuildContext context,
    required bool isListening,
    required String feedbackMessage,
    required String userTranscript,
    required String assistantReply,
    required AppLanguage currentLanguage,
    required VoidCallback onVoiceMicTap,
    required ValueChanged<String> onCommandSubmit,
    required ValueChanged<AppLanguage> onLanguageChanged,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return VoiceAssistantSheet(
          isListening: isListening,
          feedbackMessage: feedbackMessage,
          userTranscript: userTranscript,
          assistantReply: assistantReply,
          currentLanguage: currentLanguage,
          onVoiceMicTap: onVoiceMicTap,
          onCommandSubmit: onCommandSubmit,
          onLanguageChanged: onLanguageChanged,
          onClose: () => Navigator.pop(ctx),
        );
      },
    );
  }

  @override
  State<VoiceAssistantSheet> createState() => _VoiceAssistantSheetState();
}

class _VoiceAssistantSheetState extends State<VoiceAssistantSheet>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  late final AnimationController _waveController;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final next = _controller.text.trim().isNotEmpty;
    if (next != _hasText) {
      setState(() => _hasText = next);
    }
  }

  void _handleSubmit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    FocusScope.of(context).unfocus();
    widget.onCommandSubmit(text);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _waveController.dispose();
    super.dispose();
  }

  String _statusLabel(AppLanguage lang) {
    if (widget.isListening) {
      switch (lang) {
        case AppLanguage.marathi:
          return 'ऐकत आहे…';
        case AppLanguage.hindi:
          return 'सुन रहा हूँ…';
        case AppLanguage.english:
          return 'Listening…';
      }
    }
    switch (lang) {
      case AppLanguage.marathi:
        return 'तयार · मराठी / हिंदी / EN';
      case AppLanguage.hindi:
        return 'तैयार · हिंदी / मराठी / EN';
      case AppLanguage.english:
        return 'Ready · EN / मराठी / हिंदी';
    }
  }

  String _promptHint(AppLanguage lang) {
    if (widget.isListening) {
      switch (lang) {
        case AppLanguage.marathi:
          return 'तुमची आज्ञा बोला…';
        case AppLanguage.hindi:
          return 'अपना आदेश बोलिए…';
        case AppLanguage.english:
          return 'Go ahead, I’m listening…';
      }
    }
    switch (lang) {
      case AppLanguage.marathi:
        return 'बोलण्यासाठी माईक दाबा किंवा खाली लिहा';
      case AppLanguage.hindi:
        return 'बोलने के लिए माइक दबाएं या नीचे लिखें';
      case AppLanguage.english:
        return 'Tap the mic to speak or type below';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final strings = AppStrings.of(widget.currentLanguage);
    final hasConversation = widget.userTranscript.trim().isNotEmpty ||
        widget.assistantReply.trim().isNotEmpty;

    final suggestions = <(String, IconData, Color)>[
      (strings.cmdStartMotor, Icons.play_arrow_rounded, AppColors.activeGreenDark),
      (strings.cmdStopMotor, Icons.stop_rounded, AppColors.warningDarkRed),
      (strings.cmdCheckPower, Icons.bolt_rounded, AppColors.alertAmberDark),
      (strings.cmdCheckWater, Icons.water_drop_rounded, AppColors.infoBlue),
      (strings.cmdCheckVoltage, Icons.speed_rounded, AppColors.headingSlate),
    ];

    return Container(
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Color(0x220F172A),
            blurRadius: 28,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag Handle
            const SizedBox(height: 10),
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // 1. Minimal Enterprise AI Header (no duplicate truncated subtitle)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 10, 10),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.primaryFixed,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: AppColors.primaryFixedDim),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 17,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          strings.voiceAssistantTitle,
                          style: AppTextStyles.cardTitle(
                            language: widget.currentLanguage,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: widget.isListening
                                    ? AppColors.primary
                                    : AppColors.activeGreen,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                _statusLabel(widget.currentLanguage),
                                style: AppTextStyles.subtitle(
                                  language: widget.currentLanguage,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: widget.isListening
                                      ? AppColors.primary
                                      : AppColors.slateText,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Compact Language Switcher Pill
                  InkWell(
                    onTap: () {
                      final nextIdx = (widget.currentLanguage.index + 1) %
                          AppLanguage.values.length;
                      widget.onLanguageChanged(AppLanguage.values[nextIdx]);
                    },
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.translate_rounded,
                            size: 13.5,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.currentLanguage.displayName,
                            style: AppTextStyles.chipLabel(
                              language: widget.currentLanguage,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: widget.onClose,
                    visualDensity: VisualDensity.compact,
                    icon: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: AppColors.headingSlate,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: AppColors.borderLight),

            // 2. Dynamic Conversation Body / Sleek Animated Listening State
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: hasConversation
                  ? _buildConversationThread(strings)
                  : _buildEmptyHeroState(strings),
            ),

            // 3. Single Horizontal Scrollable Suggestion Strip
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: suggestions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final item = suggestions[idx];
                  return InkWell(
                    onTap: () => widget.onCommandSubmit(item.$1),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(item.$2, size: 14, color: item.$3),
                          const SizedBox(width: 5),
                          Text(
                            item.$1,
                            style: AppTextStyles.chipLabel(
                              language: widget.currentLanguage,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // 4. Unified Modern Bottom Composer Bar (Text Input + Morphing Mic/Send)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 5, 5, 5),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: widget.isListening
                        ? AppColors.activeGreen.withValues(alpha: 0.55)
                        : AppColors.borderLight,
                    width: widget.isListening ? 1.4 : 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _handleSubmit(),
                        style: AppTextStyles.bodyMd.copyWith(
                          fontSize: 13.5,
                          color: AppColors.onSurface,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 8),
                          hintText: widget.isListening
                              ? _statusLabel(widget.currentLanguage)
                              : strings.typeCommandHint,
                          hintStyle: AppTextStyles.subtitle(
                            language: widget.currentLanguage,
                            fontSize: 13,
                            color: widget.isListening
                                ? AppColors.activeGreenDark
                                : AppColors.mutedSlate,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Morphing Action Orb: Send (↑) when typing, Mic when empty
                    GestureDetector(
                      onTap: _hasText ? _handleSubmit : widget.onVoiceMicTap,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _hasText
                              ? AppColors.primary
                              : (widget.isListening
                                  ? AppColors.activeGreen
                                  : AppColors.primary),
                          boxShadow: [
                            BoxShadow(
                              color: (widget.isListening && !_hasText
                                      ? AppColors.activeGreen
                                      : AppColors.primary)
                                  .withValues(alpha: 0.28),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          _hasText
                              ? Icons.arrow_upward_rounded
                              : (widget.isListening
                                  ? Icons.stop_rounded
                                  : Icons.mic_rounded),
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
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

  Widget _buildEmptyHeroState(AppStrings strings) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 6),
        // Tappable interactive waveform orb
        GestureDetector(
          onTap: widget.onVoiceMicTap,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _waveController,
              builder: (context, _) {
                final t = _waveController.value * 2 * math.pi;
                return SizedBox(
                  height: 76,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (widget.isListening)
                        Container(
                          width: 64 + (math.sin(t).abs() * 14),
                          height: 64 + (math.sin(t).abs() * 14),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.activeGreen.withValues(alpha: 0.16),
                          ),
                        ),
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: widget.isListening
                                ? const [Color(0xFF34D399), AppColors.activeGreen]
                                : const [AppColors.primaryLight, AppColors.primary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (widget.isListening
                                      ? AppColors.activeGreen
                                      : AppColors.primary)
                                  .withValues(alpha: 0.28),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: widget.isListening
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(4, (i) {
                                  final barH = 10.0 +
                                      (math.sin(t + i * 1.1).abs() * 16.0);
                                  return Container(
                                    width: 3.2,
                                    height: barH,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 1.6),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                  );
                                }),
                              )
                            : const Icon(
                                Icons.mic_rounded,
                                color: Colors.white,
                                size: 26,
                              ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          strings.greetingTitle,
          textAlign: TextAlign.center,
          style: AppTextStyles.header(
            language: widget.currentLanguage,
            fontSize: 17.5,
            fontWeight: FontWeight.w800,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _promptHint(widget.currentLanguage),
          textAlign: TextAlign.center,
          style: AppTextStyles.subtitle(
            language: widget.currentLanguage,
            fontSize: 12.5,
            color: widget.isListening
                ? AppColors.primary
                : AppColors.slateText,
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildConversationThread(AppStrings strings) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.userTranscript.trim().isNotEmpty)
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 280),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: const BoxDecoration(
                color: AppColors.primaryFixed,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(5),
                ),
              ),
              child: Text(
                widget.userTranscript.trim(),
                style: AppTextStyles.bodyMd.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
            ),
          ),
        if (widget.userTranscript.trim().isNotEmpty &&
            widget.assistantReply.trim().isNotEmpty)
          const SizedBox(height: 10),
        if (widget.assistantReply.trim().isNotEmpty)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 26,
                height: 26,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: AppColors.primaryFixed,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.primaryFixedDim),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 13,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(5),
                      topRight: Radius.circular(18),
                      bottomLeft: Radius.circular(18),
                      bottomRight: Radius.circular(18),
                    ),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Text(
                    widget.assistantReply.trim(),
                    style: AppTextStyles.bodyMd.copyWith(
                      fontSize: 13.5,
                      height: 1.45,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
              ),
            ],
          ),
        if (widget.isListening) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: AppColors.activeGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _statusLabel(widget.currentLanguage),
                style: AppTextStyles.subtitle(
                  language: widget.currentLanguage,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.activeGreenDark,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 6),
      ],
    );
  }
}
