import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

class VoiceMicHub extends StatefulWidget {
  final bool isListening;
  final String feedbackText;
  final String languagesSubtitle;
  final VoidCallback onTap;

  const VoiceMicHub({
    super.key,
    required this.isListening,
    required this.feedbackText,
    this.languagesSubtitle = 'Marathi · Hindi · English',
    required this.onTap,
  });

  @override
  State<VoiceMicHub> createState() => _VoiceMicHubState();
}

class _VoiceMicHubState extends State<VoiceMicHub>
    with SingleTickerProviderStateMixin {
  late AnimationController _waveController;
  late Animation<double> _waveAnimation;
  DateTime? _lastTap;

  void _handleTap() {
    final now = DateTime.now();
    if (_lastTap != null && now.difference(_lastTap!) < const Duration(milliseconds: 350)) {
      return;
    }
    _lastTap = now;
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
    widget.onTap();
  }

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _waveAnimation = Tween<double>(begin: 0.9, end: 1.5).animate(
      CurvedAnimation(parent: _waveController, curve: Curves.easeOutQuad),
    );
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 120,
          height: 90,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Animated Expanding Halo Wave Ring (visible when listening)
              if (widget.isListening) ...[
                AnimatedBuilder(
                  animation: _waveController,
                  builder: (context, child) {
                    final progress = _waveController.value;
                    final opacity = (1.0 - progress).clamp(0.0, 1.0);
                    return Transform.scale(
                      scale: _waveAnimation.value,
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryContainer
                              .withValues(alpha: opacity * 0.35),
                          border: Border.all(
                            color: AppColors.primary
                                .withValues(alpha: opacity * 0.6),
                            width: 1.5,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryContainer.withValues(alpha: 0.12),
                  ),
                ),
              ],

              // Central Floating Action Microphone Button (72x72)
              GestureDetector(
                onTap: _handleTap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.isListening
                        ? AppColors.primary
                        : AppColors.primaryContainer,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryContainer
                            .withValues(alpha: widget.isListening ? 0.45 : 0.35),
                        blurRadius: widget.isListening ? 22 : 16,
                        spreadRadius: widget.isListening ? 3 : 1,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        widget.isListening
                            ? Icons.graphic_eq_rounded
                            : Icons.mic_rounded,
                        key: ValueKey<bool>(widget.isListening),
                        size: 34,
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 6),

        // Interactive Speech State Feedback
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Text(
            widget.feedbackText,
            key: ValueKey<String>(widget.feedbackText),
            style: AppTextStyles.titleMd.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 15.0,
              color: widget.isListening
                  ? AppColors.primary
                  : AppColors.headingSlate,
              letterSpacing: -0.1,
            ),
            textAlign: TextAlign.center,
          ),
        ),

        const SizedBox(height: 2),

        Text(
          widget.languagesSubtitle,
          style: AppTextStyles.labelSm.copyWith(
            color: AppColors.onSurfaceVariant,
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

