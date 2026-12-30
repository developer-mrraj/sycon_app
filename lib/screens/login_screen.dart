import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'main_scaffold.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  late final AnimationController _waveController;
  late final AnimationController _floatController;
  late final AnimationController _introController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat(reverse: true);
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  void _loginToDashboard() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => const MainScaffold(),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  void _showOtpSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            14,
            24,
            MediaQuery.of(ctx).viewInsets.bottom + 28,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Login with OTP',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Demo authentication code sent to your registered mobile number +91 98*** **420',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.slateText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: ['5', '8', '2', '9']
                    .map(
                      (digit) => Container(
                        width: 50,
                        height: 54,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primary,
                            width: 2,
                          ),
                          color: AppColors.primaryFixed.withValues(alpha: 0.35),
                        ),
                        child: Center(
                          child: Text(
                            digit,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _loginToDashboard();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size.fromHeight(44),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Verify & Continue',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showForgotHint() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.darkSlate,
        content: Text('Demo mode: Tap Login or Login with OTP to continue.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _waveController.dispose();
    _floatController.dispose();
    _introController.dispose();
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Soft animated bottom decorative wave anchored to true screen bottom edge
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _waveController,
                  builder: (_, _) => CustomPaint(
                    size: Size(double.infinity, 76 + bottomInset),
                    painter: _BottomWavePainter(phase: _waveController.value),
                  ),
                ),
              ),
            ),

            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: screenHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 1. Animated Gradient & Waved Hero Header (no background photo)
                        SizedBox(
                          height: (screenHeight * 0.35).clamp(245.0, 315.0),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              const DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFFB91C1C),
                                      Color(0xFFD91D24),
                                      Color(0xFF991B1B),
                                    ],
                                  ),
                                ),
                              ),
                              // Floating translucent circles & rings inside hero header
                              IgnorePointer(
                                child: RepaintBoundary(
                                  child: AnimatedBuilder(
                                    animation: _floatController,
                                    builder: (_, _) {
                                      final t = _floatController.value;
                                      return Stack(
                                        children: [
                                          Positioned(
                                            left: -24 + t * 14,
                                            top: 22 + t * 10,
                                            child: Container(
                                              width: 110,
                                              height: 110,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.white
                                                    .withValues(alpha: 0.08),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            right: 18 - t * 12,
                                            top: 34 - t * 8,
                                            child: Container(
                                              width: 66,
                                              height: 66,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.16),
                                                  width: 2,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            right: 84 + t * 10,
                                            bottom: 52 + t * 8,
                                            child: Container(
                                              width: 26,
                                              height: 26,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.white
                                                    .withValues(alpha: 0.12),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            left: 56 - t * 8,
                                            bottom: 62 - t * 6,
                                            child: Container(
                                              width: 18,
                                              height: 18,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.22),
                                                  width: 1.5,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ),
                              SafeArea(
                                bottom: false,
                                child: FadeTransition(
                                  opacity: _introController,
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(20, 18, 20, 0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withValues(alpha: 0.18),
                                                blurRadius: 16,
                                                offset: const Offset(0, 6),
                                              ),
                                            ],
                                          ),
                                          child: Image.asset(
                                            'assets/images/unicon-agro-logo.png',
                                            width: 92,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        const Text(
                                          'UNICON AGRO CONTROLS',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 0.8,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        const Text(
                                          'Smart Motor Control & Monitoring',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFFFFE4E6),
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          'Powering Agriculture, Simplifying Control',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white
                                                .withValues(alpha: 0.85),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: -1,
                                child: AnimatedBuilder(
                                  animation: _waveController,
                                  builder: (_, _) => CustomPaint(
                                    size: const Size(double.infinity, 48),
                                    painter: _HeroWavePainter(
                                      phase: _waveController.value,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 2. Login Form Body (compact mobile proportions — fits without cut-off)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(22, 6, 22, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'Welcome Back',
                                style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.4,
                                  color: AppColors.onSurface,
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'Login to access your farm and motor controls',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.slateText,
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Mobile / Email Input
                              TextField(
                                controller: _identifierController,
                                keyboardType: TextInputType.emailAddress,
                                style: const TextStyle(fontSize: 13.5),
                                decoration: InputDecoration(
                                  isDense: true,
                                  prefixIcon: const Icon(
                                    Icons.person_outline_rounded,
                                    size: 20,
                                    color: AppColors.mutedSlate,
                                  ),
                                  hintText: 'Mobile Number / Email',
                                  hintStyle: const TextStyle(
                                    fontSize: 13.5,
                                    color: AppColors.mutedSlate,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 12),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                        color: AppColors.outlineVariant),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                        color: AppColors.primary, width: 1.5),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 11),

                              // Password Input
                              TextField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                style: const TextStyle(fontSize: 13.5),
                                decoration: InputDecoration(
                                  isDense: true,
                                  prefixIcon: const Icon(
                                    Icons.lock_outline_rounded,
                                    size: 20,
                                    color: AppColors.mutedSlate,
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(() =>
                                        _obscurePassword = !_obscurePassword),
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      size: 20,
                                      color: _obscurePassword
                                          ? AppColors.mutedSlate
                                          : AppColors.primary,
                                    ),
                                  ),
                                  hintText: 'Password',
                                  hintStyle: const TextStyle(
                                    fontSize: 13.5,
                                    color: AppColors.mutedSlate,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 12),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                        color: AppColors.outlineVariant),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                        color: AppColors.primary, width: 1.5),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),

                              // Forgot Password
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _showForgotHint,
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4, vertical: 4),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text(
                                    'Forgot Password?',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Primary Red Login Button (compact 44px height)
                              SizedBox(
                                height: 44,
                                child: ElevatedButton(
                                  onPressed: _loginToDashboard,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    elevation: 1,
                                    shadowColor: AppColors.primary
                                        .withValues(alpha: 0.3),
                                    padding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Login',
                                        style: TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                      SizedBox(width: 6),
                                      Icon(Icons.arrow_forward_rounded,
                                          size: 18),
                                    ],
                                  ),
                                ),
                              ),

                              // OR Divider
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 11),
                                child: Row(
                                  children: [
                                    Expanded(
                                        child: Divider(
                                            color: AppColors.borderLight)),
                                    Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 10),
                                      child: Text(
                                        'OR',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.mutedSlate,
                                          letterSpacing: 0.7,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                        child: Divider(
                                            color: AppColors.borderLight)),
                                  ],
                                ),
                              ),

                              // Secondary Outlined OTP Button (compact 44px height)
                              SizedBox(
                                height: 44,
                                child: OutlinedButton.icon(
                                  onPressed: _showOtpSheet,
                                  icon: const Icon(Icons.smartphone_rounded,
                                      size: 18),
                                  label: const Text(
                                    'Login with OTP',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    backgroundColor: Colors.white,
                                    side: const BorderSide(
                                        color: AppColors.primary, width: 1.4),
                                    padding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Intentional footer tucked cleanly over the bottom wave
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, 8, 20, 14 + bottomInset),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'UNICON AGRO CONTROLS',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                              color: AppColors.primary.withValues(alpha: 0.72),
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Universal Controls · Sangli, Maharashtra',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.slateText,
                            ),
                          ),
                        ],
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
}

class _HeroWavePainter extends CustomPainter {
  final double phase;
  const _HeroWavePainter({this.phase = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = phase * 2 * math.pi;

    final backWave = Path()..moveTo(0, h);
    for (double x = 0; x <= w; x += 6) {
      final y = h * 0.42 + math.sin((x / w) * 2.0 * math.pi + p) * 10;
      backWave.lineTo(x, y);
    }
    backWave
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      backWave,
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );

    final frontWave = Path()..moveTo(0, h);
    for (double x = 0; x <= w; x += 6) {
      final y = h * 0.60 + math.sin((x / w) * 2.0 * math.pi + p + 1.6) * 8;
      frontWave.lineTo(x, y);
    }
    frontWave
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(frontWave, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _HeroWavePainter oldDelegate) =>
      oldDelegate.phase != phase;
}

class _BottomWavePainter extends CustomPainter {
  final double phase;
  const _BottomWavePainter({this.phase = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = phase * 2 * math.pi;

    final p1 = Path()..moveTo(0, h);
    for (double x = 0; x <= w; x += 6) {
      final y = h * 0.38 + math.sin((x / w) * 1.8 * math.pi + p) * 10;
      p1.lineTo(x, y);
    }
    p1
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      p1,
      Paint()..color = const Color(0xFFFECACA).withValues(alpha: 0.55),
    );

    final p2 = Path()..moveTo(0, h);
    for (double x = 0; x <= w; x += 6) {
      final y = h * 0.58 + math.sin((x / w) * 2.2 * math.pi + p + 2.0) * 8;
      p2.lineTo(x, y);
    }
    p2
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      p2,
      Paint()..color = const Color(0xFFFEE2E2).withValues(alpha: 0.78),
    );
  }

  @override
  bool shouldRepaint(covariant _BottomWavePainter oldDelegate) =>
      oldDelegate.phase != phase;
}
