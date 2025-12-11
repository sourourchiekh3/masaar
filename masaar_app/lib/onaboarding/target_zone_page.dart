// lib/onaboarding/target_zone_page.dart
import 'package:flutter/material.dart';
import '../backend/backend.dart';                 // ✅ للـ guard (Backend.me)
import '../data/profiles_service.dart';           // ✅
import '../data/onboarding_answers_service.dart'; // ✅ (نشوفو الملف تحت)

import '../core/lang.dart';
import '../core/app_colors.dart';

// 👇 nouveau: update table profiles.onboarding_step
import '../data/profiles_service.dart';

// 👇 nouveau: update table onboarding_answers (zones, etc.)
import '../data/onboarding_answers_service.dart';

/// =======================
///   TUNABLES (Design)
/// =======================
const double kFigureHeightPct = 0.75;
const int kFigureFlex = 6;
const int kPillFlex   = 4;

const double kPillHeight   = 56;
const double kPillMaxWidth = 260;
const double kPillRadius   = 16;
const double kPillFont     = 16;

/// =======================
///   Model
/// =======================
enum Zone { arms, abs, glutes, legs }

class TargetZonePage extends StatefulWidget {
  final Lang lang;
  final bool isMale;
  final Set<Zone>? initialSelection;

  const TargetZonePage({
    super.key,
    required this.lang,
    required this.isMale,
    this.initialSelection,
  });

  @override
  State<TargetZonePage> createState() => _TargetZonePageState();
}

class _TargetZonePageState extends State<TargetZonePage> {
  // Selection
  final Set<Zone> _selected = {};

  // Layout refs
  final GlobalKey _stackKey  = GlobalKey();
  final GlobalKey _figureKey = GlobalKey(); // must be on Image itself
  final Map<Zone, GlobalKey> _pillKeys = {
    Zone.arms: GlobalKey(),
    Zone.abs: GlobalKey(),
    Zone.glutes: GlobalKey(),
    Zone.legs: GlobalKey(),
  };

  // Anchors (in Stack coordinates)
  final Map<Zone, Offset> _startPoints = {}; // on figure
  final Map<Zone, Offset> _endPoints   = {}; // pill edge

  // i18n
  Map<String, String> get _tAr => {
    'title': 'يرجى اختيار المنطقة المستهدفة',
    'full': 'الجسم كامل',
    'arms': 'الذراعان',
    'abs': 'البطن',
    'glutes': 'الأرداف',
    'legs': 'الساقان',
    'next': 'التالي',
    'skip': 'تخطي',
    'signin_required': 'الرجاء تسجيل الدخول أولاً',
  };

  Map<String, String> get _tEn => {
    'title': 'Please choose your target area',
    'full': 'FULL BODY',
    'arms': 'Arms',
    'abs': 'Abs',
    'glutes': 'Glutes',
    'legs': 'Legs',
    'next': 'NEXT',
    'skip': 'Skip',
    'signin_required': 'Please sign in first',
  };

  Map<String, String> get t => widget.lang.isArabic ? _tAr : _tEn;

  @override
  void initState() {
    super.initState();
    if (widget.initialSelection != null) {
      _selected.addAll(widget.initialSelection!);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateAnchors());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateAnchors());
  }

  /// Normalized points (0..1) for 768x1152 images
  Map<Zone, Offset> get _femaleDots => const {
    Zone.arms:   Offset(0.61, 0.47),
    Zone.abs:    Offset(0.52, 0.48),
    Zone.glutes: Offset(0.58, 0.62),
    Zone.legs:   Offset(0.50, 0.85),
  };

  Map<Zone, Offset> get _maleDots => const {
    Zone.arms:   Offset(0.58, 0.34),
    Zone.abs:    Offset(0.53, 0.45),
    Zone.glutes: Offset(0.56, 0.60),
    Zone.legs:   Offset(0.53, 0.85),
  };

  Map<Zone, Offset> get _dots => widget.isMale ? _maleDots : _femaleDots;

  bool get _isFullSelected => Zone.values.every(_selected.contains);

  void _toggleFullBody() {
    setState(() {
      if (_isFullSelected) {
        _selected.clear();
      } else {
        _selected
          ..clear()
          ..addAll(Zone.values);
      }
    });
  }

  void _toggleZone(Zone z) {
    setState(() {
      _selected.contains(z) ? _selected.remove(z) : _selected.add(z);
    });
  }

  /// =======================
  ///   FINISH STEP
  /// =======================
  ///
  /// Quand l'utilisateur clique "NEXT":
  /// 1. on vérifie qu'il est connecté
  /// 2. on sauvegarde les zones sélectionnées dans onboarding_answers.zones
  ///    => table onboarding_answers
  /// 3. on met profiles.onboarding_step = 2
  ///    => pour reprendre le flow plus tard si l'app se ferme
  /// 4. on retourne la sélection au parent (Navigator.pop)
  Future<void> _finishStep() async {
    if (_selected.isEmpty) return;

    // 0) تأكيد أنه logged-in (JWT موجود)
    try {
      await Backend.me(); // GET /api/auth/me → لو 401 يرمي خطأ
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t['signin_required']!)),
      );
      return;
    }

    // 1) حضّر الداتا
    final selectedZones = _selected.map((z) => z.name).toList();

    try {
      // 2) خزّن جزء الإجابات (zones) — يندمج تلقائياً في الباك
      await OnboardingAnswersService.upsertPartial(
        zones: selectedZones,
      );

      // 3) حدّث progress (profiles.onboardingStep = 2)
      await ProfilesService.updateProfilePartial(
        onboardingStep: 2,
      );
    } catch (_) {
      // مانحبسوش UX حتى لو صار خطأ؛ أما تنجم تظهر Toast/Log
    }

    if (!mounted) return;
    Navigator.pop<Set<Zone>>(context, _selected);
  }


  void _updateAnchors() {
    final stackBox  = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final figureBox = _figureKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null || figureBox == null) return;

    // position globale → coordonnées du Stack
    final stackOrigin  = stackBox.localToGlobal(Offset.zero);
    final figureOrigin = figureBox.localToGlobal(Offset.zero);
    final figSize = figureBox.size;

    // centre du corps
    final figureTopLeftInStack = figureOrigin - stackOrigin;
    final figureCenterX = figureTopLeftInStack.dx + figSize.width / 2;

    // points sur la silhouette
    _startPoints.clear();
    for (final z in Zone.values) {
      final p = _dots[z]!;
      final offInFigure = Offset(figSize.width * p.dx, figSize.height * p.dy);
      final inStack = figureTopLeftInStack + offInFigure;
      _startPoints[z] = inStack;
    }

    // points côté pill
    _endPoints.clear();
    for (final z in Zone.values) {
      final pillBox = _pillKeys[z]!.currentContext?.findRenderObject() as RenderBox?;
      if (pillBox == null) continue;

      final pillTopLeftGlobal = pillBox.localToGlobal(Offset.zero);
      final pillTopLeftInStack = pillTopLeftGlobal - stackOrigin;
      final pillSize = pillBox.size;

      final pillCenterX = pillTopLeftInStack.dx + pillSize.width / 2;

      // si le pill est à droite du corps, connecter par le bord gauche
      // sinon par le bord droit
      final anchorX = (pillCenterX > figureCenterX)
          ? pillTopLeftInStack.dx
          : pillTopLeftInStack.dx + pillSize.width;

      final anchorY = pillTopLeftInStack.dy + pillSize.height / 2;

      _endPoints[z] = Offset(anchorX, anchorY);
    }

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = widget.lang.isArabic;
    final style = widget.isMale ? _maleStyle : _femaleStyle;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                child: Row(
                  children: [
                    Text(
                      t['skip']!,
                      style: const TextStyle(color: Color(0xFF6F57D2)),
                    ),
                    const Spacer(),
                    Expanded(
                      flex: 8,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: 0.38,
                          minHeight: 6,
                          backgroundColor:
                          AppColors.grayBorder.withOpacity(.25),
                          valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 18,
                      color: Color(0xFF9AA0A6),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: isRTL ? Alignment.centerRight : Alignment.centerLeft,
                  child: Text(
                    t['title']!,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // main
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    return RepaintBoundary(
                      key: _stackKey,
                      child: Stack(
                        children: [
                          Row(
                            children: isRTL
                                ? <Widget>[_buildFigureArea(), _buildPillsColumn()]
                                : <Widget>[_buildPillsColumn(), _buildFigureArea()],
                          ),
                          Positioned.fill(
                            child: IgnorePointer(
                              ignoring: true,
                              child: CustomPaint(
                                painter: _ArmsAndAbsPainter(
                                  start: _startPoints,
                                  end: _endPoints,
                                  selected: _selected,
                                  isMale: widget.isMale,
                                  armsLen: style.armsLen,
                                  armsMarginToHand: style.armsMarginToHand,
                                  absHLen: style.absHLen,
                                  absVLen: style.absVLen,
                                  absTopHLen: style.absTopHLen,
                                  absTailGap: style.absTailGap,
                                  gluteHLen: style.gluteHLen,
                                  gluteVLen: style.gluteVLen,
                                  gluteTopHLen: style.gluteTopHLen,
                                  gluteTailGap: style.gluteTailGap,
                                  legsHLen: style.legsHLen,
                                  legsVLen: style.legsVLen,
                                  legsTopHLen: style.legsTopHLen,
                                  legsTailGap: style.legsTailGap,
                                  cornerRadius: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // next
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                child: SizedBox(
                  height: 56,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selected.isEmpty ? null : _finishStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor:
                      AppColors.grayBorder.withOpacity(.55),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Text(
                      t['next']!,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFigureArea() {
    final imgPath = widget.isMale
        ? 'assets/onaboarding/male.png'
        : 'assets/onaboarding/female.png';

    return Expanded(
      flex: kFigureFlex,
      child: Center(
        child: FractionallySizedBox(
          heightFactor: kFigureHeightPct,
          child: AspectRatio(
            aspectRatio: 768 / 1152,
            child: FittedBox(
              fit: BoxFit.contain,
              child: Image.asset(
                imgPath,
                key: _figureKey,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPillsColumn() {
    return Expanded(
      flex: kPillFlex,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _fullBodyPill(),
          const SizedBox(height: 16),
          _zonePill(Zone.arms, t['arms']!),
          const SizedBox(height: 16),
          _zonePill(Zone.abs, t['abs']!),
          const SizedBox(height: 16),
          _zonePill(Zone.glutes, t['glutes']!),
          const SizedBox(height: 16),
          _zonePill(Zone.legs, t['legs']!),
        ],
      ),
    );
  }

  Widget _fullBodyPill() {
    final active = _isFullSelected;
    return _Pill(
      label: t['full']!,
      active: active,
      onTap: _toggleFullBody,
    );
  }

  Widget _zonePill(Zone z, String label) {
    final active = _selected.contains(z);
    return _Pill(
      key: _pillKeys[z],
      label: label,
      active: active,
      onTap: () {
        _toggleZone(z);
        WidgetsBinding.instance.addPostFrameCallback((_) => _updateAnchors());
      },
    );
  }
}

/// =======================
///   Pill
/// =======================
class _Pill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _Pill({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color activeBg   = AppColors.primary;
    final Color inactiveBg = Colors.white;
    final Color borderInactive = const Color(0xFFE1E6EE);

    final bg = active ? activeBg : inactiveBg;
    final border = active ? activeBg : borderInactive;
    final textColor = active ? Colors.white : AppColors.textDark;

    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: kPillMaxWidth,
        minHeight: kPillHeight,
      ),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(kPillRadius),
        elevation: active ? 3 : 0,
        shadowColor: activeBg.withOpacity(0.25),
        child: InkWell(
          borderRadius: BorderRadius.circular(kPillRadius),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            height: kPillHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(kPillRadius),
              border: Border.all(color: border, width: 1.2),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: kPillFont,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// =======================
///  Styles (male / female)
/// =======================
class _LineStyle {
  // Arms
  final double armsLen;
  final double armsMarginToHand;

  // Abs
  final double absHLen, absVLen, absTopHLen, absTailGap;

  // Glutes
  final double gluteHLen, gluteVLen, gluteTopHLen, gluteTailGap;

  // Legs
  final double legsHLen, legsVLen, legsTopHLen, legsTailGap;

  const _LineStyle({
    required this.armsLen,
    this.armsMarginToHand = 10,
    required this.absHLen,
    required this.absVLen,
    required this.absTopHLen,
    this.absTailGap = 0,
    required this.gluteHLen,
    required this.gluteVLen,
    required this.gluteTopHLen,
    this.gluteTailGap = 0,
    required this.legsHLen,
    required this.legsVLen,
    required this.legsTopHLen,
    this.legsTailGap = 0,
  });
}

const _femaleStyle = _LineStyle(
  armsLen: 75,
  absHLen: 38,  absVLen: 40,  absTopHLen: 70,
  gluteHLen: 50, gluteVLen: 60, gluteTopHLen: 80,
  legsHLen: 36, legsVLen: 46, legsTopHLen: 45,
);

const _maleStyle = _LineStyle(
  armsLen: 70,
  absHLen: 42,  absVLen: 20,  absTopHLen: 72,
  gluteHLen: 54, gluteVLen: 50, gluteTopHLen: 80,
  legsHLen: 40, legsVLen: 52, legsTopHLen: 40,
);

/// =======================
/// Painter
/// =======================
class _ArmsAndAbsPainter extends CustomPainter {
  final Map<Zone, Offset> start;
  final Map<Zone, Offset> end;
  final Set<Zone> selected;
  final bool isMale;

  final double? armsLen;
  final double armsMarginToHand;

  final double? absHLen,  absVLen,  absTopHLen,  absTailGap;
  final double? gluteHLen,gluteVLen,gluteTopHLen,gluteTailGap;
  final double? legsHLen, legsVLen, legsTopHLen, legsTailGap;

  final double cornerRadius;

  _ArmsAndAbsPainter({
    required this.start,
    required this.end,
    required this.selected,
    required this.isMale,
    this.armsLen,
    this.armsMarginToHand = 10,
    this.absHLen,
    this.absVLen,
    this.absTopHLen,
    this.absTailGap,
    this.gluteHLen,
    this.gluteVLen,
    this.gluteTopHLen,
    this.gluteTailGap,
    this.legsHLen,
    this.legsVLen,
    this.legsTopHLen,
    this.legsTailGap,
    this.cornerRadius = 12,
  });

  double get _armsLenEff     => armsLen     ?? (isMale ? _maleStyle.armsLen     : _femaleStyle.armsLen);

  double get _absHLenEff     => absHLen     ?? (isMale ? _maleStyle.absHLen     : _femaleStyle.absHLen);
  double get _absVLenEff     => absVLen     ?? (isMale ? _maleStyle.absVLen     : _femaleStyle.absVLen);
  double get _absTopHLenEff  => absTopHLen  ?? (isMale ? _maleStyle.absTopHLen  : _femaleStyle.absTopHLen);
  double get _absTailGapEff  => absTailGap  ?? (isMale ? _maleStyle.absTailGap  : _femaleStyle.absTailGap);

  double get _glHLenEff      => gluteHLen   ?? (isMale ? _maleStyle.gluteHLen   : _femaleStyle.gluteHLen);
  double get _glVLenEff      => gluteVLen   ?? (isMale ? _maleStyle.gluteVLen   : _femaleStyle.gluteVLen);
  double get _glTopHLenEff   => gluteTopHLen?? (isMale ? _maleStyle.gluteTopHLen: _femaleStyle.gluteTopHLen);
  double get _glTailGapEff   => gluteTailGap?? (isMale ? _maleStyle.gluteTailGap: _femaleStyle.gluteTailGap);

  double get _lgHLenEff      => legsHLen    ?? (isMale ? _maleStyle.legsHLen    : _femaleStyle.legsHLen);
  double get _lgVLenEff      => legsVLen    ?? (isMale ? _maleStyle.legsVLen    : _femaleStyle.legsVLen);
  double get _lgTopHLenEff   => legsTopHLen ?? (isMale ? _maleStyle.legsTopHLen : _femaleStyle.legsTopHLen);
  double get _lgTailGapEff   => legsTailGap ?? (isMale ? _maleStyle.legsTailGap : _femaleStyle.legsTailGap);

  static const double _lineWBase = 1.6;
  static const double _lineWHi   = 2.4;
  static const double _dotR      = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    _drawArms(canvas, len: _armsLenEff);

    _drawHVHCurved(canvas, size, Zone.abs,
        hLen: _absHLenEff, vLen: _absVLenEff, topHLen: _absTopHLenEff, tailGap: _absTailGapEff);

    _drawHVHCurved(canvas, size, Zone.glutes,
        hLen: _glHLenEff, vLen: _glVLenEff, topHLen: _glTopHLenEff, tailGap: _glTailGapEff);

    _drawHVHCurved(canvas, size, Zone.legs,
        hLen: _lgHLenEff, vLen: _lgVLenEff, topHLen: _lgTopHLenEff, tailGap: _lgTailGapEff);
  }

  void _drawArms(Canvas canvas, {required double len}) {
    final s = start[Zone.arms];
    final e = end[Zone.arms];
    if (s == null || e == null) return;

    final sel = selected.contains(Zone.arms);
    final dir = (s.dx >= e.dx) ? 1.0 : -1.0;

    double targetX = e.dx + dir * len;
    final maxX = s.dx - dir * armsMarginToHand;
    if ((dir > 0 && targetX > maxX) || (dir < 0 && targetX < maxX)) {
      targetX = maxX;
    }

    final p1 = e;
    final p2 = Offset(targetX, e.dy);

    final paint = Paint()
      ..color = sel ? AppColors.primary : Colors.black.withOpacity(0.30)
      ..strokeWidth = sel ? _lineWHi : _lineWBase
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(p1, p2, paint);
    _dot(canvas, p2, sel);
  }

  void _drawHVHCurved(
      Canvas canvas,
      Size size,
      Zone zone, {
        required double hLen,
        required double vLen,
        required double topHLen,
        required double tailGap,
      }) {
    final s = start[zone];
    final e = end[zone];
    if (s == null || e == null) return;

    final sel = selected.contains(zone);
    final dir = (s.dx >= e.dx) ? 1.0 : -1.0;

    // H -> V↑ -> H
    final p1 = e;
    final p2 = Offset(e.dx + dir * hLen, e.dy);
    final topY = (p2.dy - vLen).clamp(0.0, size.height);
    final p3 = Offset(p2.dx, topY);

    double p4x = p3.dx + dir * topHLen;
    final limitFromBody = s.dx - dir * tailGap;
    if (dir > 0 && p4x > limitFromBody) p4x = limitFromBody;
    if (dir < 0 && p4x < limitFromBody) p4x = limitFromBody;
    final p4 = Offset(p4x, p3.dy);

    final paint = Paint()
      ..color = sel ? AppColors.primary : Colors.black.withOpacity(0.30)
      ..strokeWidth = sel ? _lineWHi : _lineWBase
      ..style = PaintingStyle.stroke;

    // coins arrondis avec des beziers
    final path = Path();
    final r = cornerRadius;

    final p2a = _cutTowards(p2, from: p1, dist: r);
    final p2b = _cutTowards(p2, from: p3, dist: r);

    final p3a = _cutTowards(p3, from: p2, dist: r);
    final p3b = _cutTowards(p3, from: p4, dist: r);

    path.moveTo(p1.dx, p1.dy);
    path.lineTo(p2a.dx, p2a.dy);
    path.quadraticBezierTo(p2.dx, p2.dy, p2b.dx, p2b.dy);
    path.lineTo(p3a.dx, p3a.dy);
    path.quadraticBezierTo(p3.dx, p3.dy, p3b.dx, p3b.dy);
    path.lineTo(p4.dx, p4.dy);

    canvas.drawPath(path, paint);
    _dot(canvas, p4, sel);
  }

  Offset _cutTowards(Offset joint, {required Offset from, required double dist}) {
    final v = joint - from;
    final len = v.distance;
    if (len == 0) return joint;
    final t = (dist / len).clamp(0.0, 0.5);
    return joint - v * t;
  }

  void _dot(Canvas canvas, Offset at, bool sel) {
    final fill = Paint()..color = Colors.white;
    final stroke = Paint()
      ..color = sel ? AppColors.primary : Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = sel ? 2.2 : 1.8;
    canvas.drawCircle(at, _dotR, fill);
    canvas.drawCircle(at, _dotR, stroke);
  }

  @override
  bool shouldRepaint(covariant _ArmsAndAbsPainter old) {
    return old.start != start ||
        old.end != end ||
        old.selected != selected ||
        old.isMale != isMale ||
        old.armsLen != armsLen ||
        old.armsMarginToHand != armsMarginToHand ||
        old.absHLen != absHLen ||
        old.absVLen != absVLen ||
        old.absTopHLen != absTopHLen ||
        old.absTailGap != absTailGap ||
        old.gluteHLen != gluteHLen ||
        old.gluteVLen != gluteVLen ||
        old.gluteTopHLen != gluteTopHLen ||
        old.gluteTailGap != gluteTailGap ||
        old.legsHLen != legsHLen ||
        old.legsVLen != legsVLen ||
        old.legsTopHLen != legsTopHLen ||
        old.legsTailGap != legsTailGap ||
        old.cornerRadius != cornerRadius;
  }
}
