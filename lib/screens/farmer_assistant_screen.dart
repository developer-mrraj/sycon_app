import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/motor_state.dart' show AppLanguage;
import '../providers/motor_provider.dart';
import '../widgets/home_farmer_greeting.dart';

enum FarmerPose {
  namaste,
  listening,
  okay,
  done,
  explain,
}

class FarmerAssistantScreen extends StatefulWidget {
  const FarmerAssistantScreen({super.key});

  @override
  State<FarmerAssistantScreen> createState() => _FarmerAssistantScreenState();
}

class _FarmerAssistantScreenState extends State<FarmerAssistantScreen>
    with TickerProviderStateMixin {
  static const Color _darkBlue = Color(0xFF0D2B52);
  static const Color _darkBlueDeep = Color(0xFF07172D);
  static const Color _saffron = Color(0xFFFF6B00);

  FarmerPose _pose = FarmerPose.namaste;
  String _lastHandledReply = '';
  bool _wasListening = false;
  bool _isProcessing = false;

  late final AnimationController _breatheController;
  late final AnimationController _micPulseController;
  late final AnimationController _gestureController;

  @override
  void initState() {
    super.initState();
    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat(reverse: true);

    _micPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _gestureController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    final prov = context.read<MotorProvider>();
    _lastHandledReply = prov.assistantReply;
  }

  void _setPose(FarmerPose nextPose) {
    if (_pose == nextPose) {
      _gestureController.forward(from: 0.0);
      return;
    }
    setState(() => _pose = nextPose);
    _gestureController.forward(from: 0.0);
  }

  @override
  void dispose() {
    _breatheController.dispose();
    _micPulseController.dispose();
    _gestureController.dispose();
    super.dispose();
  }

  String _assetForPose(FarmerPose pose) {
    switch (pose) {
      case FarmerPose.namaste:
        return 'assets/images/farmer_namaste.png';
      case FarmerPose.listening:
        return 'assets/images/farmer_listening.png';
      case FarmerPose.okay:
        return 'assets/images/farmer_okay.png';
      case FarmerPose.done:
        return 'assets/images/farmer_done.png';
      case FarmerPose.explain:
        return 'assets/images/farmer_explain.png';
    }
  }

  String _poseBadgeText(FarmerPose pose, AppLanguage lang) {
    switch (pose) {
      case FarmerPose.namaste:
        return lang == AppLanguage.marathi
            ? 'नमस्ते'
            : (lang == AppLanguage.hindi ? 'नमस्ते' : 'NAMASTE');
      case FarmerPose.listening:
        return lang == AppLanguage.marathi
            ? 'ऐकत आहे...'
            : (lang == AppLanguage.hindi ? 'सुन रहा हूँ...' : 'LISTENING...');
      case FarmerPose.okay:
        return lang == AppLanguage.marathi
            ? 'ठीक आहे • तपासत आहे'
            : (lang == AppLanguage.hindi
                ? 'ठीक है • जांच कर रहा हूँ'
                : 'OKAY • PROCESSING');
      case FarmerPose.done:
        return lang == AppLanguage.marathi
            ? 'झाले!'
            : (lang == AppLanguage.hindi ? 'हो गया!' : 'DONE!');
      case FarmerPose.explain:
        return lang == AppLanguage.marathi
            ? 'अशी माहिती'
            : (lang == AppLanguage.hindi ? 'यह रही जानकारी' : 'LIKE THIS!');
    }
  }

  FarmerPose _classifyReplyPose(String reply, String transcript) {
    final combined = '${transcript.toLowerCase()} ${reply.toLowerCase()}';
    const actionKeywords = [
      'चालू',
      'बंद',
      'सुरू',
      'ऑटो',
      'टायमर',
      'टाइमर',
      'संरक्षण',
      'प्रोटेक्शन',
      'सेट',
      'लावा',
      'लगाओ',
      'start',
      'stop',
      'started',
      'stopped',
      'turned on',
      'turned off',
      'auto',
      'schedule',
      'scheduled',
      'timer',
      'dry run',
      'protection',
      'voltage',
      'ampere',
      'amps',
      'set',
      'done',
      'झाले',
      'हो गया',
    ];
    for (final kw in actionKeywords) {
      if (combined.contains(kw)) return FarmerPose.done;
    }
    return FarmerPose.explain;
  }

  void _syncWithProvider(MotorProvider prov) {
    final isListening = prov.isListening;
    if (isListening && !_wasListening) {
      _wasListening = true;
      _micPulseController.repeat(reverse: true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _setPose(FarmerPose.listening);
      });
    } else if (!isListening && _wasListening) {
      _wasListening = false;
      _micPulseController.stop();
      _micPulseController.reset();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pose == FarmerPose.listening) {
          setState(() => _isProcessing = true);
          _setPose(FarmerPose.okay);
        }
      });
    }

    if (prov.pendingNavigationTab != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).maybePop();
      });
    }

    if (prov.assistantReply.isNotEmpty &&
        prov.assistantReply != _lastHandledReply) {
      _lastHandledReply = prov.assistantReply;
      final nextPose =
          _classifyReplyPose(prov.assistantReply, prov.userTranscript);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _isProcessing = false);
          _setPose(nextPose);
        }
      });
    }
  }

  Future<void> _runCommand(MotorProvider prov, String command) async {
    setState(() => _isProcessing = true);
    _setPose(FarmerPose.okay);
    await prov.sendCommand(command);
    if (!mounted) return;
    setState(() => _isProcessing = false);
    _setPose(_classifyReplyPose(prov.assistantReply, command));
  }

  List<String> _quickCommands(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.marathi:
        return [
          'मोटर चालू करा',
          'मोटर बंद करा',
          'मोटर टायमर लावा',
          'ड्राय रन संरक्षण लावा',
          'व्होल्टेज सेट करा',
          'अँपिअर सेट करा',
          'किती मोटर्स आहेत?',
          'वीज आहे का?',
        ];
      case AppLanguage.hindi:
        return [
          'मोटर चालू करो',
          'मोटर बंद करो',
          'मोटर टाइमर लगाओ',
          'ड्राई रन प्रोटेक्शन सेट करो',
          'वोल्टेज सेट करो',
          'एम्पीयर सेट करो',
          'कितनी मोटर हैं?',
          'बिजली है क्या?',
        ];
      case AppLanguage.english:
        return [
          'Start motor',
          'Stop motor',
          'Schedule motor timer',
          'Set dry run protection',
          'Set voltage limit',
          'Set ampere limit',
          'How many motors?',
          'Check power',
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<MotorProvider>();
    final lang = prov.currentLanguage;
    _syncWithProvider(prov);

    final isListening = prov.isListening;
    final String dialogueText;
    if (isListening) {
      dialogueText = prov.userTranscript.isNotEmpty
          ? '"${prov.userTranscript}"'
          : (lang == AppLanguage.marathi
              ? 'ऐकत आहे... बोला!'
              : (lang == AppLanguage.hindi
                  ? 'सुन रहा हूँ... बोलिए!'
                  : 'Okay! Listening... Tell me your command.'));
    } else if (_isProcessing) {
      dialogueText = lang == AppLanguage.marathi
          ? 'ठीक आहे, तपासत आहे...'
          : (lang == AppLanguage.hindi
              ? 'ठीक है, जांच कर रहा हूँ...'
              : 'Okay, processing your request...');
    } else if (prov.assistantReply.isNotEmpty && _pose != FarmerPose.namaste) {
      dialogueText = prov.assistantReply;
    } else {
      dialogueText = HomeFarmerGreeting.greetingText(lang);
    }

    final quickCmds = _quickCommands(lang);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-Bleed Farm Background
          Image.asset(
            'assets/images/farm_bg.png',
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),

          // Atmospheric Dark-Blue Scrim for legibility
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.35, 0.68, 1.0],
                colors: [
                  _darkBlueDeep.withValues(alpha: 0.72),
                  _darkBlue.withValues(alpha: 0.28),
                  _darkBlueDeep.withValues(alpha: 0.78),
                  _darkBlueDeep.withValues(alpha: 0.94),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      Material(
                        color: Colors.black.withValues(alpha: 0.35),
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          customBorder: const CircleBorder(),
                          child: const SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Unicon Kisan Assistant',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    color: Colors.black45,
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              _poseBadgeText(_pose, lang),
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF38BDF8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          final nextIdx =
                              (lang.index + 1) % AppLanguage.values.length;
                          prov.setLanguage(AppLanguage.values[nextIdx]);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.translate_rounded,
                                  size: 15, color: Colors.white),
                              const SizedBox(width: 5),
                              Text(
                                lang.displayName,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Living Farmer Character Stage
                Expanded(
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Positioned(
                        bottom: 24,
                        child: Container(
                          width: 260,
                          height: 260,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                (isListening
                                        ? _saffron
                                        : const Color(0xFF0099FF))
                                    .withValues(alpha: 0.36),
                                const Color(0xFF00E1FF).withValues(alpha: 0.10),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      AnimatedBuilder(
                        animation: Listenable.merge(
                            [_breatheController, _gestureController]),
                        builder: (context, child) {
                          final breathe = _breatheController.value;
                          final g = Curves.easeOutBack
                              .transform(_gestureController.value);
                          final dy = -3.0 * breathe;
                          double scale = 1.0 + (0.012 * breathe);
                          double angle = 0.0;
                          double dx = 0.0;

                          switch (_pose) {
                            case FarmerPose.namaste:
                              // Respectful bow / dip
                              angle = 0.02 * (1.0 - g);
                              scale *= 0.96 + (0.04 * g);
                            case FarmerPose.listening:
                              // Attentive ear-lean & rhythmic listening pulse
                              angle = -0.032 * (1.0 - g) - (0.022 * breathe);
                              dx = -4.0 * (1.0 - g) - (2.0 * breathe);
                              scale *= 1.0 + (0.02 * breathe);
                            case FarmerPose.okay:
                              // Lively processing tilt
                              angle = -0.025 * (1.0 - g) +
                                  (0.014 * (breathe - 0.5));
                              dx = -3.0 * (1.0 - g);
                            case FarmerPose.done:
                              // Energetic thumbs-up pop
                              scale *= 0.92 + (0.08 * g);
                              angle = 0.02 * (1.0 - g);
                            case FarmerPose.explain:
                              // Welcoming presentation sway
                              dx = 6.0 * (1.0 - g);
                              angle = 0.022 * (breathe - 0.5);
                          }

                          return Transform.translate(
                            offset: Offset(dx, dy),
                            child: Transform.rotate(
                              angle: angle,
                              alignment: Alignment.bottomCenter,
                              child: Transform.scale(
                                scale: scale,
                                alignment: Alignment.bottomCenter,
                                child: child,
                              ),
                            ),
                          );
                        },
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 240),
                          switchInCurve: Curves.easeOutBack,
                          child: Image.asset(
                            _assetForPose(_pose),
                            key: ValueKey(_pose),
                            height: MediaQuery.of(context).size.height * 0.38,
                            fit: BoxFit.contain,
                            gaplessPlayback: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Dialogue Bubble Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (prov.userTranscript.isNotEmpty && !isListening) ...[
                          Text(
                            '"${prov.userTranscript}"',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                        Text(
                          dialogueText,
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _darkBlue,
                            height: 1.35,
                          ),
                        ),
                        if (prov.pendingConfirmation != null && !isListening) ...[
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              OutlinedButton(
                                onPressed: () =>
                                    prov.respondToConfirmation(false),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red.shade700,
                                  side: BorderSide(color: Colors.red.shade300),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  lang == AppLanguage.marathi
                                      ? 'रद्द करा'
                                      : (lang == AppLanguage.hindi
                                          ? 'रद्द करें'
                                          : 'Cancel'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              ElevatedButton(
                                onPressed: () =>
                                    prov.respondToConfirmation(true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF16A34A),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  lang == AppLanguage.marathi
                                      ? 'होय, खात्री करा'
                                      : (lang == AppLanguage.hindi
                                          ? 'हाँ, पुष्टि करें'
                                          : 'Confirm'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Quick Voice Command Chips (high-contrast dark-navy glass pills)
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: quickCmds.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final cmd = quickCmds[idx];
                      return Material(
                        color: _darkBlue.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(999),
                        child: InkWell(
                          onTap: () => _runCommand(prov, cmd),
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.35),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              cmd,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 14),

                // Center Mic Button
                AnimatedBuilder(
                  animation: _micPulseController,
                  builder: (context, child) {
                    final pulse = isListening
                        ? 1.0 + (0.08 * _micPulseController.value)
                        : 1.0;
                    return Transform.scale(scale: pulse, child: child);
                  },
                  child: GestureDetector(
                    onTap: () {
                      _setPose(
                        isListening ? FarmerPose.okay : FarmerPose.listening,
                      );
                      prov.toggleVoiceListening();
                    },
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isListening
                              ? [const Color(0xFFFFB800), _saffron]
                              : [_saffron, const Color(0xFFE05500)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (isListening
                                    ? const Color(0xFFFFB800)
                                    : _saffron)
                                .withValues(alpha: 0.45),
                            blurRadius: isListening ? 24 : 14,
                            spreadRadius: isListening ? 6 : 1,
                          ),
                        ],
                      ),
                      child: Icon(
                        isListening ? Icons.stop_rounded : Icons.mic_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),
                Text(
                  isListening
                      ? (lang == AppLanguage.marathi
                          ? 'थांबवण्यासाठी टॅप करा'
                          : (lang == AppLanguage.hindi
                              ? 'रोकने के लिए टैप करें'
                              : 'Tap to stop listening'))
                      : (lang == AppLanguage.marathi
                          ? 'बोलण्यासाठी माईक दाबा'
                          : (lang == AppLanguage.hindi
                              ? 'बोलने के लिए माइक दबाएं'
                              : 'Tap mic to speak')),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFE2E8F0),
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
