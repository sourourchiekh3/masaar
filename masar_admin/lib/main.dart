import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'core/theme.dart';
import 'core/lang.dart';
import 'features/home/admin_welcome.dart';
import 'auth/session_gate.dart';
// 🔹 ajoute l'import de ta page de login
import 'auth/login_page.dart'; // adapte le chemin/nom si différent

/// Handler FCM pour les messages en arrière-plan / app fermée
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1) Firebase
  await Firebase.initializeApp();

  // 2) Langue
  await AppLang.init();

  // 3) .env
  const envFile = String.fromEnvironment('ENV', defaultValue: '.env');
  await dotenv.load(fileName: envFile);

  // 4) FCM : permission + handlers
  final messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    debugPrint('FCM foreground: ${message.notification?.title}');
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    debugPrint('FCM opened from notification');
  });

  runApp(const MasaarAdminApp());
}

class MasaarAdminApp extends StatelessWidget {
  const MasaarAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Lang>(
      valueListenable: AppLang.notifier,
      builder: (_, __, ___) {
        return MaterialApp(
          onGenerateTitle: (_) => S.t('app_name'),
          locale: AppLang.locale,
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          key: ValueKey(AppLang.locale.languageCode),
          theme: lightTheme(),
          darkTheme: darkTheme(),

          // 🔹 au lieu de `home: ...`
          initialRoute: '/',
          routes: {
            '/': (_) => const SessionGate(
              child: AdminWelcomePage(),
            ),
            '/login': (_) => const LoginPage(), // ta page de login
          },

          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
