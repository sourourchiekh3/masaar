// lib/core/lang.dart
enum Lang { ar, en }

extension LangX on Lang {
  bool get isArabic => this == Lang.ar;
  String get label => this == Lang.ar ? 'العربية' : 'EN';
}
