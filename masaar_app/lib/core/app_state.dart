// lib/core/app_state.dart
import 'package:flutter/foundation.dart';
import '../backend/backend.dart';
import 'lang.dart';

class AppState extends ChangeNotifier {
  AppState({this.lang = Lang.ar});

  // ---- langue ----
  Lang lang;
  void setLang(Lang v) {
    if (lang == v) return;
    lang = v;
    notifyListeners();
  }

  // ---- session / profil ----
  bool loading = false;
  Map<String, dynamic>? user;     // { id, email, ... }
  Map<String, dynamic>? profile;  // { onboardingStep, onboardingDone, ... }

  Future<void> bootstrap() async {
    loading = true; notifyListeners();
    final me = await Backend.me();              // null si pas connecté
    user    = (me == null) ? null : Map<String, dynamic>.from(me);
    final p = me?['profile'];
    profile = (p is Map) ? Map<String, dynamic>.from(p) : null;
    loading = false; notifyListeners();
  }

  Future<void> refresh() => bootstrap();

  Future<void> logout() async {
    await Backend.logout();
    user = null;
    profile = null;
    notifyListeners();
  }

  // ------- GETTERS PRATIQUES -------
  bool get isLoggedIn => user != null;

  int get onboardingStep =>
      (profile?['onboardingStep'] as num?)?.toInt() ?? 0;

  bool get onboardingDone =>
      profile?['onboardingDone'] == true || onboardingStep >= 9 || onboardingStep >= 999;
}
