import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _spinCtrl;
  late final AnimationController _progressCtrl;
  int _stepIndex = 0;
  Timer? _timer;

  final List<String> _bootLogs = [
    'INIT   :: SLAB Architecture v3.0',
    'MOUNT  :: PDF Studio Engine (5 Tools)',
    'MOUNT  :: Image Lab Processor',
    'MOUNT  :: QR & Barcode Pro Matrix',
    'VERIFY :: Offline Vault • 100% Lokal',
    'READY  :: Semua utilitas siap pakai',
  ];

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _progressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..forward();

    _timer = Timer.periodic(const Duration(milliseconds: 360), (t) {
      if (!mounted) return;
      if (_stepIndex < _bootLogs.length - 1) {
        setState(() => _stepIndex++);
      } else {
        t.cancel();
      }
    });

    Future.delayed(const Duration(milliseconds: 2700), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 520),
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionsBuilder: (_, anim, __, child) {
            return FadeTransition(
              opacity: CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.97, end: 1.0).animate(
                  CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
                ),
                child: child,
              ),
            );
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _spinCtrl.dispose();
    _progressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SlabColors.canvas,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _spinCtrl,
              builder: (_, __) => CustomPaint(
                painter: _BlueprintBgPainter(progress: _spinCtrl.value),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Corner badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: SlabColors.surface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: SlabColors.hairlineStrong),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: SlabColors.signal,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'OFFLINE WORKSPACE',
                              style: SlabTheme.mono(size: 9.5, weight: FontWeight.w700, letterSpacing: 0.8),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 36),

                      // Animated logo reticle
                      SizedBox(
                        width: 170,
                        height: 170,
                        child: AnimatedBuilder(
                          animation: Listenable.merge([_spinCtrl, _progressCtrl]),
                          builder: (_, __) {
                            return CustomPaint(
                              painter: _ReticleRingPainter(
                                spin: _spinCtrl.value,
                                progress: _progressCtrl.value,
                              ),
                              child: Center(
                                child: Container(
                                  width: 82,
                                  height: 82,
                                  decoration: BoxDecoration(
                                    color: SlabColors.ink,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: SlabColors.ink.withOpacity(0.14),
                                        blurRadius: 24,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      // Geometric S monogram
                                      CustomPaint(
                                        size: const Size(42, 42),
                                        painter: _SlabMonogramPainter(),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 28),

                      Text(
                        'SLAB',
                        style: SlabTheme.heading(
                          size: 38,
                          weight: FontWeight.w800,
                          letterSpacing: 6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Utilitas Offline • v3.0',
                        style: SlabTheme.mono(
                          size: 11.5,
                          color: SlabColors.inkSecondary,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 34),

                      // Progress bar + %
                      AnimatedBuilder(
                        animation: _progressCtrl,
                        builder: (_, __) {
                          final pct = (_progressCtrl.value * 100).round();
                          return Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'MEMUAT MODUL',
                                    style: SlabTheme.mono(size: 9.5, color: SlabColors.inkSecondary),
                                  ),
                                  Text(
                                    '$pct%',
                                    style: SlabTheme.mono(size: 10.5, weight: FontWeight.w800),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Container(
                                height: 8,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: SlabColors.surfaceMuted,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: SlabColors.hairline),
                                ),
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: _progressCtrl.value.clamp(0.04, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: SlabColors.ink,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // Live boot terminal
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: SlabColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: SlabColors.hairline),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(_stepIndex + 1, (i) {
                            final isLast = i == _stepIndex;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                children: [
                                  Text(
                                    isLast ? '▸ ' : '  ',
                                    style: SlabTheme.mono(size: 10, color: SlabColors.signal),
                                  ),
                                  Expanded(
                                    child: Text(
                                      _bootLogs[i],
                                      style: SlabTheme.mono(
                                        size: 9.8,
                                        color: isLast ? SlabColors.ink : SlabColors.inkSecondary,
                                        weight: isLast ? FontWeight.w700 : FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlueprintBgPainter extends CustomPainter {
  final double progress;
  _BlueprintBgPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = SlabColors.hairline.withOpacity(0.45)
      ..strokeWidth = 0.8;

    const step = 36.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Subtle moving scanline
    final scanY = (progress * size.height * 1.4) % size.height;
    final scanPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          SlabColors.signal.withOpacity(0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, scanY - 40, size.width, 80));
    canvas.drawRect(Rect.fromLTWH(0, scanY - 40, size.width, 80), scanPaint);
  }

  @override
  bool shouldRepaint(covariant _BlueprintBgPainter old) => old.progress != progress;
}

class _ReticleRingPainter extends CustomPainter {
  final double spin;
  final double progress;
  _ReticleRingPainter({required this.spin, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Outer dashed ring
    final dashPaint = Paint()
      ..color = SlabColors.hairlineStrong.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const rOuter = 78.0;
    const count = 24;
    for (int i = 0; i < count; i++) {
      final a = (i / count) * math.pi * 2 + spin * math.pi * 2;
      final p1 = Offset(center.dx + math.cos(a) * (rOuter - 4), center.dy + math.sin(a) * (rOuter - 4));
      final p2 = Offset(center.dx + math.cos(a) * (rOuter + 4), center.dy + math.sin(a) * (rOuter + 4));
      canvas.drawLine(p1, p2, dashPaint);
    }

    // Progress arc
    final arcPaint = Paint()
      ..color = SlabColors.signal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 64),
      -math.pi / 2,
      progress * math.pi * 2,
      false,
      arcPaint,
    );

    // Rotating subtle inner ring
    final innerPaint = Paint()
      ..color = SlabColors.ink.withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 55),
      -spin * math.pi * 2,
      math.pi * 1.1,
      false,
      innerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ReticleRingPainter old) =>
      old.spin != spin || old.progress != progress;
}

class _SlabMonogramPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = SlabColors.surface
      ..style = PaintingStyle.fill;
    final h = size.height / 5;
    final r = const Radius.circular(3);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(4, 2, size.width - 8, h * 0.9), r), p);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(4, h * 1.8, size.width - 18, h * 0.9), r), p);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(14, h * 2.75, size.width - 18, h * 0.9), r), p);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(4, h * 3.7, size.width - 8, h * 0.9), r), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
