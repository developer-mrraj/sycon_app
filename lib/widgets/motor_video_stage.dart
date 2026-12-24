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

  VideoPlayerController? _controller;
  MotorVisualPhase? _loadedPhase;
  bool _isReady = false;
  bool _completionFiredForCurrentPhase = false;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    _loadPhase(widget.phase);
  }

  Future<void> _loadPhase(MotorVisualPhase phase) async {
    final gen = ++_loadGeneration;
    _completionFiredForCurrentPhase = false;

    final old = _controller;
    _controller = null;
    _loadedPhase = null;
    if (mounted) {
      setState(() => _isReady = false);
    }
    await old?.dispose();
    if (!mounted || gen != _loadGeneration) return;

    final asset = _assetPaths[phase]!;
    final controller = VideoPlayerController.asset(
      asset,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _controller = controller;
    _loadedPhase = phase;

    try {
      await controller.initialize();
      if (!mounted || gen != _loadGeneration) {
        await controller.dispose();
        return;
      }
      await controller.setVolume(0.0);
      final shouldLoop =
          phase == MotorVisualPhase.off || phase == MotorVisualPhase.running;
      await controller.setLooping(shouldLoop);

      if (!shouldLoop) {
        controller.addListener(() => _checkTransitionEnd(phase, controller));
        Future.delayed(const Duration(seconds: 6), () {
          if (!mounted || gen != _loadGeneration) return;
          if (!_completionFiredForCurrentPhase && widget.phase == phase) {
            _completionFiredForCurrentPhase = true;
            widget.onTransitionComplete?.call(phase);
          }
        });
      }

      await controller.seekTo(Duration.zero);
      await controller.play();
      if (!mounted || gen != _loadGeneration) return;
      setState(() => _isReady = true);
    } catch (_) {
      if (!mounted || gen != _loadGeneration) return;
      setState(() => _isReady = false);
      if (phase == MotorVisualPhase.starting ||
          phase == MotorVisualPhase.stopping) {
        widget.onTransitionComplete?.call(phase);
      }
    }
  }

  void _checkTransitionEnd(
    MotorVisualPhase phase,
    VideoPlayerController controller,
  ) {
    if (!mounted ||
        _loadedPhase != phase ||
        widget.phase != phase ||
        _completionFiredForCurrentPhase) {
      return;
    }
    final value = controller.value;
    if (!value.isInitialized || value.duration == Duration.zero) return;
    if (!value.isPlaying &&
        value.position >= value.duration - const Duration(milliseconds: 150)) {
      _completionFiredForCurrentPhase = true;
      widget.onTransitionComplete?.call(phase);
    }
  }

  @override
  void didUpdateWidget(covariant MotorVideoStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.phase != widget.phase) {
      _loadPhase(widget.phase);
    }
  }

  @override
  void dispose() {
    _loadGeneration++;
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final showVideo = _isReady && controller != null;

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
            if (!showVideo)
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
            if (showVideo)
              IgnorePointer(
                child: SizedBox.expand(
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: controller.value.size.width > 0
                          ? controller.value.size.width
                          : 1280,
                      height: controller.value.size.height > 0
                          ? controller.value.size.height
                          : 720,
                      child: VideoPlayer(controller),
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
