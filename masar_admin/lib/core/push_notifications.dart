// lib/core/push_notifications.dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../data/supa.dart'; // là où tu as `api`

/// Gestion FCM + envoi du token au backend
class PushNotifications {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static bool _initialized = false;

  /// Initialise FCM (permission + écoute du refresh de token)
  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    // Demander la permission (déjà fait dans main(), mais OK si appelé 2x)
    await _messaging.requestPermission();

    // ✅ ICI : utiliser _messaging.onTokenRefresh (instance), pas statique
    _messaging.onTokenRefresh.listen((newToken) async {
      await _sendTokenToBackend(newToken);
    });
  }

  /// Appel que tu fais après login / vérif rôle (coach/admin)
  static Future<void> registerTokenToBackend() async {
    await init(); // s’assure que c’est initialisé

    final token = await _messaging.getToken();
    if (kDebugMode) {
      debugPrint('FCM token: $token');
    }
    if (token == null) return;

    await _sendTokenToBackend(token);
  }

  /// Envoi HTTP vers ton backend
  static Future<void> _sendTokenToBackend(String token) async {
    try {
      await api.post(
        '/me/fcm-token', // route backend qu’on a ajoutée
        data: {'token': token},
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Erreur en envoyant le token FCM: $e');
      }
    }
  }

  /// Optionnel : pour supprimer le token côté backend au logout
  static Future<void> unregister() async {
    try {
      await api.delete('/me/push-tokens'); // si ta route delete existe côté backend
    } catch (_) {
      // on ignore l’erreur pour ne pas casser le logout
    }
  }
}
