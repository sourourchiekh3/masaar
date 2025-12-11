import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Lang { ar, en }

class AppLang {
  static final notifier = ValueNotifier<Lang>(Lang.ar);

  static Locale get locale =>
      notifier.value == Lang.ar ? const Locale('ar') : const Locale('en');

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString('lang') ?? 'ar';
    notifier.value = code == 'en' ? Lang.en : Lang.ar;
  }

  static Future<void> set(Lang lang) async {
    notifier.value = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', lang == Lang.en ? 'en' : 'ar');
  }
}

/// i18n helper
class S {
  static String t(String k) {
    final isAr = AppLang.notifier.value == Lang.ar;
    final m = isAr ? _ar : _en;
    return m[k] ?? k;
  }

  // format: S.tf('day_n', {'n':'3'})
  static String tf(String k, Map<String, String> vars) {
    var s = t(k);
    vars.forEach((key, value) {
      s = s.replaceAll('{$key}', value);
    });
    return s;
  }

  // ---------- AR ----------
  static const _ar = {
    'app_name': 'مسار العافية',
    'board_sub': 'لوحة المدرّب / الإدارة',
    'welcome_hint': 'مرحبًا! انطلق من الأدوات بالأسفل',

    'catalog_title': 'الكتالوج', 'catalog_sub': 'وجبات وتمارين',
    'plans_title': 'الخطط', 'plans_sub': 'إنشاء وتعديل الأيام',
    'assign_title': 'إسناد', 'assign_sub': 'خطة ← مستخدم',
    'users_title': 'المستخدمون', 'users_sub': 'التقدّم والسجلات',
    'invites_title': 'الدعوات', 'invites_sub': 'الأكواد والأدوار',
    'settings_title': 'الإعدادات', 'settings_sub': 'الهوية والثيم',
    'lang_ar': 'عربي', 'lang_en': 'English',

    'catalog': 'الكتالوج',
    'meals': 'الوجبات',
    'workouts': 'التمارين',

    // 🔹 ajoutés pour CatalogPage
    'meals_sub': 'السعرات والصور',
    'workouts_sub': 'الفيديو والمدة',

    'add_meal': 'إضافة وجبة', 'edit_meal': 'تعديل وجبة',
    'add_workout': 'إضافة تمرين', 'edit_workout': 'تعديل تمرين',
    'title': 'العنوان', 'description': 'الوصف',
    'calories': 'السعرات', 'protein': 'بروتين', 'carbs': 'كارب', 'fat': 'دهون',
    'level': 'المستوى', 'duration_min': 'المدة بالدقائق', 'video_url': 'رابط الفيديو',
    'save': 'حفظ', 'delete': 'حذف', 'cancel': 'إلغاء',
    'pick_image': 'اختيار صورة', 'change_image': 'تغيير الصورة',
    'search': 'بحث...',

    'plans': 'الخطط',
    'new_plan': 'خطة جديدة',
    'edit_plan': 'تعديل خطة',
    'goal': 'الهدف',
    'days': 'الأيام',
    'create': 'إنشاء',
    'add_item': 'إضافة عنصر',
    'meal': 'وجبة',
    'workout': 'تمرين',
    'day_n': 'اليوم {n}',
    'empty_day': 'اليوم فارغ — أضف عناصر.',
    'no_plans': 'لا توجد خطط بعد',
    'save_plan_first': 'احفظ الخطة أولًا لإضافة عناصر',

    // 🔹 pour le cas days == 0 dans PlanEditPage
    'set_days_first': 'اضبط عدد الأيام أولًا',

    'beginner':'مبتدئ','intermediate':'متوسط','advanced':'متقدّم',
    'lose_weight':'تنحيف','build_muscle':'عضلات','tone':'نحت','stay_fit':'لياقة','tone_up':'نحت الجسم',

    'users': 'المستخدمون',
    'all': 'الكل',
    'paid': 'مدفوع',
    'unpaid': 'غير مدفوع',
    'empty_list': 'لا توجد بيانات',
    'sub_active': 'نشِط',
    'sub_unpaid': 'غير مسدّد',
    'sub_expired': 'منتهي',
    'sub_none': 'بدون اشتراك',
    'days_left_n': 'متبقي {n} يوم',
    'assign_btn': 'إسناد الخطة',

    // 🔹 pour erreurs / placeholders
    'something_went_wrong': 'حدث خطأ ما',
    'retry': 'إعادة المحاولة',
    'coming_soon': 'قريبًا',
    'settings_profile': 'الملف الشخصي',
    'settings_notifications': 'الإشعارات',
    'min_unit': 'د', // ou 'دقيقة'
    'email': 'البريد الإلكتروني',
    'coach': 'مدرّب',
    'admin': 'مشرف',
    'role': 'الدور',
    'send_invite': 'إرسال دعوة',
    'invite_sent': 'تم إرسال الدعوة بنجاح',
    'language': 'اللغة',
    'logout': 'تسجيل الخروج',
    'logout_confirm': 'هل أنت متأكد أنك تريد تسجيل الخروج؟',
    'confirm': 'تأكيد',
    'plan_single': 'الخطة',
    'start_date': 'تاريخ البدء',
    'change': 'تغيير',
    'untitled_plan': 'خطة بدون عنوان',
    'choose_plan': 'اختر خطة أولاً',
    'assign_plan_to': 'إسناد خطة إلى {name}',
    'client': 'العميل',
    'profile': 'الملف الشخصي',
    'gender': 'النوع',
    'fitness_level': 'مستوى اللياقة',
    'activity_level': 'مستوى النشاط',
    'height': 'الطول',
    'weight': 'الوزن',
    'target_weight': 'الوزن المستهدف',
    'sessions_per_week': 'الجلسات في الأسبوع',
    'birthdate': 'تاريخ الميلاد',

    'goals': 'الأهداف',
    'main_goal': 'الهدف الرئيسي',
    'target_zones': 'المناطق المستهدفة',
    'motivations': 'الدوافع',
    'days_per_week': 'أيام في الأسبوع',
    'start_of_week': 'بداية الأسبوع',

    'health': 'الصحة',
    'injuries': 'الإصابات',
    'allergies': 'الحساسية',
    'chronic_conditions': 'أمراض مزمنة',
    'pregnancy': 'الحمل',

    'none': 'لا يوجد',
    'yes': 'نعم',
    'no': 'لا',

    'subscription_paywall': 'الاشتراك (الدفع)',
    'subscription_plan': 'الباقة',
    'payment_method': 'طريقة الدفع',
    'whatsapp_contact': 'واتساب',
    'allowed': 'مسموح',
    'not_allowed': 'غير مسموح',
    'free_consult_used': 'تم استخدام الاستشارة المجانية',

    'subscription': 'الاشتراك',
    'subscription_status': 'حالة الاشتراك',
    'days_left_label': 'الأيام المتبقية',








  };

  // ---------- EN ----------
  static const _en = {
    'app_name': 'Masaar Al-Afiya',
    'board_sub': 'Coach / Admin Board',
    'welcome_hint': 'Welcome! Start from the tools below',

    'catalog_title': 'Catalog', 'catalog_sub': 'Meals & Workouts',
    'plans_title': 'Plans', 'plans_sub': 'Build & edit days',
    'assign_title': 'Assign', 'assign_sub': 'Plan → User',
    'users_title': 'Users', 'users_sub': 'Progress & logs',
    'invites_title': 'Invites', 'invites_sub': 'Codes & roles',
    'settings_title': 'Settings', 'settings_sub': 'Brand & theme',
    'lang_ar': 'Arabic', 'lang_en': 'English',

    'catalog': 'Catalog',
    'meals': 'Meals',
    'workouts': 'Workouts',

    // 🔹 added for CatalogPage
    'meals_sub': 'Macros & images',
    'workouts_sub': 'Video & duration',

    'add_meal': 'Add Meal', 'edit_meal': 'Edit Meal',
    'add_workout': 'Add Workout', 'edit_workout': 'Edit Workout',
    'title': 'Title', 'description': 'Description',
    'calories': 'Calories', 'protein': 'Protein', 'carbs': 'Carbs', 'fat': 'Fat',
    'level': 'Level', 'duration_min': 'Duration (min)', 'video_url': 'Video URL',
    'save': 'Save', 'delete': 'Delete', 'cancel': 'Cancel',
    'pick_image': 'Pick image', 'change_image': 'Change image',
    'search': 'Search...',

    'plans': 'Plans',
    'new_plan': 'New Plan',
    'edit_plan': 'Edit Plan',
    'goal': 'Goal',
    'days': 'Days',
    'create': 'Create',
    'add_item': 'Add Item',
    'meal': 'Meal',
    'workout': 'Workout',
    'day_n': 'Day {n}',
    'empty_day': 'Empty day — add items.',
    'no_plans': 'No plans yet',
    'save_plan_first': 'Save plan first',

    // 🔹 for days == 0 case
    'set_days_first': 'Set number of days first',

    'beginner':'Beginner','intermediate':'Intermediate','advanced':'Advanced',
    'lose_weight':'Lose weight','build_muscle':'Build muscle','tone':'Tone','stay_fit':'Stay fit','tone_up':'Tone up',

    'users': 'Users',
    'all': 'All',
    'paid': 'Paid',
    'unpaid': 'Unpaid',
    'empty_list': 'No data',
    'sub_active': 'Active',
    'sub_unpaid': 'Unpaid',
    'sub_expired': 'Expired',
    'sub_none': 'No subscription',
    'days_left_n': '{n} day(s) left',
    'assign_btn': 'Assign Plan',

    // 🔹 errors / placeholders
    'something_went_wrong': 'Something went wrong',
    'retry': 'Retry',
    'coming_soon': 'Coming soon',
    'settings_profile': 'Profile',
    'settings_notifications': 'Notifications',
    'min_unit': 'min',

    'email': 'Email',
    'coach': 'Coach',
    'admin': 'Admin',
    'role': 'Role',
    'send_invite': 'Send invite',
    'invite_sent': 'Invite sent successfully',
    'language': 'Language',
    'logout': 'Logout',
    'logout_confirm': 'Are you sure you want to log out?',
    'confirm': 'Confirm',
    'plan_single': 'Plan',
    'start_date': 'Start date',
    'change': 'Change',
    'untitled_plan': 'Untitled plan',
    'choose_plan': 'Please choose a plan first',
    'assign_plan_to': 'Assign plan to {name}',
    'client': 'Client',
    'profile': 'Profile',
    'gender': 'Gender',
    'fitness_level': 'Fitness level',
    'activity_level': 'Activity level',
    'height': 'Height',
    'weight': 'Weight',
    'target_weight': 'Target weight',
    'sessions_per_week': 'Sessions per week',
    'birthdate': 'Date of birth',

    'goals': 'Goals',
    'main_goal': 'Main goal',
    'target_zones': 'Target zones',
    'motivations': 'Motivations',
    'days_per_week': 'Days per week',
    'start_of_week': 'Start of week',

    'health': 'Health',
    'injuries': 'Injuries',
    'allergies': 'Allergies',
    'chronic_conditions': 'Chronic conditions',
    'pregnancy': 'Pregnancy',

    'none': 'None',
    'yes': 'Yes',
    'no': 'No',

    'subscription_paywall': 'Subscription (paywall)',
    'subscription_plan': 'Plan',
    'payment_method': 'Payment method',
    'whatsapp_contact': 'WhatsApp',
    'allowed': 'Allowed',
    'not_allowed': 'Not allowed',
    'free_consult_used': 'Free consult used',

    'subscription': 'Subscription',
    'subscription_status': 'Subscription status',
    'days_left_label': 'Days left',







  };
}
