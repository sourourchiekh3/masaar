import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_colors.dart';
import 'core/app_state.dart';
import 'core/lang.dart';

import 'welcome_home.dart';
import 'onaboarding/gender_page.dart';

class BootSplash extends StatefulWidget {
  const BootSplash({super.key});
  @override
  State<BootSplash> createState() => _BootSplashState();
}

class _BootSplashState extends State<BootSplash> with WidgetsBindingObserver {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // precacheImage يحتاج MediaQuery => نعملوه هنا بدل initState
    if (!_started) {
      _started = true;
      _start();
    }
  }

  Future<void> _start() async {
    await precacheImage(const AssetImage('assets/logo.png'), context);
    await Future.delayed(const Duration(milliseconds: 900));

    final app = context.read<AppState>();
    await app.bootstrap();

    if (!mounted) return;
    final bool done = app.onboardingDone;

    // نأجل النفيغايشن بعد الفريم باش ما يصير حتى لخبطة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
               const WelcomeHome()

        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedTrackBackground(),
          _CenterLogoWithEKG(),
        ],
      ),
    );
  }
}

/// ======= UI below unchanged (يمكنك تركه كما هو) =======
class _CenterLogoWithEKG extends StatelessWidget {
  const _CenterLogoWithEKG();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Image(
            image: AssetImage('assets/logo.png'),
            height: 260,
            fit: BoxFit.contain,
          ),
          SizedBox(height: 24),
          SizedBox(width: 320, height: 48, child: AnimatedEKG()),
        ],
      ),
    );
  }
}

class AnimatedTrackBackground extends StatefulWidget {
  const AnimatedTrackBackground({super.key});
  @override
  State<AnimatedTrackBackground> createState() => _AnimatedTrackBackgroundState();
}

class _AnimatedTrackBackgroundState extends State<AnimatedTrackBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _a;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
    _a = CurvedAnimation(parent: _c, curve: Curves.linear);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _a,
      builder: (context, _) => CustomPaint(painter: _TrackPainter(_a.value)),
    );
  }
}

class _TrackPainter extends CustomPainter {
  final double progress;
  _TrackPainter(this.progress);

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = AppColors.background);

    canvas.save();
    canvas.translate(s.width / 2, s.height / 2);
    canvas.rotate(-0.30);
    final band1 = Paint()..color = AppColors.primaryLight.withOpacity(.22);
    final band2 = Paint()..color = AppColors.grayBorder.withOpacity(.55);

    final r1 = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(0, -s.height * 0.35), width: s.width * 1.6, height: s.height * 0.18),
      const Radius.circular(60),
    );
    final r2 = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(-s.width * 0.1, s.height * 0.45), width: s.width * 1.6, height: s.height * 0.16),
      const Radius.circular(60),
    );
    canvas.drawRRect(r1, band1);
    canvas.drawRRect(r2, band2);

    final line = Paint()
      ..color = Colors.white.withOpacity(.28)
      ..strokeWidth = 2;
    const spacing = 140.0;
    final offsetY = (progress * spacing) % spacing;
    for (double y = -s.height; y < s.height; y += spacing) {
      canvas.drawLine(Offset(-s.width, y + offsetY), Offset(s.width, y + offsetY), line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TrackPainter old) => old.progress != progress;
}

class AnimatedEKG extends StatefulWidget {
  const AnimatedEKG({super.key});
  @override
  State<AnimatedEKG> createState() => _AnimatedEKGState();
}

class _AnimatedEKGState extends State<AnimatedEKG> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => CustomPaint(painter: _EKGPainter(_c.value)),
    );
  }
}

class _EKGPainter extends CustomPainter {
  final double phase;
  _EKGPainter(this.phase);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final back = Paint()
      ..color = AppColors.primaryLight.withOpacity(.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    final baseY = size.height * 0.6;
    final amp = size.height * 0.5;
    const period = 140.0;
    final shift = -phase * period;

    final path = Path();
    bool firstPoint = true;

    double x = -period + shift;
    while (x < size.width + period) {
      final p0 = Offset(x, baseY);
      final p1 = Offset(x + period * 0.15, baseY);
      final p2 = Offset(x + period * 0.22, baseY - amp * 0.20);
      final p3 = Offset(x + period * 0.28, baseY + amp * 0.55);
      final p4 = Offset(x + period * 0.34, baseY - amp * 1.00);
      final p5 = Offset(x + period * 0.44, baseY + amp * 0.45);
      final p6 = Offset(x + period * 0.60, baseY);
      final p7 = Offset(x + period, baseY);

      if (firstPoint) {
        path.moveTo(p0.dx, p0.dy);
        firstPoint = false;
      } else {
        path.lineTo(p0.dx, p0.dy);
      }
      path
        ..lineTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..lineTo(p3.dx, p3.dy)
        ..lineTo(p4.dx, p4.dy)
        ..lineTo(p5.dx, p5.dy)
        ..lineTo(p6.dx, p6.dy)
        ..lineTo(p7.dx, p7.dy);

      x += period;
    }

    canvas.drawPath(path, back);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(_EKGPainter old) => old.phase != phase;
}
