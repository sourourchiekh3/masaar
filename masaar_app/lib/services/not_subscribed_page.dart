// lib/services/not_subscribed_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/app_state.dart';
import '../core/lang.dart';
import '../onaboarding/paywall_page.dart';

class NotSubscribedPage extends StatelessWidget {
  const NotSubscribedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final lang = app.lang;
    final isAr = lang == Lang.ar;

    final title = isAr ? 'الاشتراك مطلوب' : 'Subscription required';
    final desc = isAr
        ? 'لم تقم بالاشتراك بعد. الرجاء اختيار باقة وإكمال الدفع للحصول على خطتك الخاصة.'
        : 'You are not subscribed yet. Please choose a plan and complete the payment to get your personal program.';
    final btn = isAr ? 'الانتقال إلى صفحة الدفع' : 'Go to payment page';

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          title: Text(
            title,
            style: const TextStyle(color: AppColors.textDark),
          ),
          iconTheme: const IconThemeData(color: AppColors.textDark),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment:
            isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                desc,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textLight,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () async {
                    // 👉 ouvre la page de paiement (PaywallPage)
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PaywallPage(lang: lang),
                      ),
                    );
                  },
                  child: Text(
                    btn,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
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
