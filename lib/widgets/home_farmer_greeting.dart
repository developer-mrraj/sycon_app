import 'package:flutter/material.dart';
import '../models/motor_state.dart' show AppLanguage;

/// Floating bottom-left Namaste farmer mascot greeting for the Home screen,
/// matching the DK Kisan King reference (`#first-visit-greeting`).
///
/// - Enters with a springy pop-up animation.
/// - Shows a speech-cloud bubble with close button and speaking indicator.
/// - Animates with a talking bounce while [isSpeaking] is true, and gentle
///   breathing when idle.
/// - Collapses into a 64x64 circular glowing avatar when [isScrolled] is true.
class HomeFarmerGreeting extends StatefulWidget {
  final AppLanguage language;
  final bool isSpeaking;
  final bool isScrolled;
  final VoidCallback onTapFarmer;
  final VoidCallback onClose;

  const HomeFarmerGreeting({
    super.key,
    required this.language,
    required this.isSpeaking,
    required this.isScrolled,
    required this.onTapFarmer,
    required this.onClose,
  });

  static String greetingText(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.marathi:
        return 'नमस्ते! मी तुमची कशी मदत करू शकतो?';
      case AppLanguage.hindi:
        return 'नमस्ते! मैं आपकी क्या मदद कर सकता हूँ?';
      case AppLanguage.english:
        return 'Namaste! How can I help you?';
    }
  }

  static String spokenScript(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.marathi:
        return 'नमस्ते! मी तुमची कशी मदत करू शकतो?';
      case AppLanguage.hindi:
        return 'नमस्ते! मैं आपकी क्या मदद कर सकता हूँ?';
      case AppLanguage.english:
        return 'Namaste! How can I help you?';
    }
  }

  @override
  State<HomeFarmerGreeting> createState() => _HomeFarmerGreetingState();
}

class _HomeFarmerGreetingState extends State<HomeFarmerGreeting>
    with TickerProviderStateMixin {
  late final AnimationController _enterController;
  late final Animation<double> _enterScale;
  late final Animation<double> _enterSlide;

  late final AnimationController _breatheController;
  late final AnimationController _talkController;

  @override
  void initState() {
    super.initState();

    _enterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _enterScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.72, end: 1.04), weight: 70),
      TweenSequenceItem(tween: Tween(begin: 1.04, end: 1.0), weight: 30),
    ]).animate(
      CurvedAnimation(parent: _enterController, curve: Curves.easeOutCubic),
    );
    _enterSlide = Tween<double>(begin: 32, end: 0).animate(
      CurvedAnimation(parent: _enterController, curve: Curves.easeOutCubic),
    );
    _enterController.forward();

    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat(reverse: true);

    _talkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    if (widget.isSpeaking) {
      _talkController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant HomeFarmerGreeting oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isSpeaking != widget.isSpeaking) {
      if (widget.isSpeaking) {
        if (!_talkController.isAnimating) {
          _talkController.repeat(reverse: true);
        }
      } else {
        _talkController.stop();
        _talkController.animateTo(0, duration: const Duration(milliseconds: 140));
      }
    }
  }

  @override
  void dispose() {
    _enterController.dispose();
    _breatheController.dispose();
    _talkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final collapsed = widget.isScrolled;

    return AnimatedBuilder(
      animation: Listenable.merge([
        _enterController,
        _breatheController,
        _talkController,
      ]),
      builder: (context, _) {
        final breatheY = -3.0 * _breatheController.value;
        final talkY = widget.isSpeaking ? -4.0 * _talkController.value : 0.0;
        final talkScale =
            widget.isSpeaking ? 1.0 + (0.04 * _talkController.value) : 1.0;

        return Transform.translate(
          offset: Offset(0, _enterSlide.value),
          child: Transform.scale(
            scale: _enterScale.value,
            alignment: Alignment.bottomLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Speech Cloud Bubble (collapses cleanly without fading to transparent)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  transitionBuilder: (child, anim) => SizeTransition(
                    sizeFactor: anim,
                    axisAlignment: 1.0,
                    child: ScaleTransition(
                      scale: anim,
                      alignment: Alignment.bottomLeft,
                      child: child,
                    ),
                  ),
                  child: collapsed
                      ? const SizedBox.shrink()
                      : Padding(
                          key: const ValueKey('cloud_open'),
                          padding: const EdgeInsets.only(left: 4, bottom: 2),
                          child: SizedBox(
                            width: 210,
                            height: 84,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CustomPaint(
                                  size: const Size(210, 84),
                                  painter: _SpeechCloudPainter(),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      16, 8, 12, 18),
                                  child: Row(
                                    children: [
                                      if (widget.isSpeaking) ...[
                                        _SpeakingWaveDot(
                                          progress: _talkController.value,
                                        ),
                                        const SizedBox(width: 5),
                                      ],
                                      Expanded(
                                        child: Text(
                                          HomeFarmerGreeting.greetingText(
                                              widget.language),
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF0D2B52),
                                            height: 1.2,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      GestureDetector(
                                        onTap: widget.onClose,
                                        child: Container(
                                          width: 20,
                                          height: 20,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFF1F5F9),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.close_rounded,
                                            size: 13,
                                            color: Color(0xFF475569),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),

                // Farmer Mascot Stage (shrinks to 64x64 circular avatar on scroll)
                GestureDetector(
                  onTap: widget.onTapFarmer,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    transitionBuilder: (child, anim) => ScaleTransition(
                      scale: anim,
                      alignment: Alignment.bottomLeft,
                      child: child,
                    ),
                    child: collapsed
                        ? Container(
                            key: const ValueKey('farmer_collapsed'),
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF0099FF),
                                width: 2.0,
                              ),
                              gradient: const RadialGradient(
                                center: Alignment(0, 0.35),
                                colors: [
                                  Color(0xFF0066FF),
                                  Color(0xFF0099FF),
                                  Color(0xFF00E1FF),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF0099FF)
                                      .withValues(alpha: 0.28),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Transform.translate(
                                offset: const Offset(0, 5),
                                child: Image.asset(
                                  'assets/images/farmer_namaste.png',
                                  width: 48,
                                  fit: BoxFit.contain,
                                  alignment: Alignment.topCenter,
                                  gaplessPlayback: true,
                                ),
                              ),
                            ),
                          )
                        : SizedBox(
                            key: const ValueKey('farmer_expanded'),
                            width: 96,
                            height: 108,
                            child: Stack(
                              alignment: Alignment.bottomCenter,
                              clipBehavior: Clip.none,
                              children: [
                                Positioned(
                                  bottom: 2,
                                  child: Container(
                                    width: 86,
                                    height: 86,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          const Color(0xFF0066FF)
                                              .withValues(alpha: 0.48),
                                          const Color(0xFF0099FF)
                                              .withValues(alpha: 0.20),
                                          const Color(0xFF00E1FF)
                                              .withValues(alpha: 0.0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Transform.translate(
                                  offset: Offset(0, breatheY + talkY),
                                  child: Transform.scale(
                                    scale: talkScale,
                                    alignment: Alignment.bottomCenter,
                                    child: Image.asset(
                                      'assets/images/farmer_namaste.png',
                                      width: 88,
                                      fit: BoxFit.contain,
                                      alignment: Alignment.bottomCenter,
                                      gaplessPlayback: true,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SpeakingWaveDot extends StatelessWidget {
  final double progress;

  const _SpeakingWaveDot({required this.progress});

  @override
  Widget build(BuildContext context) {
    final bar1 = 6 + (8 * progress);
    final bar2 = 12 - (6 * progress);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 3,
          height: bar1,
          decoration: BoxDecoration(
            color: const Color(0xFFFF6B00),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 2),
        Container(
          width: 3,
          height: bar2,
          decoration: BoxDecoration(
            color: const Color(0xFF0099FF),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}

class _SpeechCloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 264.0;
    final sy = size.height / 106.0;

    canvas.save();
    canvas.scale(sx, sy);

    final cloudPath = Path()
      ..moveTo(52, 84)
      ..cubicTo(26, 84, 12, 69, 12, 52)
      ..cubicTo(12, 37, 24, 25, 40, 24)
      ..cubicTo(47, 10, 64, 4, 82, 8)
      ..cubicTo(94, 2, 114, 2, 126, 10)
      ..cubicTo(142, 2, 166, 4, 178, 16)
      ..cubicTo(196, 12, 216, 20, 222, 36)
      ..cubicTo(240, 38, 252, 50, 252, 64)
      ..cubicTo(252, 78, 238, 86, 218, 84)
      ..close();

    final fillPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;

    canvas.drawShadow(cloudPath, Colors.black.withValues(alpha: 0.14), 5, false);
    canvas.drawPath(cloudPath, fillPaint);
    canvas.drawPath(cloudPath, strokePaint);

    // Thought bubble dots
    canvas.drawCircle(const Offset(84, 94), 6, fillPaint);
    canvas.drawCircle(
      const Offset(84, 94),
      6,
      strokePaint..strokeWidth = 1.5,
    );
    canvas.drawCircle(const Offset(72, 102), 3.5, fillPaint);
    canvas.drawCircle(const Offset(72, 102), 3.5, strokePaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
