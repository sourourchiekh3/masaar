import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../backend/backend.dart'; // ⬅️ Node API (Dio + JWT)
import '../data/onboarding_answers_service.dart';
import '../data/profiles_service.dart';

import '../core/lang.dart';
import '../core/app_colors.dart';
import '../models/body_info.dart' as body_model;

class BodyInfoPage extends StatefulWidget {
  final Lang lang;
  final body_model.BodyInfo? initial;

  const BodyInfoPage({
    super.key,
    required this.lang,
    this.initial,
  });

  @override
  State<BodyInfoPage> createState() => _BodyInfoPageState();
}

class _BodyInfoPageState extends State<BodyInfoPage> {
  // Default values
  late DateTime _dob =
      widget.initial?.dob ?? DateTime(DateTime.now().year - 24, 1, 1);
  late double _weight = widget.initial?.weightKg ?? 70;
  late double _target = widget.initial?.targetWeightKg ?? 70;
  late double _height = widget.initial?.heightCm ?? 170;

  // Validation bounds
  static const double _minWeight = 30;
  static const double _maxWeight = 400;
  static const double _minHeight = 100;
  static const double _maxHeight = 250;

  // i18n
  Map<String, String> get _ar => {
    'skip': 'تخطي',
    'title': 'أخبرنا المزيد عنك',
    'subtitle': 'بمعرفة بعض التفاصيل، نستطيع إعداد مساعدة مخصّصة لك.',
    'dob': 'تاريخ الميلاد',
    'weight': 'الوزن الحالي',
    'target': 'الوزن المستهدف',
    'height': 'الطول',
    'next': 'التالي',
    'kg': 'كغ',
    'cm': 'سم',
    'save': 'حفظ',
    'cancel': 'إلغاء',
    'enter': 'أدخل القيمة',
    'invalid': 'قيمة غير صالحة',
    'rangeW': 'الوزن يجب أن يكون بين $_minWeight و $_maxWeight',
    'rangeH': 'الطول يجب أن يكون بين $_minHeight و $_maxHeight',
    'exW': 'مثال: 68.0',
    'exT': 'مثال: 60.0',
    'exH': 'مثال: 170',
    'signin_required': 'الرجاء تسجيل الدخول أولاً',
  };

  Map<String, String> get _en => {
    'skip': 'Skip',
    'title': 'Tell us more about you',
    'subtitle': 'With a few details, your coach can tailor better guidance.',
    'dob': 'Date of birth',
    'weight': 'Current weight',
    'target': 'Target weight',
    'height': 'Height',
    'next': 'NEXT',
    'kg': 'kg',
    'cm': 'cm',
    'save': 'Save',
    'cancel': 'Cancel',
    'enter': 'Enter value',
    'invalid': 'Invalid value',
    'rangeW': 'Weight must be between $_minWeight and $_maxWeight',
    'rangeH': 'Height must be between $_minHeight and $_maxHeight',
    'exW': 'e.g. 68.0',
    'exT': 'e.g. 60.0',
    'exH': 'e.g. 170',
    'signin_required': 'Please sign in first',
  };

  Map<String, String> get t => widget.lang.isArabic ? _ar : _en;

  String _fmtDate(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  bool get _isValid =>
      _weight >= _minWeight &&
          _weight <= _maxWeight &&
          _target >= _minWeight &&
          _target <= _maxWeight &&
          _height >= _minHeight &&
          _height <= _maxHeight;

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final mind = DateTime(now.year - 100, 1, 1);
    final maxd = DateTime(now.year - 10, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob.isAfter(maxd) ? maxd : _dob,
      firstDate: mind,
      lastDate: maxd,
      helpText: t['dob'],
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _dob = picked);
  }

  Future<void> _editNumber({
    required String title,
    required double initial,
    required String unit,
    required String hint,
    required double min,
    required double max,
    required ValueChanged<double> onSave,
  }) async {
    final ctrl = TextEditingController(text: initial.toStringAsFixed(1));
    String? error;
    bool touched = false;

    final val = await showDialog<double>(
      context: context,
      builder: (_) => Directionality(
        textDirection: widget.lang.isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: StatefulBuilder(
          builder: (ctx, setS) => AlertDialog(
            title: Text(title),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: ctrl,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9\.,]')),
                  ],
                  onTap: () {
                    if (!touched) {
                      touched = true;
                      ctrl.clear();
                    }
                  },
                  onChanged: (_) {
                    if (error != null) setS(() => error = null);
                  },
                  decoration: InputDecoration(
                    labelText: t['enter'],
                    hintText: hint,
                    suffixText: unit,
                    border: const OutlineInputBorder(),
                    errorText: error,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  unit == t['cm'] ? t['rangeH']! : t['rangeW']!,
                  style: const TextStyle(fontSize: 12, color: AppColors.textLight),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(t['cancel']!),
              ),
              ElevatedButton(
                onPressed: () {
                  final parsed = double.tryParse(ctrl.text.replaceAll(',', '.'));
                  if (parsed == null || parsed < min || parsed > max) {
                    setS(() => error = t['invalid']);
                    return;
                  }
                  Navigator.pop(ctx, parsed);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: Text(t['save']!),
              ),
            ],
          ),
        ),
      ),
    );

    if (val != null) {
      onSave(val);
      setState(() {}); // refresh
    }
  }

  /// ====== SAVE (Node backend) ======
  Future<void> _finishStep() async {
    if (!_isValid) return;

    // ✅ Check session via Node (no Supabase)
    final me = await Backend.me();
    if (me == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t['signin_required']!)),
      );
      return;
    }

    final info = body_model.BodyInfo(
      dob: _dob,
      weightKg: _weight,
      targetWeightKg: _target,
      heightCm: _height,
    );

    try {
      // A) Save JSON inside onboarding_answers.body_info (snake_case)
      await OnboardingAnswersService.upsertPartial(
        bodyInfo: info.toJson(),
      );

      // B) Update profile numeric fields + step (camelCase for profile)
      await ProfilesService.updateProfilePartial(
        heightCm: _height,
        weightKg: _weight,
        onboardingStep: 7, // after body info
      );
    } catch (_) {
      // don't block UX
    }

    if (!mounted) return;
    Navigator.pop<body_model.BodyInfo>(context, info);
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = widget.lang.isArabic;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop<body_model.BodyInfo?>(context, null),
                      child: Text(t['skip']!, style: const TextStyle(color: Color(0xFF6F57D2))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: 0.95,
                          minHeight: 6,
                          backgroundColor: AppColors.grayBorder.withOpacity(.25),
                          valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      tooltip: t['next'],
                      icon: const Icon(Icons.arrow_forward_ios, size: 18, color: Color(0xFF9AA0A6)),
                      onPressed: _isValid ? _finishStep : null,
                    ),
                  ],
                ),
              ),

              // Title
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Column(
                  crossAxisAlignment: isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Text(
                      t['title']!,
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t['subtitle']!,
                      style: const TextStyle(fontSize: 14, color: AppColors.textLight, height: 1.35),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Fields
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  children: [
                    _InfoRow(label: t['dob']!, value: _fmtDate(_dob), onTap: _pickDob),
                    const SizedBox(height: 14),
                    _InfoRow(
                      label: t['weight']!,
                      value: '${_weight.toStringAsFixed(1)} ${t['kg']}',
                      onTap: () => _editNumber(
                        title: t['weight']!,
                        initial: _weight,
                        unit: t['kg']!,
                        hint: t['exW']!,
                        min: _minWeight,
                        max: _maxWeight,
                        onSave: (v) => _weight = v,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _InfoRow(
                      label: t['target']!,
                      value: '${_target.toStringAsFixed(1)} ${t['kg']}',
                      onTap: () => _editNumber(
                        title: t['target']!,
                        initial: _target,
                        unit: t['kg']!,
                        hint: t['exT']!,
                        min: _minWeight,
                        max: _maxWeight,
                        onSave: (v) => _target = v,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _InfoRow(
                      label: t['height']!,
                      value: '${_height.toStringAsFixed(1)} ${t['cm']}',
                      onTap: () => _editNumber(
                        title: t['height']!,
                        initial: _height,
                        unit: t['cm']!,
                        hint: t['exH']!,
                        min: _minHeight,
                        max: _maxHeight,
                        onSave: (v) => _height = v,
                      ),
                    ),
                  ],
                ),
              ),

              // Next
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isValid ? _finishStep : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor: AppColors.grayBorder.withOpacity(.45),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    ),
                    child: Text(
                      t['next']!,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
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
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 1.5,
      shadowColor: Colors.black.withOpacity(.06),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE1E6EE), width: 1.2),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              Text(
                value,
                style: const TextStyle(fontSize: 16, color: AppColors.textDark),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.edit, size: 18, color: AppColors.textLight),
            ],
          ),
        ),
      ),
    );
  }
}
