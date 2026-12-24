import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Visual playback phase for the 4-clip motor video state machine.
enum MotorVisualPhase {
  off,
  starting,
  running,
  stopping,
}

/// Self-managed wrapper around [MotorVideoStage] that automatically plays the
/// `motor_on` / `farmer_stops` transition clips whenever [isRunning] changes.
class AutoMotorVideoStage extends StatefulWidget {
  final bool isRunning;

  const AutoMotorVideoStage({
    super.key,
    required this.isRunning,
  });

  @override
  State<AutoMotorVideoStage> createState() => _AutoMotorVideoStageState();
}

class _AutoMotorVideoStageState extends State<AutoMotorVideoStage> {
  late MotorVisualPhase _phase;

  @override
  void initState() {
    super.initState();
    _phase =
        widget.isRunning ? MotorVisualPhase.running : MotorVisualPhase.off;
  }

  @override
  void didUpdateWidget(covariant AutoMotorVideoStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isRunning != widget.isRunning) {
      setState(() {
        _phase = widget.isRunning
            ? MotorVisualPhase.starting
            : MotorVisualPhase.stopping;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MotorVideoStage(
      phase: _phase,
      onTransitionComplete: (completed) {
        if (!mounted) return;
        setState(() {
          if (completed == MotorVisualPhase.starting) {
            _phase = widget.isRunning
                ? MotorVisualPhase.running
                : MotorVisualPhase.off;
          } else if (completed == MotorVisualPhase.stopping) {
            _phase = widget.isRunning
                ? MotorVisualPhase.running
                : MotorVisualPhase.off;
          }
        });
      },
    );
  }
}

/// Live 16:9 animated farm motor video stage matching the DK Kisan King reference.
///
/// Crossfades between 4 preloaded MP4 clips:
/// - [MotorVisualPhase.off]: `motor_off-45ad4c.mp4` (looping)
/// - [MotorVisualPhase.starting]: `motor_on-6979cb.mp4` (plays once -> [onTransitionComplete])
/// - [MotorVisualPhase.running]: `motor_running-1c0473.mp4` (looping)
/// - [MotorVisualPhase.stopping]: `farmer_stops-6c9743.mp4` (plays once -> [onTransitionComplete])
class MotorVideoStage extends StatefulWidget {
  final MotorVisualPhase phase;
  final ValueChanged<MotorVisualPhase>? onTransitionComplete;

  const MotorVideoStage({
    super.key,
    required this.phase,
    this.onTransitionComplete,
  });

  @override
  State<MotorVideoStage> createState() => _MotorVideoStageState();
}

class _MotorVideoStageState extends State<MotorVideoStage> {
  static const _assetPaths = <MotorVisualPhase, String>{
    MotorVisualPhase.off: 'assets/videos/motor_off-45ad4c.mp4',
    MotorVisualPhase.starting: 'assets/videos/motor_on-6979cb.mp4',
    MotorVisualPhase.running: 'assets/videos/motor_running-1c0473.mp4',
    MotorVisualPhase.stopping: 'assets/videos/farmer_stops-6c9743.mp4',
  };

  final Map<MotorVisualPhase, VideoPlayerController> _controllers = {};
  final Map<MotorVisualPhase, bool> _ready = {};
  bool _completionFiredForCurrentPhase = false;

  @override
  void initState() {
    super.initState();
    _initAllVideos();
  }

  Future<void> _initAllVideos() async {
    for (final entry in _assetPaths.entries) {
      final phase = entry.key;
      final controller = VideoPlayerController.asset(entry.value);
      _controllers[phase] = controller;
      _ready[phase] = false;

      try {
        await controller.initialize();
        await controller.setVolume(0.0);
        final shouldLoop =
            phase == MotorVisualPhase.off || phase == MotorVisualPhase.running;
        await controller.setLooping(shouldLoop);

        if (!shouldLoop) {
          controller.addListener(() => _checkTransitionEnd(phase, controller));
        }

        if (!mounted) return;
        setState(() {
          _ready[phase] = true;
        });

        if (phase == widget.phase) {
          await controller.seekTo(Duration.zero);
          await controller.play();
        }
      } catch (_) {
        if (mounted) {
          setState(() {
            _ready[phase] = false;
          });
        }
      }
    }
  }

  void _checkTransitionEnd(
    MotorVisualPhase phase,
    VideoPlayerController controller,
  ) {
    if (!mounted || widget.phase != phase || _completionFiredForCurrentPhase) {
      return;
    }
    final value = controller.value;
    if (!value.isInitialized || value.duration == Duration.zero) return;
    if (!value.isPlaying && value.position >= value.duration - const Duration(milliseconds: 120)) {
      _completionFiredForCurrentPhase = true;
      widget.onTransitionComplete?.call(phase);
    }
  }

  @override
  void didUpdateWidget(covariant MotorVideoStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.phase != widget.phase) {
      _completionFiredForCurrentPhase = false;
      _activatePhase(widget.phase);
    }
  }

  Future<void> _activatePhase(MotorVisualPhase activePhase) async {
    for (final entry in _controllers.entries) {
      final phase = entry.key;
      final controller = entry.value;
      if (_ready[phase] != true) continue;

      if (phase == activePhase) {
        await controller.seekTo(Duration.zero);
        await controller.play();
      } else {
        await controller.pause();
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeController = _controllers[widget.phase];
    final isActiveReady = _ready[widget.phase] == true && activeController != null;

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0D2B52),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (!isActiveReady)
              const Center(
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white70,
                  ),
                ),
              ),
            for (final phase in MotorVisualPhase.values)
              if (_ready[phase] == true && _controllers[phase] != null)
                IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: widget.phase == phase ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: SizedBox.expand(
                      child: FittedBox(
                        fit: BoxFit.cover,
                        child: SizedBox(
                          width: _controllers[phase]!.value.size.width > 0
                              ? _controllers[phase]!.value.size.width
                              : 1280,
                          height: _controllers[phase]!.value.size.height > 0
                              ? _controllers[phase]!.value.size.height
                              : 720,
                          child: VideoPlayer(_controllers[phase]!),
                        ),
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
