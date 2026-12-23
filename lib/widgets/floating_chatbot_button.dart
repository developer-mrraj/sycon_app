import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';

/// Persistent floating voice & text chatbot launcher styled for high contrast
/// above the red curved bottom navigation bar across all 5 tabs.
class FloatingChatbotButton extends StatefulWidget {
  final bool isListening;
  final bool isDragging;
  final VoidCallback onTap;

  const FloatingChatbotButton({
    super.key,
    required this.isListening,
    this.isDragging = false,
    required this.onTap,
  });

  @override
  State<FloatingChatbotButton> createState() => _FloatingChatbotButtonState();
}

class _FloatingChatbotButtonState extends State<FloatingChatbotButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool active = widget.isListening || widget.isDragging;

    return Tooltip(
      message: 'Voice Assistant · Drag to move',
      child: AnimatedScale(
        scale: widget.isDragging ? 1.09 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: SizedBox(
          width: 64,
          height: 64,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Delicate expanding ripple ring (clean stroke instead of blurry solid disc)
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) {
                  final t = _pulseController.value;
                  final double ringSize = widget.isListening
                      ? 52.0 + (t * 12.0)
                      : (widget.isDragging ? 58.0 : 52.0 + (t * 10.0));
                  final double alpha = widget.isListening
                      ? 0.45 * (1.0 - t)
                      : (widget.isDragging ? 0.28 : 0.30 * (1.0 - t));
                  return Container(
                    width: ringSize,
                    height: ringSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: (widget.isListening
                                ? AppColors.primary
                                : AppColors.activeGreen)
                            .withValues(alpha: alpha),
                        width: widget.isListening ? 2.0 : 1.4,
                      ),
                    ),
                  );
                },
              ),
              // Main floating orb: sleek dark slate with crisp subtle rim (red when listening)
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: widget.isListening
                        ? const [AppColors.primaryLight, AppColors.primary]
                        : const [Color(0xFF1E293B), Color(0xFF0F172A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: widget.isListening
                        ? Colors.white
                        : Colors.white.withValues(alpha: active ? 0.55 : 0.28),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (widget.isListening
                              ? AppColors.primary
                              : AppColors.darkSlate)
                          .withValues(alpha: widget.isDragging ? 0.40 : 0.28),
                      blurRadius: widget.isDragging ? 18 : 12,
                      offset: Offset(0, widget.isDragging ? 7 : 4),
                    ),
                  ],
                ),
                child: Icon(
                  widget.isListening
                      ? Icons.graphic_eq_rounded
                      : Icons.mic_rounded,
                  color: Colors.white,
                  size: 23,
                ),
              ),
              // Clean AI online sparkle badge
              if (!widget.isListening)
                Positioned(
                  right: 5,
                  top: 5,
                  child: Container(
                    width: 17,
                    height: 17,
                    decoration: BoxDecoration(
                      color: AppColors.activeGreen,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.16),
                          blurRadius: 3,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      size: 8.5,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Wraps [FloatingChatbotButton] in a smooth, velocity-aware draggable overlay
/// with damped spring snap-to-edge physics and a subtle idle floating bob.
class MovableFloatingChatbot extends StatefulWidget {
  final bool isListening;
  final double topInset;
  final double bottomInset;
  final double edgeMargin;
  final VoidCallback onTap;

  const MovableFloatingChatbot({
    super.key,
    required this.isListening,
    required this.topInset,
    required this.bottomInset,
    this.edgeMargin = 10,
    required this.onTap,
  });

  @override
  State<MovableFloatingChatbot> createState() => _MovableFloatingChatbotState();
}

class _MovableFloatingChatbotState extends State<MovableFloatingChatbot>
    with TickerProviderStateMixin {
  static const double _btnSize = 64.0;
  static const SpringDescription _snapSpring = SpringDescription(
    mass: 1.0,
    stiffness: 260.0,
    damping: 22.0,
  );

  late final AnimationController _snapController;
  late final AnimationController _floatController;

  Offset? _position; // Top-left position inside parent bounds
  Offset _animStart = Offset.zero;
  Offset _animTarget = Offset.zero;
  bool _isDragging = false;
  bool _snappedRight = true;

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController.unbounded(vsync: this)
      ..addListener(_onSnapTick);
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
  }

  @override
  void dispose() {
    _snapController.removeListener(_onSnapTick);
    _snapController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  void _onSnapTick() {
    final t = _snapController.value;
    setState(() {
      _position = Offset.lerp(_animStart, _animTarget, t);
    });
  }

  double _minX() => widget.edgeMargin;
  double _maxX(Size bounds) =>
      math.max(widget.edgeMargin, bounds.width - _btnSize - widget.edgeMargin);
  double _minY() => widget.topInset;
  double _maxY(Size bounds) => math.max(
        widget.topInset,
        bounds.height - _btnSize - widget.bottomInset,
      );

  Offset _clamp(Offset pos, Size bounds) {
    return Offset(
      pos.dx.clamp(_minX(), _maxX(bounds)),
      pos.dy.clamp(_minY(), _maxY(bounds)),
    );
  }

  void _onPanStart(DragStartDetails details) {
    _snapController.stop();
    setState(() => _isDragging = true);
    HapticFeedback.selectionClick();
  }

  void _onPanUpdate(DragUpdateDetails details, Size bounds) {
    final current = _position ?? Offset(_maxX(bounds), _maxY(bounds));
    setState(() {
      _position = _clamp(current + details.delta, bounds);
    });
  }

  void _onPanEnd(DragEndDetails details, Size bounds) {
    final current = _position ?? Offset(_maxX(bounds), _maxY(bounds));
    final vx = details.velocity.pixelsPerSecond.dx;
    final vy = details.velocity.pixelsPerSecond.dy;

    final minX = _minX();
    final maxX = _maxX(bounds);
    final midX = (minX + maxX) / 2;

    // Velocity-aware edge choice: a gentle flick switches sides smoothly
    final bool targetRight;
    if (vx > 240) {
      targetRight = true;
    } else if (vx < -240) {
      targetRight = false;
    } else {
      targetRight = current.dx >= midX;
    }

    // Carry a natural slice of vertical flick momentum inside safe bounds
    final projectedY = (current.dy + (vy * 0.14)).clamp(_minY(), _maxY(bounds));
    final target = Offset(targetRight ? maxX : minX, projectedY);

    _animStart = current;
    _animTarget = target;
    _snappedRight = targetRight;
    setState(() => _isDragging = false);

    final dist = (target - current).distance;
    if (dist < 1.0) {
      setState(() => _position = target);
      return;
    }

    final initialVel =
        (details.velocity.pixelsPerSecond.distance / dist).clamp(0.0, 2.5);
    final simulation = SpringSimulation(_snapSpring, 0.0, 1.0, initialVel);
    _snapController.animateWith(simulation);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bounds = Size(constraints.maxWidth, constraints.maxHeight);

        // Initialize at default bottom-right above curved navbar
        final effective = _position == null
            ? Offset(_maxX(bounds), _maxY(bounds))
            : _clamp(_position!, bounds);

        // Keep parked on current edge if window/keyboard resizes while idle
        final Offset restingPos;
        if (!_isDragging && !_snapController.isAnimating && _position != null) {
          restingPos = Offset(
            _snappedRight ? _maxX(bounds) : _minX(),
            effective.dy,
          );
        } else {
          restingPos = effective;
        }

        // Stack has default deferToChild hit testing so outside touches pass through
        return Stack(
          children: [
            AnimatedBuilder(
              animation: _floatController,
              builder: (context, child) {
                final bobY = (_isDragging ||
                        widget.isListening ||
                        _snapController.isAnimating)
                    ? 0.0
                    : math.sin(_floatController.value * 2 * math.pi) * 2.5;
                return Positioned(
                  left: restingPos.dx,
                  top: restingPos.dy + bobY,
                  child: child!,
                );
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onTap,
                onPanStart: _onPanStart,
                onPanUpdate: (d) => _onPanUpdate(d, bounds),
                onPanEnd: (d) => _onPanEnd(d, bounds),
                child: FloatingChatbotButton(
                  isListening: widget.isListening,
                  isDragging: _isDragging,
                  onTap: widget.onTap,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
