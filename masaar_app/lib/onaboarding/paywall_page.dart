// lib/onaboarding/paywall_page.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_paytabs_bridge/BaseBillingShippingInfo.dart';
import 'package:flutter_paytabs_bridge/PaymentSdkConfigurationDetails.dart';
import 'package:flutter_paytabs_bridge/PaymentSdkLocale.dart';
import 'package:flutter_paytabs_bridge/flutter_paytabs_bridge.dart';

import '../core/app_colors.dart';
import '../core/lang.dart';
import '../services/payment_service.dart';
import '../backend/backend.dart';
import '../data/profiles_service.dart';

enum Plan { monthly, threeMonths, sixMonths, yearly }
enum PayMethod { visa, mada, mastercard, applePay }

class PaywallPage extends StatefulWidget {
  final Lang lang;
  final String coachName;
  final String initialWhatsapp;

  const PaywallPage({
    super.key,
    required this.lang,
    this.coachName = 'Chaib',
    this.initialWhatsapp = '+9665XXXXXXXX',
  });

  @override
  State<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends State<PaywallPage> {
  Plan _selectedPlan = Plan.threeMonths;
  PayMethod _method = PayMethod.mada;
  bool _allowWhatsapp = true;
  bool _freeConsultUsed = false;
  bool _loading = false;

  late final TextEditingController _waCtrl =
  TextEditingController(text: widget.initialWhatsapp);

  @override
  void dispose() {
    _waCtrl.dispose();
    super.dispose();
  }

  // ==== i18n ====
  Map<String, String> get _ar => {
    'skip': 'تخطي',
    'title': 'السعر بعد الخصم',
    'subtitle': 'اختر باقتك المفضلة وأكمل عملية الدفع.',
    'plans': 'الباقات',
    'monthly': 'شهريًا',
    '3m': '3 أشهر',
    '6m': '6 أشهر',
    '12m': 'سنة',
    'sar': 'ر.س',
    'p_methods': 'وسيلة الدفع',
    'whats': 'مسموح مراسلتي على واتساب',
    'coach': 'المدرّب',
    'wa_number': 'رقم واتساب',
    'save': 'حفظ',
    'pay': 'ادفع الآن',
    'free_consult': 'استشارة مجانية لأول مرة',
    'choose_type': 'اختر طريقة الاستشارة',
    'voice': 'مكالمة صوتية',
    'video': 'مكالمة فيديو',
    'consult_booked': 'تم حفظ طلب الاستشارة. سنتواصل معك على واتساب.',
    'invalid_wa': 'رجاءً أدخل رقم واتساب صحيح.',
    'enable_wa_for_consult': 'فعّل خيار واتساب وأدخل رقمك لحجز الاستشارة.',
    'login_first': 'الرجاء تسجيل الدخول أولاً.',
    'open_failed': 'تعذّر فتح صفحة الدفع.',
    'init_failed': 'فشل بدء الدفع: ',
  };

  Map<String, String> get _en => {
    'skip': 'Skip',
    'title': 'Price after discount',
    'subtitle': 'Pick your plan and complete the payment.',
    'plans': 'Plans',
    'monthly': 'Monthly',
    '3m': '3 months',
    '6m': '6 months',
    '12m': 'Year',
    'sar': 'SAR',
    'p_methods': 'Payment method',
    'whats': 'Allow contacting me via WhatsApp',
    'coach': 'Coach',
    'wa_number': 'WhatsApp number',
    'save': 'Save',
    'pay': 'Pay now',
    'free_consult': 'One free consultation',
    'choose_type': 'Choose consultation type',
    'voice': 'Voice call',
    'video': 'Video call',
    'consult_booked': 'Request saved. We will reach out on WhatsApp.',
    'invalid_wa': 'Please enter a valid WhatsApp number.',
    'enable_wa_for_consult': 'Enable WhatsApp and enter your number to book the consultation.',
    'login_first': 'Please sign in first.',
    'open_failed': 'Could not open checkout page.',
    'init_failed': 'Payment init failed: ',
  };

  Map<String, String> get t => widget.lang.isArabic ? _ar : _en;
  bool get isRTL => widget.lang.isArabic;

  String priceFor(Plan p) {
    switch (p) {
      case Plan.monthly:
        return '500';
      case Plan.threeMonths:
        return '1,350';
      case Plan.sixMonths:
        return '2,250';
      case Plan.yearly:
        return '3,900';
    }
  }

  String labelFor(Plan p) {
    switch (p) {
      case Plan.monthly:
        return t['monthly']!;
      case Plan.threeMonths:
        return t['3m']!;
      case Plan.sixMonths:
        return t['6m']!;
      case Plan.yearly:
        return t['12m']!;
    }
  }

  String methodLabel(PayMethod m) {
    switch (m) {
      case PayMethod.visa:
        return 'Visa';
      case PayMethod.mada:
        return 'Mada';
      case PayMethod.mastercard:
        return 'MasterCard';
      case PayMethod.applePay:
        return 'Apple Pay';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: _loading ? null : () => Navigator.pop(context, null),
                      child: Text(
                        t['skip']!,
                        style: const TextStyle(color: Color(0xFF6F57D2)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: 0.96,
                          minHeight: 6,
                          backgroundColor: AppColors.grayBorder.withOpacity(.25),
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.lock_outline, size: 18, color: Color(0xFF9AA0A6)),
                  ],
                ),
              ),

              // Title
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Column(
                  crossAxisAlignment: isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Text(
                      t['title']!,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      t['subtitle']!,
                      style: const TextStyle(fontSize: 14, color: AppColors.textLight),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    children: [
                      _SectionTitle(text: t['plans']!),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: Plan.values.map((p) {
                          final active = _selectedPlan == p;
                          return _PlanCard(
                            active: active,
                            title: labelFor(p),
                            price: '${priceFor(p)} ${t['sar']}',
                            onTap: () => setState(() => _selectedPlan = p),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 22),

                      _SectionTitle(text: t['p_methods']!),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: PayMethod.values.map((m) {
                          final active = _method == m;
                          return _MethodChip(
                            label: methodLabel(m),
                            active: active,
                            onTap: () => setState(() => _method = m),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 22),

                      _SectionTitle(text: 'WhatsApp'),
                      const SizedBox(height: 8),
                      _WhatsRow(
                        allow: _allowWhatsapp,
                        onChanged: (v) => setState(() => _allowWhatsapp = v),
                        coach: widget.coachName,
                      ),
                      const SizedBox(height: 10),

                      if (_allowWhatsapp)
                        _TextField(
                          label: t['wa_number']!,
                          controller: _waCtrl,
                          suffix: TextButton(
                            onPressed: () => FocusScope.of(context).unfocus(),
                            child: Text(
                              t['save']!,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(height: 24),

                      _SectionTitle(text: t['free_consult']!),
                      const SizedBox(height: 10),
                      _FreeConsultCard(
                        used: _freeConsultUsed,
                        onTap: _freeConsultUsed ? null : _pickConsultType,
                        lang: widget.lang,
                        chooseTypeLabel: t['choose_type']!,
                        voiceLabel: t['voice']!,
                        videoLabel: t['video']!,
                        onChosen: (type) {
                          setState(() => _freeConsultUsed = true);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(t['consult_booked']!)),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                child: SizedBox(
                  height: 56,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _onPayPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    ),
                    child: _loading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(t['pay']!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onPayPressed() async {
    // ✅ تحقق من الجلسة عبر الـ JWT المخزّن (Backend.me() يقرأه من الـInterceptor)
    final me = await Backend.me();
    if (me == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t['login_first']!)));
      return;
    }

    final planKey = _selectedPlan.name; // "monthly" | "threeMonths" | ...
    final methodKey = _method.name; // "visa" | "mada" | ...

    setState(() => _loading = true);
    try {
      final checkoutUrl = await PaymentService().startCheckout(
        plan: planKey,
        method: methodKey,
        allowWhatsapp: _allowWhatsapp,
        whatsappNumber: _allowWhatsapp ? _waCtrl.text.trim() : '',
        userId: '${me['id']}', // ممكن سيرفرك ما يحتاجها، ينجم يتجاهلها
      );

      final ok = await launchUrl(Uri.parse(checkoutUrl), mode: LaunchMode.externalApplication);
      if (!ok) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t['open_failed']!)));
        return;
      }

      // حفظ الاختيار في الـ backend (profiles أو جدول منفصل)
      try {
        await ProfilesService.savePaywallChoice({
          'plan': planKey,
          'method': methodKey,
          'allow_whatsapp': _allowWhatsapp,
          'whatsapp_number': _waCtrl.text.trim(),
          'free_consult_used': _freeConsultUsed,
        });
      } catch (_) {
        // ما نوقفش اليوزر لو الحفظ فشل
      }

      if (!mounted) return;
      Navigator.pop(context, {
        'plan': planKey,
        'method': methodKey,
        'allowWhatsapp': _allowWhatsapp,
        'whatsappNumber': _waCtrl.text.trim(),
        'freeConsultUsed': _freeConsultUsed,
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${t['init_failed']}$e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _pickConsultType() {
    if (!_allowWhatsapp) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t['enable_wa_for_consult']!)));
      return;
    }
    if (!_isValidSaudiOrIntl(_waCtrl.text.trim())) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t['invalid_wa']!)));
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => Directionality(
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(
                t['choose_type']!,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textDark),
              ),
              const SizedBox(height: 14),
              _BottomAction(
                icon: Icons.call_outlined,
                label: t['voice']!,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _freeConsultUsed = true);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t['consult_booked']!)));
                },
              ),
              const SizedBox(height: 10),
              _BottomAction(
                icon: Icons.videocam_outlined,
                label: t['video']!,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _freeConsultUsed = true);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t['consult_booked']!)));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isValidSaudiOrIntl(String s) {
    final cleaned = s.replaceAll(RegExp(r'\s+'), '');
    final reg = RegExp(r'^(\+9665\d{8}|05\d{8}|5\d{8,9})$');
    return reg.hasMatch(cleaned);
  }
}

// ===== UI pieces (unchanged) =====
class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle({required this.text});
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final bool active;
  final String title;
  final String price;
  final VoidCallback onTap;
  const _PlanCard({required this.active, required this.title, required this.price, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: active ? 6 : 1,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          width: 160,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: active ? AppColors.primary : const Color(0xFFE1E6EE), width: 1.3),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textDark)),
              const SizedBox(height: 6),
              Text(price,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary)),
            ],
          ),
        ),
      ),
    );
  }
}

class _MethodChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _MethodChip({required this.label, required this.active, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: active ? AppColors.primary : const Color(0xFFE1E6EE)),
          boxShadow: [if (active) BoxShadow(color: AppColors.primary.withOpacity(.22), blurRadius: 10)],
        ),
        child: Text(label,
            style: TextStyle(
              color: active ? Colors.white : AppColors.textDark,
              fontWeight: FontWeight.w700,
            )),
      ),
    );
  }
}

class _WhatsRow extends StatelessWidget {
  final bool allow;
  final ValueChanged<bool> onChanged;
  final String coach;
  const _WhatsRow({required this.allow, required this.onChanged, required this.coach});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 1,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Switch(value: allow, activeThumbColor: AppColors.primary, onChanged: onChanged),
            const SizedBox(width: 8),
            Expanded(
              child: Text('WhatsApp • $coach',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textDark)),
            ),
            const FaIcon(FontAwesomeIcons.whatsapp, color: Color(0xFF25D366)),
          ],
        ),
      ),
    );
  }
}

class _TextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final Widget? suffix;
  const _TextField({required this.label, required this.controller, this.suffix});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 1,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: TextField(
          controller: controller,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: label,
            border: InputBorder.none,
            suffixIcon: suffix == null ? null : Padding(padding: const EdgeInsets.only(right: 6), child: suffix),
          ),
        ),
      ),
    );
  }
}

class _FreeConsultCard extends StatelessWidget {
  final bool used;
  final VoidCallback? onTap;
  final Lang lang;
  final String chooseTypeLabel;
  final String voiceLabel;
  final String videoLabel;
  final void Function(String type) onChosen;
  const _FreeConsultCard({
    required this.used,
    required this.onTap,
    required this.lang,
    required this.chooseTypeLabel,
    required this.voiceLabel,
    required this.videoLabel,
    required this.onChosen,
  });
  @override
  Widget build(BuildContext context) {
    final isRTL = lang.isArabic;
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: used ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: used ? const Color(0xFFE1E6EE) : AppColors.primary, width: 1.2),
          ),
          child: Row(
            children: [
              Icon(used ? Icons.verified : Icons.headset_mic_outlined,
                  color: used ? AppColors.primary : AppColors.textDark),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  used
                      ? (isRTL ? 'تم استخدام الاستشارة المجانية' : 'Free consultation already used')
                      : (isRTL ? 'احجز استشارة مجانية (مرة واحدة)' : 'Book your free consultation (once)'),
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textDark),
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textLight),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _BottomAction({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 1,
      borderRadius: BorderRadius.circular(12),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.textDark),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textDark)),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
